import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import 'tables.dart';

part 'pokemon_dao.g.dart';

/// Un Pokémon del catálogo con sus tipos ya ordenados por `slot`.
class CatalogEntry {
  const CatalogEntry({required this.pokemon, required this.types});

  final PokemonRow pokemon;
  final List<TypeRow> types;
}

@DriftAccessor(tables: [PokemonEntries, TypeEntries, PokemonTypeEntries])
class PokemonDao extends DatabaseAccessor<AppDatabase> with _$PokemonDaoMixin {
  PokemonDao(super.attachedDatabase);

  /// Catálogo completo ordenado por número de Pokédex (OF-16).
  ///
  /// Devuelve un [Stream]: Drift vuelve a emitir cada vez que cambia alguna
  /// de las tres tablas, así la lista se actualiza sola mientras la
  /// sincronización escribe páginas, sin que la UI tenga que recargar.
  Stream<List<CatalogEntry>> watchCatalog() =>
      _withTypes().watch().map(_groupByPokemon);

  /// Un Pokémon con sus tipos, o `null` si no está guardado.
  Future<CatalogEntry?> getEntry(int id) async {
    final query = _withTypes()..where(pokemonEntries.id.equals(id));
    final entries = _groupByPokemon(await query.get());
    return entries.isEmpty ? null : entries.single;
  }

  /// Todos los Pokémon de una especie (sus variantes), ordenados por id.
  Future<List<CatalogEntry>> getSpeciesEntries(int dexNumber) async {
    final query = _withTypes()
      ..where(pokemonEntries.dexNumber.equals(dexNumber));
    return _groupByPokemon(await query.get());
  }

  /// Pokémon con sus tipos, una fila por par Pokémon–tipo.
  JoinedSelectStatement<HasResultSet, dynamic> _withTypes() {
    // LEFT JOIN para que un Pokémon sin tipos guardados no desaparezca.
    return select(pokemonEntries).join([
      leftOuterJoin(
        pokemonTypeEntries,
        pokemonTypeEntries.pokemonId.equalsExp(pokemonEntries.id),
      ),
      leftOuterJoin(
        typeEntries,
        typeEntries.id.equalsExp(pokemonTypeEntries.typeId),
      ),
    ])..orderBy([
      OrderingTerm.asc(pokemonEntries.dexNumber),
      OrderingTerm.asc(pokemonEntries.id),
      OrderingTerm.asc(pokemonTypeEntries.slot),
    ]);
  }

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
