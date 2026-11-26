import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import 'pokemon_dao.dart';
import 'tables.dart';

part 'favorites_dao.g.dart';

/// Acceso a la tabla `favorite` (RF-FAV-01 · RF-FAV-04).
///
/// Va aparte de [PokemonDao] porque los favoritos son solo locales: la
/// sincronización escribe en `pokemon`, `type` y `pokemon_type`, nunca aquí.
/// Como el catálogo se guarda por upsert (no por borrado y reinserción), el
/// `ON DELETE CASCADE` de `favorite` no se dispara al sincronizar.
@DriftAccessor(
  tables: [FavoriteEntries, PokemonEntries, TypeEntries, PokemonTypeEntries],
)
class FavoritesDao extends DatabaseAccessor<AppDatabase>
    with _$FavoritesDaoMixin {
  FavoritesDao(super.attachedDatabase);

  /// Hasta dónde una fecha igual o anterior al último favorito se toma como
  /// un empate de toques seguidos y no como una fecha distinta a propósito.
  static const _tieWindow = Duration(minutes: 1);

  /// Favoritos con sus tipos, del más antiguo al más reciente (RF-FAV-04).
  ///
  /// Drift guarda las fechas con resolución de segundos, pero
  /// [addFavorite] nunca repite una fecha, así que el orden es el de
  /// agregado. El id solo desempata datos guardados antes de esa regla.
  Stream<List<CatalogEntry>> watchFavorites() {
    final query =
        select(favoriteEntries).join([
          innerJoin(
            pokemonEntries,
            pokemonEntries.id.equalsExp(favoriteEntries.pokemonId),
          ),
          leftOuterJoin(
            pokemonTypeEntries,
            pokemonTypeEntries.pokemonId.equalsExp(pokemonEntries.id),
          ),
          leftOuterJoin(
            typeEntries,
            typeEntries.id.equalsExp(pokemonTypeEntries.typeId),
          ),
        ])..orderBy([
          OrderingTerm.asc(favoriteEntries.createdAt),
          OrderingTerm.asc(favoriteEntries.pokemonId),
          OrderingTerm.asc(pokemonTypeEntries.slot),
        ]);
    return query.watch().map(_groupByPokemon);
  }

  /// Ids marcados como favoritos. Una sola consulta para que el catálogo
  /// pinte todas sus estrellas sin preguntar Pokémon por Pokémon.
  Stream<Set<int>> watchFavoriteIds() {
    final query = selectOnly(favoriteEntries)
      ..addColumns([favoriteEntries.pokemonId]);
    return query.watch().map(
      (rows) => {for (final r in rows) r.read(favoriteEntries.pokemonId)!},
    );
  }

  /// `true` mientras [pokemonId] esté en favoritos.
  Stream<bool> watchIsFavorite(int pokemonId) =>
      (select(favoriteEntries)..where((f) => f.pokemonId.equals(pokemonId)))
          .watchSingleOrNull()
          .map((row) => row != null)
          .distinct();

  Future<bool> isFavorite(int pokemonId) async =>
      await (select(
        favoriteEntries,
      )..where((f) => f.pokemonId.equals(pokemonId))).getSingleOrNull() !=
      null;

  /// Agrega [pokemonId] con fecha [at]. Si ya era favorito no hace nada y
  /// conserva la fecha original, así el orden de la lista no salta.
  ///
  /// La fecha se guarda en segundos: dos favoritos marcados en el mismo
  /// segundo empatarían y saldrían por id. Para que no pase, si [at] no es
  /// posterior al último favorito (y queda a menos de [_tieWindow] de él,
  /// como en varios toques seguidos) se guarda un segundo después de ese.
  ///
  /// Lanza la excepción de SQLite si el Pokémon no existe (clave foránea).
  Future<void> addFavorite(int pokemonId, {required DateTime at}) =>
      transaction(() async {
        final latest = favoriteEntries.createdAt.max();
        final last = await (selectOnly(
          favoriteEntries,
        )..addColumns([latest])).map((row) => row.read(latest)).getSingle();
        // Se compara ya en segundos, como quedará guardada: 27,4 s es
        // posterior a 27,0 s, pero se guardaría también como 27 s.
        final seconds = DateTime.fromMillisecondsSinceEpoch(
          at.millisecondsSinceEpoch ~/ 1000 * 1000,
        );
        final ties =
            last != null &&
            !seconds.isAfter(last) &&
            last.difference(seconds) < _tieWindow;
        final createdAt = ties ? last.add(const Duration(seconds: 1)) : at;
        await into(favoriteEntries).insert(
          FavoriteEntriesCompanion.insert(
            pokemonId: Value(pokemonId),
            createdAt: Value(createdAt),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      });

  Future<void> removeFavorite(int pokemonId) => (delete(
    favoriteEntries,
  )..where((f) => f.pokemonId.equals(pokemonId))).go();

  /// Invierte el estado de [pokemonId] en una sola transacción y devuelve el
  /// estado nuevo: `true` si quedó como favorito.
  Future<bool> toggleFavorite(int pokemonId, {required DateTime at}) =>
      transaction(() async {
        if (await isFavorite(pokemonId)) {
          await removeFavorite(pokemonId);
          return false;
        }
        await addFavorite(pokemonId, at: at);
        return true;
      });

  /// El JOIN da una fila por cada par Pokémon–tipo; aquí se juntan en una
  /// sola entrada por Pokémon conservando el orden de la consulta.
  List<CatalogEntry> _groupByPokemon(List<TypedResult> rows) {
    final entries = <CatalogEntry>[];
    for (final row in rows) {
      final pokemon = row.readTable(pokemonEntries);
      final type = row.readTableOrNull(typeEntries);
      if (entries.isEmpty || entries.last.pokemon.id != pokemon.id) {
        entries.add(CatalogEntry(pokemon: pokemon, types: []));
      }
      if (type != null) entries.last.types.add(type);
    }
    return entries;
  }
}
