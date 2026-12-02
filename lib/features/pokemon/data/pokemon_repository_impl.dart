import 'dart:async';

import '../domain/entities/catalog_completeness.dart';
import '../domain/entities/catalog_query.dart';
import '../domain/entities/pokemon.dart';
import '../domain/entities/sync_status.dart';
import '../domain/entities/pokemon_detail.dart';
import '../domain/failures/failure.dart';
import '../domain/repositories/pokemon_repository.dart';
import 'local/pokemon_dao.dart';
import 'local/pokemon_detail_dao.dart';
import 'mappers/pokemon_detail_mapper.dart';
import 'mappers/pokemon_mapper.dart';
import 'sync/catalog_integrity.dart';
import 'remote/dtos/pokemon_detail_dto.dart';
import 'remote/pokemon_remote_data_source.dart';
import 'sync/sync_coordinator.dart';

/// Implementación de [PokemonRepository] sobre la base local y PokeAPI.
///
/// Las lecturas salen siempre de los DAOs (D6); la red solo entra por el
/// [SyncCoordinator] (catálogo) y por [refreshPokemonDetail] (ficha), que
/// escriben en la base. Cualquier error de Drift se traduce a
/// [StorageFailure], como pide el contrato.
class PokemonRepositoryImpl implements PokemonRepository {
  PokemonRepositoryImpl({
    required this._dao,
    required this._detailDao,
    required this._remote,
    required this._sync,
    this.detailMaxAge = const Duration(days: 7),
    DateTime Function()? now,
    this._integrity,
    bool Function()? isOnline,
  }) : _now = now ?? DateTime.now,
       _isOnline = isOnline ?? (() => false);

  /// Dice si hay red con la API. Con red, abrir una ficha la consulta siempre;
  /// sin red, solo se pide si no hay nada guardado (P-02).
  final bool Function() _isOnline;

  /// Revisión de alteraciones del catálogo. Se dispara al abrir una ficha
  /// (OF-20); sin ella, el repositorio funciona igual.
  final CatalogIntegrity? _integrity;

  final PokemonDao _dao;
  final PokemonDetailDao _detailDao;
  final PokemonRemoteDataSource _remote;
  final SyncCoordinator _sync;

  /// Una ficha guardada hace más que esto se vuelve a descargar al abrirla.
  /// Los datos de PokeAPI cambian poco; una semana evita repetir ~350 KB
  /// cada vez que se abre la misma ficha.
  final Duration detailMaxAge;

  /// Reloj inyectable para probar la caducidad.
  final DateTime Function() _now;

  /// Descargas de ficha en curso, por id (single-flight como RNF-RES-03):
  /// abrir la misma ficha dos veces a la vez solo hace una petición.
  final _detailInFlight = <int, Future<void>>{};

  @override
  Stream<List<Pokemon>> watchCatalog() => _catalog(_dao.watchCatalog());

  @override
  Stream<List<Pokemon>> watchFilteredCatalog(CatalogQuery query) =>
      _catalog(_dao.watchCatalogFiltered(query));

  @override
  Stream<CatalogCompleteness> watchCatalogCompleteness() => _dao
      .watchSyncProgress(SyncCoordinator.catalogResource)
      .map(
        (p) => CatalogCompleteness(
          storedCount: p.storedCount,
          totalCount: p.totalCount,
          isComplete:
              p.completed ||
              (p.totalCount != null && p.storedCount >= p.totalCount!),
        ),
      )
      .distinct()
      .handleError(
        (Object e) =>
            throw _toFailure(e, 'No se pudo leer el estado del catálogo'),
      );

  Stream<List<Pokemon>> _catalog(Stream<List<CatalogEntry>> entries) => entries
      .map((entries) => [for (final e in entries) PokemonMapper.toEntity(e)])
      .handleError(
        (Object e) => throw _toFailure(e, 'No se pudo leer el catálogo'),
      );

  @override
  Future<Pokemon> getPokemon(int id) async {
    final CatalogEntry? entry;
    try {
      entry = await _dao.getEntry(id);
    } catch (e) {
      throw _toFailure(e, 'No se pudo leer el Pokémon $id');
    }
    if (entry == null) throw NotFoundFailure('No existe el Pokémon $id');
    return PokemonMapper.toEntity(entry);
  }

  @override
  Future<void> syncCatalog() => _sync.syncCatalog();

  @override
  Stream<SyncStatus> watchSyncStatus() => _sync
      .watchMetadata()
      .map(
        (meta) => meta == null
            ? SyncStatus.never
            : SyncStatus(
                lastCompletedAt: meta.completedAt,
                savedCount: meta.cursorOffset,
                totalCount: meta.totalCount,
                isIncomplete: meta.completedAt == null,
              ),
      )
      .handleError(
        (Object e) => throw _toFailure(e, 'No se pudo leer la sincronización'),
      );

  /// Revisa alteraciones del catálogo sin bloquear la ficha ni mostrar error
  /// (OF-14): si la API no responde, el dato local se queda como está.
  void _checkIntegrity() {
    final integrity = _integrity;
    if (integrity == null) return;
    unawaited(integrity.check().then<void>((_) {}, onError: (Object _) {}));
  }

  @override
  Stream<PokemonDetail?> watchPokemonDetail(int id) {
    late final StreamController<PokemonDetail?> controller;
    StreamSubscription<PokemonDetail?>? local;

    controller = StreamController<PokemonDetail?>(
      onListen: () {
        local = _detailDao
            .watchDetail(id)
            .map((e) => e == null ? null : PokemonDetailMapper.toEntity(e))
            .listen(
              controller.add,
              onError: (Object e) => controller.addError(
                _toFailure(e, 'No se pudo leer la ficha del Pokémon $id'),
              ),
            );
        unawaited(_downloadOnOpen(id, controller));
        _checkIntegrity();
      },
      onCancel: () => local?.cancel(),
    );
    return controller.stream;
  }

  /// Descarga bajo demanda al abrir la ficha. El resultado llega por el
  /// stream de la base; aquí solo se decide si un fallo se muestra.
  Future<void> _downloadOnOpen(
    int id,
    StreamController<PokemonDetail?> controller,
  ) async {
    try {
      await refreshPokemonDetail(id, force: _isOnline());
    } on Failure catch (failure) {
      // Con una ficha guardada, aunque esté vieja, se sigue mostrando: el
      // error solo se emite si no hay nada que enseñar.
      final DateTime? fetchedAt;
      try {
        fetchedAt = await _detailDao.detailFetchedAt(id);
      } catch (_) {
        if (controller.hasListener) controller.addError(failure);
        return;
      }
      if (fetchedAt == null && controller.hasListener) {
        controller.addError(failure);
      }
    }
  }

  @override
  Future<void> refreshPokemonDetail(int id, {bool force = false}) {
    // Con llaves: `remove` devuelve el propio Future y `whenComplete` se
    // quedaría esperándose a sí mismo.
    return _detailInFlight[id] ??= _refreshDetail(id, force: force)
        .whenComplete(() {
          _detailInFlight.remove(id);
        });
  }

  Future<void> _refreshDetail(int id, {required bool force}) async {
    if (!force) {
      final fetchedAt = await _storage(
        () => _detailDao.detailFetchedAt(id),
        'No se pudo leer la ficha del Pokémon $id',
      );
      if (fetchedAt != null && _now().difference(fetchedAt) < detailMaxAge) {
        return;
      }
    }

    // La fuente remota ya traduce todo a Failure.
    final dto = await _remote.fetchPokemonDetail(id);
    final rows = PokemonDetailMapper.toRows(
      dto,
      fetchedAt: _now(),
      moveDetails: await _moveDetails(dto),
    );
    await _storage(
      () => _detailDao.saveDetail(rows),
      'No se pudo guardar la ficha del Pokémon $id',
    );
  }

  /// Datos de batalla de los movimientos de [dto]. Son opcionales: si la
  /// consulta falla, la ficha se guarda igual y sus tarjetas muestran solo
  /// nombre y nivel, como antes de la v6.
  Future<List<MoveDetailDto>> _moveDetails(PokemonDetailDto dto) async {
    final ids = {for (final m in dto.moves) m.moveId}.toList()..sort();
    try {
      return await _remote.fetchMoveDetails(ids);
    } on Failure {
      return const [];
    }
  }

  @override
  Future<bool> isServiceAvailable() => _remote.checkHealth();

  static Future<T> _storage<T>(
    Future<T> Function() action,
    String message,
  ) async {
    try {
      return await action();
    } catch (e) {
      throw _toFailure(e, message);
    }
  }

  static Failure _toFailure(Object error, String message) =>
      error is Failure ? error : StorageFailure(message, cause: error);
}
