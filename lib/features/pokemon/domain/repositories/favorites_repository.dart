import '../entities/pokemon.dart';
import '../failures/failure.dart';

/// Contrato de los favoritos (RF-FAV-01 · RF-FAV-04).
///
/// Los favoritos son solo locales: no se suben a ningún servidor y la
/// sincronización del catálogo nunca los borra ni los modifica. Cada
/// escritura termina en menos de 150 ms (RF-FAV-01), así la estrella cambia
/// en cuanto se toca.
///
/// Errores: los `Future` terminan con un [Failure] y los `Stream` lo emiten
/// como error. Marcar un Pokémon que no está en la base da [NotFoundFailure];
/// cualquier otro fallo de la base, [StorageFailure].
abstract interface class FavoritesRepository {
  /// Favoritos del más antiguo al más reciente según la fecha en que se
  /// agregaron (RF-FAV-04). Vuelve a emitir con cada cambio.
  Stream<List<Pokemon>> watchFavorites();

  /// Ids de todos los favoritos, para que el catálogo marque sus estrellas
  /// con una sola consulta en vez de una por Pokémon.
  Stream<Set<int>> watchFavoriteIds();

  /// `true` mientras [pokemonId] esté en favoritos.
  Stream<bool> watchIsFavorite(int pokemonId);

  /// Invierte el estado de [pokemonId] y devuelve el nuevo: `true` si quedó
  /// como favorito.
  Future<bool> toggleFavorite(int pokemonId);

  /// Agrega [pokemonId]. Si ya estaba, no cambia su fecha de agregado.
  Future<void> addFavorite(int pokemonId);

  /// Quita [pokemonId]. Si no estaba, no hace nada.
  Future<void> removeFavorite(int pokemonId);
}
