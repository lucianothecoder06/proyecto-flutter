import '../entities/catalog_completeness.dart';
import '../entities/catalog_query.dart';
import '../entities/pokemon.dart';
import '../entities/sync_status.dart';
import '../entities/pokemon_detail.dart';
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

  /// Catálogo con la búsqueda, los filtros y el orden de [query]
  /// (RF-FIL-01 · RF-FIL-03), resueltos en la base y no en memoria
  /// (RNF-REN-02). Con [CatalogQuery.initial] da lo mismo que
  /// [watchCatalog]. Vuelve a emitir cada vez que cambia la base.
  ///
  /// - [CatalogQuery.searchText]: subcadena del nombre, sin distinguir
  ///   mayúsculas; los espacios equivalen a guiones (`mr mime`) y `%` o `_`
  ///   se buscan como texto.
  /// - [CatalogQuery.typeIds]: el Pokémon tiene **todos** los tipos elegidos
  ///   (como máximo dos; con tres no hay resultados).
  /// - Orden: empates por número de Pokédex y luego por id; los Pokémon sin
  ///   total base quedan al final.
  Stream<List<Pokemon>> watchFilteredCatalog(CatalogQuery query);

  /// Si el catálogo local está completo o cuántos faltan (RF-FIL-05 ·
  /// PA-05), para avisar de que una búsqueda puede no encontrar todo.
  /// Vuelve a emitir con cada página que guarda la sincronización.
  Stream<CatalogCompleteness> watchCatalogCompleteness();

  /// Un Pokémon por su id de PokeAPI. Termina con [NotFoundFailure] si no
  /// está en la base local.
  Future<Pokemon> getPokemon(int id);

  /// Descarga el catálogo por páginas y lo guarda en la base local. Si se
  /// cortó antes, reanuda desde el último offset guardado (PS-07).
  Future<void> syncCatalog();

  /// Origen y vigencia de los datos guardados (IND-05). Vuelve a emitir cada
  /// vez que la sincronización guarda una página o termina.
  Stream<SyncStatus> watchSyncStatus();

  /// Ficha completa de un Pokémon (RF-DET), leída de la base local (D6).
  ///
  /// - Emite `null` mientras el Pokémon no esté en la base, y un
  ///   [PokemonDetail] con solo los datos del catálogo
  ///   (`isDownloaded == false`) si aún no se bajó su ficha.
  /// - Al escucharlo, si la ficha falta o está vieja, la descarga y la guarda
  ///   en una sola transacción; entonces vuelve a emitir con la ficha
  ///   completa. Abrir la misma ficha dos veces seguidas no repite la
  ///   descarga.
  /// - Si la descarga falla y no hay ficha guardada, emite el [Failure] como
  ///   error ([NetworkFailure], [NotFoundFailure]…). Si había una ficha
  ///   vieja, se queda con ella sin error: sin red se sigue viendo
  ///   (offline-first).
  Stream<PokemonDetail?> watchPokemonDetail(int id);

  /// Descarga la ficha de [id] y la guarda en una transacción. Sin [force]
  /// no hace nada si la guardada es reciente. Termina con un [Failure] si no
  /// se pudo; lo ya guardado no se toca.
  Future<void> refreshPokemonDetail(int id, {bool force = false});

  /// `true` si PokeAPI responde (IND-02). No lanza: un fallo de red es `false`.
  Future<bool> isServiceAvailable();
}
