import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/failures/failure.dart';
import '../local/pokemon_fingerprints.dart';
import '../mappers/pokemon_mapper.dart';
import '../remote/dtos/catalog_page_dto.dart';
import '../remote/pokemon_remote_data_source.dart';
import 'retry_policy.dart';

/// Descarga el catálogo de PokeAPI y lo guarda en la base local (OF-02).
///
/// - Páginas de [pageSize] (100 por defecto) ordenadas por id (OF-13).
/// - Una transacción por página: los Pokémon, sus tipos y el cursor de
///   `sync_metadata` se guardan juntos o no se guarda nada. Si la red se
///   corta en la página 7, las 6 anteriores quedan completas y el cursor
///   apunta a la 7.
/// - Upsert por id (RNF-RES-04): sincronizar varias veces no duplica filas.
/// - Single-flight (RNF-RES-03): si ya hay una sincronización en curso, una
///   segunda llamada recibe el mismo `Future` en vez de lanzar otra.
/// - Backoff (RNF-RES-02 · OF-15): cada página se pide con [retryPolicy];
///   los intentos vuelven a empezar en la página siguiente. Las esperas
///   ocurren dentro del mismo `Future` compartido, así que el single-flight
///   las cubre, y si se agotan los intentos el cursor sigue apuntando a la
///   página que falló para reanudar desde ahí.
///
/// Errores: termina con el [Failure] de la fuente remota, o con
/// [StorageFailure] si falla Drift.
///
/// [delay] solo se sustituye en pruebas, para no esperar de verdad.
class SyncCoordinator {
  SyncCoordinator({
    required AppDatabase database,
    required this._remote,
    this.pageSize = 100,
    this.retryPolicy = const RetryPolicy(),
    Delay? delay,
  }) : _db = database,
       _delay = delay ?? _sleep;

  /// Clave de la fila del catálogo en `sync_metadata`.
  static const catalogResource = 'catalog';

  final AppDatabase _db;
  final PokemonRemoteDataSource _remote;
  final int pageSize;
  final RetryPolicy retryPolicy;
  final Delay _delay;

  Future<void>? _inFlight;

  /// `true` mientras hay una sincronización en curso.
  bool get isSyncing => _inFlight != null;

  /// Sincroniza el catálogo. Llamadas concurrentes comparten el mismo Future.
  Future<void> syncCatalog() {
    return _inFlight ??= _run().whenComplete(() => _inFlight = null);
  }

  Future<void> _run() async {
    final resume = await _begin();
    var offset = resume.offset;
    var total = resume.totalCount;

    while (total == null || offset < total) {
      final from = offset;
      final page = await retryPolicy.run(
        () => _remote.fetchCatalogPage(limit: pageSize, offset: from),
        delay: _delay,
      );
      total = page.totalCount;
      if (page.pokemon.isEmpty) break;

      offset += page.pokemon.length;
      await _savePage(page.pokemon, nextOffset: offset, totalCount: total);
    }

    await _write(
      () =>
          (_db.update(_db.syncMetadataEntries)
                ..where((m) => m.resource.equals(catalogResource)))
              .write(SyncMetadataEntriesCompanion(completedAt: Value(_now()))),
    );
  }

  /// Decide desde dónde empezar y lo deja escrito en `sync_metadata` (PS-07).
  ///
  /// - Nunca se sincronizó, o la última terminó (`completedAt` igual o
  ///   posterior a `startedAt`): empieza de 0 con un `startedAt` nuevo. Es
  ///   una pasada completa que actualiza por upsert lo que ya había.
  /// - La última quedó a medias (`completedAt` nulo o anterior a
  ///   `startedAt`): sigue desde `cursorOffset` y conserva el `startedAt`
  ///   original, así en el Database Inspector se ve que es la misma
  ///   sincronización retomada.
  ///
  /// `completedAt` no se borra al empezar: guarda cuándo terminó la última
  /// pasada completa, que es la vigencia que enseña el indicador (IND-05).
  /// Si la app abre sin red, esa fecha sigue ahí.
  ///
  /// Como el cursor se guarda en la misma transacción que su página, nunca
  /// apunta más allá de lo guardado: cerrar la app o perder la red a mitad
  /// de una página solo obliga a repetir esa página.
  Future<_Resume> _begin() async {
    final meta = await _readMetadata();
    final resuming = meta != null && !_isFinished(meta);

    if (resuming) {
      return _Resume(offset: meta.cursorOffset, totalCount: meta.totalCount);
    }

    await _write(
      () => _db
          .into(_db.syncMetadataEntries)
          .insertOnConflictUpdate(
            SyncMetadataEntriesCompanion.insert(
              resource: catalogResource,
              cursorOffset: const Value(0),
              startedAt: Value(_now()),
            ),
          ),
    );
    return _Resume(offset: 0, totalCount: meta?.totalCount);
  }

  Future<void> _savePage(
    List<PokemonDto> dtos, {
    required int nextOffset,
    required int totalCount,
  }) {
    final rows = PokemonMapper.toRows(dtos);
    final ids = [for (final p in rows.pokemon) p.id.value];

    return _write(
      () => _db.transaction(() async {
        await _db.batch((b) {
          b.insertAllOnConflictUpdate(_db.typeEntries, rows.types);
          b.insertAllOnConflictUpdate(_db.pokemonEntries, rows.pokemon);
          // Se reemplazan los tipos de cada Pokémon de la página: si uno pasó
          // de dos tipos a uno, el slot 2 viejo no debe quedar.
          b.deleteWhere(_db.pokemonTypeEntries, (t) => t.pokemonId.isIn(ids));
          b.insertAll(_db.pokemonTypeEntries, rows.pokemonTypes);
        });
        // Misma transacción que la página: la huella nunca queda atrás de los
        // datos (OF-19, PS-12).
        await _db.pokemonDao.stampFingerprints(ids);
        await (_db.update(
          _db.syncMetadataEntries,
        )..where((m) => m.resource.equals(catalogResource))).write(
          SyncMetadataEntriesCompanion(
            cursorOffset: Value(nextOffset),
            totalCount: Value(totalCount),
          ),
        );
      }),
    );
  }

  /// Fila del catálogo en `sync_metadata`, o `null` si nunca se sincronizó.
  /// Drift vuelve a emitir cada vez que se guarda una página o termina.
  Stream<SyncMetadataRow?> watchMetadata() => (_db.select(
    _db.syncMetadataEntries,
  )..where((m) => m.resource.equals(catalogResource))).watchSingleOrNull();

  Future<SyncMetadataRow?> _readMetadata() => _write(
    () => (_db.select(
      _db.syncMetadataEntries,
    )..where((m) => m.resource.equals(catalogResource))).getSingleOrNull(),
  );

  /// Traduce cualquier error de Drift a [StorageFailure].
  static Future<T> _write<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Failure {
      rethrow;
    } catch (e) {
      throw StorageFailure('No se pudo guardar el catálogo', cause: e);
    }
  }

  /// La pasada registrada en [meta] terminó. Drift guarda las fechas con
  /// precisión de segundos, por eso «igual» cuenta como terminada.
  static bool _isFinished(SyncMetadataRow meta) {
    final completedAt = meta.completedAt;
    final startedAt = meta.startedAt;
    if (completedAt == null) return false;
    return startedAt == null || !completedAt.isBefore(startedAt);
  }

  static DateTime _now() => DateTime.now();

  static Future<void> _sleep(Duration duration) =>
      Future<void>.delayed(duration);
}

/// Punto de partida de una sincronización.
class _Resume {
  const _Resume({required this.offset, this.totalCount});

  final int offset;

  /// Total conocido de la vez anterior; se actualiza con cada página.
  final int? totalCount;
}
