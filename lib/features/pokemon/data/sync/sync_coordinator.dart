import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/failures/failure.dart';
import '../mappers/pokemon_mapper.dart';
import '../remote/dtos/catalog_page_dto.dart';
import '../remote/pokemon_remote_data_source.dart';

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
///
/// Errores: termina con el [Failure] de la fuente remota, o con
/// [StorageFailure] si falla Drift.
class SyncCoordinator {
  SyncCoordinator({
    required AppDatabase database,
    required this._remote,
    this.pageSize = 100,
  }) : _db = database;

  /// Clave de la fila del catálogo en `sync_metadata`.
  static const catalogResource = 'catalog';

  final AppDatabase _db;
  final PokemonRemoteDataSource _remote;
  final int pageSize;

  Future<void>? _inFlight;

  /// `true` mientras hay una sincronización en curso.
  bool get isSyncing => _inFlight != null;

  /// Sincroniza el catálogo. Llamadas concurrentes comparten el mismo Future.
  Future<void> syncCatalog() {
    return _inFlight ??= _run().whenComplete(() => _inFlight = null);
  }

  Future<void> _run() async {
    var offset = await _startOffset();
    var total = await _markStarted();

    while (total == null || offset < total) {
      final page = await _remote.fetchCatalogPage(
        limit: pageSize,
        offset: offset,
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

  /// Si la última sincronización quedó a medias, sigue desde su cursor
  /// (PS-07); si terminó o nunca se hizo, empieza desde 0.
  Future<int> _startOffset() async {
    final meta = await _readMetadata();
    if (meta == null || meta.completedAt != null) return 0;
    return meta.cursorOffset;
  }

  /// Marca el inicio y devuelve el total conocido, si lo hay.
  Future<int?> _markStarted() async {
    final meta = await _readMetadata();
    final restart = meta == null || meta.completedAt != null;
    await _write(
      () => _db
          .into(_db.syncMetadataEntries)
          .insertOnConflictUpdate(
            SyncMetadataEntriesCompanion.insert(
              resource: catalogResource,
              cursorOffset: restart ? const Value(0) : const Value.absent(),
              startedAt: Value(_now()),
              completedAt: const Value(null),
            ),
          ),
    );
    return meta?.totalCount;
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

  static DateTime _now() => DateTime.now();
}
