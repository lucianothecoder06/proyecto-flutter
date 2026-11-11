import '../entities/pokemon.dart';
import '../entities/sync_status.dart';
import '../failures/failure.dart';

/// Contrato del repositorio de Pokémon (OF-18).
///
/// El dominio solo conoce esta interfaz; la implementación vive en `data/` y
/// combina la base local con PokeAPI. Las lecturas salen siempre de la base
/// local (D6) y la red solo escribe en ella a través de [syncCatalog].
///
/// Errores: ningún método deja escapar excepciones de Dio ni de Drift. Los
/// `Future` terminan con un [Failure] y los `Stream` lo emiten como error.
abstract interface class PokemonRepository {
  /// Catálogo completo ordenado por número de Pokédex (OF-16). Vuelve a
  /// emitir cada vez que cambia la base, también durante la sincronización.
  Stream<List<Pokemon>> watchCatalog();

  /// Un Pokémon por su id de PokeAPI. Termina con [NotFoundFailure] si no
  /// está en la base local.
  Future<Pokemon> getPokemon(int id);

  /// Descarga el catálogo por páginas y lo guarda en la base local. Si se
  /// cortó antes, reanuda desde el último offset guardado (PS-07).
  Future<void> syncCatalog();

  /// Origen y vigencia de los datos guardados (IND-05). Vuelve a emitir cada
  /// vez que la sincronización guarda una página o termina.
  Stream<SyncStatus> watchSyncStatus();

  /// `true` si PokeAPI responde (IND-02). No lanza: un fallo de red es `false`.
  Future<bool> isServiceAvailable();
}
