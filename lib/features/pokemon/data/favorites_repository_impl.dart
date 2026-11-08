import '../domain/entities/pokemon.dart';
import '../domain/failures/failure.dart';
import '../domain/repositories/favorites_repository.dart';
import 'local/favorites_dao.dart';
import 'mappers/pokemon_mapper.dart';

/// Implementación de [FavoritesRepository] sobre el [FavoritesDao].
///
/// Todo es local: no hay fuente remota. Los errores de Drift se traducen a
/// [StorageFailure], salvo la clave foránea rota (el Pokémon no existe), que
/// llega como [NotFoundFailure].
class FavoritesRepositoryImpl implements FavoritesRepository {
  /// [clock] fija la fecha de agregado; las pruebas pasan una fija para
  /// comprobar el orden de RF-FAV-04.
  FavoritesRepositoryImpl({required this._dao, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final FavoritesDao _dao;
  final DateTime Function() _clock;

  @override
  Stream<List<Pokemon>> watchFavorites() => _dao
      .watchFavorites()
      .map((entries) => [for (final e in entries) PokemonMapper.toEntity(e)])
      .handleError(
        (Object e) => throw _toFailure(e, 'No se pudieron leer los favoritos'),
      );

  @override
  Stream<Set<int>> watchFavoriteIds() => _dao.watchFavoriteIds().handleError(
    (Object e) => throw _toFailure(e, 'No se pudieron leer los favoritos'),
  );

  @override
  Stream<bool> watchIsFavorite(int pokemonId) => _dao
      .watchIsFavorite(pokemonId)
      .handleError(
        (Object e) =>
            throw _toFailure(e, 'No se pudo leer el favorito $pokemonId'),
      );

  @override
  Future<bool> toggleFavorite(int pokemonId) =>
      _guard(pokemonId, () => _dao.toggleFavorite(pokemonId, at: _clock()));

  @override
  Future<void> addFavorite(int pokemonId) =>
      _guard(pokemonId, () => _dao.addFavorite(pokemonId, at: _clock()));

  @override
  Future<void> removeFavorite(int pokemonId) =>
      _guard(pokemonId, () => _dao.removeFavorite(pokemonId));

  static Future<T> _guard<T>(int pokemonId, Future<T> Function() write) async {
    try {
      return await write();
    } catch (e) {
      if (_isForeignKeyViolation(e)) {
        throw NotFoundFailure('No existe el Pokémon $pokemonId', cause: e);
      }
      throw _toFailure(e, 'No se pudo guardar el favorito $pokemonId');
    }
  }

  /// SQLite informa la clave foránea rota como `FOREIGN KEY constraint
  /// failed`; se compara el texto para no depender de `sqlite3` aquí.
  static bool _isForeignKeyViolation(Object error) =>
      error.toString().contains('FOREIGN KEY constraint failed');

  static Failure _toFailure(Object error, String message) =>
      error is Failure ? error : StorageFailure(message, cause: error);
}
