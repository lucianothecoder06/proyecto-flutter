import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/catalog_query.dart';
import 'tables.dart';

part 'pokemon_dao.g.dart';

/// Un Pokémon del catálogo con sus tipos ya ordenados por `slot`.
class CatalogEntry {
  const CatalogEntry({required this.pokemon, required this.types});

  final PokemonRow pokemon;
  final List<TypeRow> types;
}

/// Cuántos Pokémon hay guardados frente a lo que dice `sync_metadata`.
typedef SyncProgress = ({int storedCount, int? totalCount, bool completed});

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

  /// Catálogo con la búsqueda, los filtros y el orden de [query] aplicados
  /// en SQL (RF-FIL-01 · RF-FIL-03 · RNF-REN-02). Igual que [watchCatalog],
  /// vuelve a emitir cuando cambia cualquiera de las tres tablas.
  ///
  /// - Búsqueda: subcadena del nombre sin distinguir mayúsculas (`chu`
  ///   encuentra `pikachu`); ver [searchPattern].
  /// - Tipos: el Pokémon debe tener **todos** los tipos elegidos. Como nadie
  ///   tiene más de dos, elegir tres da una lista vacía.
  /// - Generación: igualdad sobre `generation_id`.
  /// - Orden: el campo y la dirección de [query]; los empates se resuelven
  ///   por `dex_number` (ascendente, salvo que ese sea el campo elegido) y
  ///   luego por `id` ascendente, así la lista no baila entre emisiones. Los `base_stat_total` nulos (filas de la v1 aún sin
  ///   resincronizar) van al final en ambas direcciones.
  ///
  /// Los tipos de cada Pokémon salen en la misma consulta (un JOIN), sin una
  /// consulta extra por fila. El filtro por tipo va en un subselect sobre
  /// `pokemon.id`, no sobre las filas del JOIN, para que el Pokémon conserve
  /// también el tipo que no se eligió.
  Stream<List<CatalogEntry>> watchCatalogFiltered(CatalogQuery query) =>
      _filtered(query).watch().map(_groupByPokemon);

  /// Patrón `LIKE` para [searchText], o `null` si no hay nada que buscar.
  ///
  /// Recorta, pasa a minúsculas y cambia los espacios por guiones, que es
  /// como PokeAPI escribe los nombres (`mr mime` → `mr-mime`). `%`, `_` y la
  /// barra invertida se escapan con `\` para que cuenten como texto y no
  /// como comodines. `LIKE` ya ignora mayúsculas en ASCII, que es lo único
  /// que hay en los nombres de PokeAPI.
  ///
  /// Es subcadena y no prefijo: con ~1300 filas el recorrido completo es
  /// inmediato, y el índice de `name` tampoco serviría para un prefijo
  /// porque SQLite solo lo aprovecha en `LIKE` con `COLLATE NOCASE`.
  static String? searchPattern(String searchText) {
    final text = searchText.trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      '-',
    );
    if (text.isEmpty) return null;
    final escaped = text.replaceAllMapped(
      RegExp(r'[\\%_]'),
      (m) => '\\${m[0]}',
    );
    return '%$escaped%';
  }

  /// La sentencia de [watchCatalogFiltered] sin ejecutar. Solo para que las
  /// pruebas revisen su `EXPLAIN QUERY PLAN`.
  JoinedSelectStatement<HasResultSet, dynamic> filteredStatementForTesting(
    CatalogQuery query,
  ) => _filtered(query);

  JoinedSelectStatement<HasResultSet, dynamic> _filtered(CatalogQuery query) {
    final statement = _joinTypes();

    final pattern = searchPattern(query.searchText);
    if (pattern != null) {
      statement.where(pokemonEntries.name.like(pattern, escapeChar: '\\'));
    }

    final generationId = query.generationId;
    if (generationId != null) {
      statement.where(pokemonEntries.generationId.equals(generationId));
    }

    final typeIds = query.typeIds;
    if (typeIds.isNotEmpty) {
      // Pokémon que tienen todos los tipos: se cuentan los tipos distintos
      // que coinciden. Recorre idx_pokemon_type_type_id.
      final matching = selectOnly(pokemonTypeEntries)
        ..addColumns([pokemonTypeEntries.pokemonId])
        ..where(pokemonTypeEntries.typeId.isIn(typeIds))
        ..groupBy(
          [pokemonTypeEntries.pokemonId],
          having: pokemonTypeEntries.typeId
              .count(distinct: true)
              .equals(typeIds.length),
        );
      statement.where(pokemonEntries.id.isInQuery(matching));
    }

    final descending = query.sortDirection == SortDirection.descending;
    OrderingTerm by(Expression<Object> e) =>
        descending ? OrderingTerm.desc(e) : OrderingTerm.asc(e);

    statement.orderBy([
      ...switch (query.sortField) {
        CatalogSortField.dexNumber => <OrderingTerm>[],
        CatalogSortField.name => [by(pokemonEntries.name)],
        // `IS NULL` primero en vez de `NULLS LAST`, que pide SQLite 3.30 y
        // no está garantizado en todos los Android.
        CatalogSortField.baseStatTotal => [
          OrderingTerm.asc(pokemonEntries.baseStatTotal.isNull()),
          by(pokemonEntries.baseStatTotal),
        ],
      },
      if (query.sortField == CatalogSortField.dexNumber)
        by(pokemonEntries.dexNumber)
      else
        OrderingTerm.asc(pokemonEntries.dexNumber),
      // Siempre ascendente: dentro de una especie la forma base (id menor)
      // va antes que sus variantes, también en orden descendente.
      OrderingTerm.asc(pokemonEntries.id),
      OrderingTerm.asc(pokemonTypeEntries.slot),
    ]);
    return statement;
  }

  /// Pokémon guardados, total conocido y si terminó la sincronización de
  /// [resource] (RF-FIL-05). Vuelve a emitir cuando cambia `pokemon` o
  /// `sync_metadata`, es decir, con cada página guardada.
  ///
  /// Subconsultas escalares en vez de un JOIN: sin fila en `sync_metadata`
  /// (nunca se sincronizó) sigue saliendo una fila con el conteo.
  Stream<SyncProgress> watchSyncProgress(String resource) {
    final meta = attachedDatabase.syncMetadataEntries;
    return customSelect(
      'SELECT (SELECT COUNT(*) FROM pokemon) AS stored, '
      '(SELECT total_count FROM sync_metadata WHERE resource = ?1) AS total, '
      '(SELECT completed_at IS NOT NULL FROM sync_metadata '
      'WHERE resource = ?1) AS completed',
      variables: [Variable.withString(resource)],
      readsFrom: {pokemonEntries, meta},
    ).watchSingle().map(
      (row) => (
        storedCount: row.read<int>('stored'),
        totalCount: row.readNullable<int>('total'),
        completed: row.readNullable<bool>('completed') ?? false,
      ),
    );
  }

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
    return _joinTypes()..orderBy([
      OrderingTerm.asc(pokemonEntries.dexNumber),
      OrderingTerm.asc(pokemonEntries.id),
      OrderingTerm.asc(pokemonTypeEntries.slot),
    ]);
  }

  /// El JOIN con los tipos, sin orden.
  JoinedSelectStatement<HasResultSet, dynamic> _joinTypes() {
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
