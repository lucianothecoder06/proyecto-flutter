import '../domain/entities/pokemon.dart';
import '../domain/entities/sync_status.dart';
import '../domain/failures/failure.dart';
import '../domain/repositories/pokemon_repository.dart';
import 'local/pokemon_dao.dart';
import 'mappers/pokemon_mapper.dart';
import 'remote/pokemon_remote_data_source.dart';
import 'sync/sync_coordinator.dart';

/// Implementación de [PokemonRepository] sobre la base local y PokeAPI.
///
/// Las lecturas salen siempre del [PokemonDao] (D6); la red solo entra por
/// el [SyncCoordinator], que escribe en la base. Cualquier error de Drift en
/// las lecturas se traduce a [StorageFailure], como pide el contrato.
class PokemonRepositoryImpl implements PokemonRepository {
  PokemonRepositoryImpl({
    required this._dao,
    required this._remote,
    required this._sync,
  });

  final PokemonDao _dao;
  final PokemonRemoteDataSource _remote;
  final SyncCoordinator _sync;

  @override
  Stream<List<Pokemon>> watchCatalog() => _dao
      .watchCatalog()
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

  @override
  Future<bool> isServiceAvailable() => _remote.checkHealth();

  static Failure _toFailure(Object error, String message) =>
      error is Failure ? error : StorageFailure(message, cause: error);
}
