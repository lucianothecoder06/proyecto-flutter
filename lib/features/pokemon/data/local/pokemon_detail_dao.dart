import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import 'detail_tables.dart';
import 'pokemon_dao.dart';
import 'pokemon_fingerprints.dart';
import 'tables.dart';

part 'pokemon_detail_dao.g.dart';

/// Un movimiento aprendido con su versión y método ya resueltos.
class LearnedMoveEntry {
  const LearnedMoveEntry({
    required this.move,
    required this.versionGroup,
    required this.method,
    required this.level,
  });

  final MoveRow move;
  final VersionGroupRow versionGroup;
  final MoveLearnMethodRow method;
  final int level;
}

/// Todo lo guardado de un Pokémon para armar su ficha.
class DetailEntry {
  const DetailEntry({
    required this.pokemon,
    required this.stats,
    required this.abilities,
    required this.moves,
    required this.eggGroups,
    required this.forms,
    required this.varieties,
    required this.chain,
    required this.evolutions,
  });

  final CatalogEntry pokemon;
  final List<(PokemonStatRow, StatRow)> stats;
  final List<(PokemonAbilityRow, AbilityRow)> abilities;
  final List<LearnedMoveEntry> moves;
  final List<EggGroupRow> eggGroups;
  final List<PokemonFormRow> forms;
  final List<CatalogEntry> varieties;

  /// Especies de la cadena de evolución, en el orden de PokeAPI. Vacía si
  /// la ficha no se descargó o la especie no tiene cadena.
  final List<SpeciesRow> chain;

  /// Condiciones de evolución de las especies de [chain].
  final List<EvolutionRow> evolutions;
}

/// Filas de la ficha de un Pokémon, listas para [PokemonDetailDao.saveDetail].
///
/// Las tablas de consulta (estadísticas, habilidades, movimientos…) van sin
/// repetir y se guardan por upsert; las de relación se reemplazan enteras.
class DetailRows {
  const DetailRows({
    required this.pokemonId,
    required this.speciesId,
    required this.pokemon,
    required this.varieties,
    required this.types,
    required this.pokemonTypes,
    required this.stats,
    required this.pokemonStats,
    required this.abilities,
    required this.pokemonAbilities,
    required this.moves,
    required this.versionGroups,
    required this.learnMethods,
    required this.pokemonMoves,
    required this.species,
    required this.evolutions,
    required this.eggGroups,
    required this.speciesEggGroups,
    required this.forms,
  });

  final int pokemonId;
  final int speciesId;

  /// El Pokémon con los campos del catálogo y los del detalle.
  final PokemonEntriesCompanion pokemon;

  /// Las demás variantes de la especie, solo con los campos del catálogo.
  final List<PokemonEntriesCompanion> varieties;
  final List<TypeEntriesCompanion> types;

  /// Tipos del Pokémon y de sus variantes.
  final List<PokemonTypeEntriesCompanion> pokemonTypes;
  final List<StatEntriesCompanion> stats;
  final List<PokemonStatEntriesCompanion> pokemonStats;
  final List<AbilityEntriesCompanion> abilities;
  final List<PokemonAbilityEntriesCompanion> pokemonAbilities;
  final List<MoveEntriesCompanion> moves;
  final List<VersionGroupEntriesCompanion> versionGroups;
  final List<MoveLearnMethodEntriesCompanion> learnMethods;
  final List<PokemonMoveEntriesCompanion> pokemonMoves;

  /// La especie del Pokémon y todas las de su cadena.
  final List<SpeciesEntriesCompanion> species;
  final List<EvolutionEntriesCompanion> evolutions;
  final List<EggGroupEntriesCompanion> eggGroups;
  final List<SpeciesEggGroupEntriesCompanion> speciesEggGroups;
  final List<PokemonFormEntriesCompanion> forms;
}

@DriftAccessor(
  tables: [
    PokemonEntries,
    TypeEntries,
    PokemonTypeEntries,
    StatEntries,
    PokemonStatEntries,
    AbilityEntries,
    PokemonAbilityEntries,
    MoveEntries,
    VersionGroupEntries,
    MoveLearnMethodEntries,
    PokemonMoveEntries,
    SpeciesEntries,
    EvolutionEntries,
    EggGroupEntries,
    SpeciesEggGroupEntries,
    PokemonFormEntries,
  ],
)
class PokemonDetailDao extends DatabaseAccessor<AppDatabase>
    with _$PokemonDetailDaoMixin {
  PokemonDetailDao(super.attachedDatabase);

  PokemonDao get _catalog => attachedDatabase.pokemonDao;

  /// Ficha de [id], o `null` si ese Pokémon no está en la base.
  ///
  /// Vuelve a emitir cuando cambia cualquiera de las tablas de la ficha: al
  /// guardarse la descarga, o si la sincronización del catálogo actualiza el
  /// Pokémon o sus variantes.
  Stream<DetailEntry?> watchDetail(int id) => customSelect(
    'SELECT detail_fetched_at FROM pokemon WHERE id = ?',
    variables: [Variable.withInt(id)],
    readsFrom: {
      pokemonEntries,
      typeEntries,
      pokemonTypeEntries,
      statEntries,
      pokemonStatEntries,
      abilityEntries,
      pokemonAbilityEntries,
      moveEntries,
      versionGroupEntries,
      moveLearnMethodEntries,
      pokemonMoveEntries,
      speciesEntries,
      evolutionEntries,
      eggGroupEntries,
      speciesEggGroupEntries,
      pokemonFormEntries,
    },
  ).watch().asyncMap((_) => getDetail(id));

  /// Cuándo se guardó la ficha de [id]; `null` si nunca, o si el Pokémon no
  /// está en la base.
  Future<DateTime?> detailFetchedAt(int id) async {
    final query = selectOnly(pokemonEntries)
      ..addColumns([pokemonEntries.detailFetchedAt])
      ..where(pokemonEntries.id.equals(id));
    final row = await query.getSingleOrNull();
    return row?.read(pokemonEntries.detailFetchedAt);
  }

  /// Lee la ficha en una transacción, para no mezclar datos de antes y
  /// después de una descarga que se guarde a la vez.
  Future<DetailEntry?> getDetail(int id) => transaction(() async {
    final pokemon = await _catalog.getEntry(id);
    if (pokemon == null) return null;
    final speciesId = pokemon.pokemon.dexNumber;

    final stats =
        await (select(pokemonStatEntries).join([
                innerJoin(
                  statEntries,
                  statEntries.id.equalsExp(pokemonStatEntries.statId),
                ),
              ])
              ..where(pokemonStatEntries.pokemonId.equals(id))
              ..orderBy([OrderingTerm.asc(pokemonStatEntries.statId)]))
            .map(
              (r) =>
                  (r.readTable(pokemonStatEntries), r.readTable(statEntries)),
            )
            .get();

    final abilities =
        await (select(pokemonAbilityEntries).join([
                innerJoin(
                  abilityEntries,
                  abilityEntries.id.equalsExp(pokemonAbilityEntries.abilityId),
                ),
              ])
              ..where(pokemonAbilityEntries.pokemonId.equals(id))
              ..orderBy([OrderingTerm.asc(pokemonAbilityEntries.slot)]))
            .map(
              (r) => (
                r.readTable(pokemonAbilityEntries),
                r.readTable(abilityEntries),
              ),
            )
            .get();

    final moves =
        await (select(pokemonMoveEntries).join([
                innerJoin(
                  moveEntries,
                  moveEntries.id.equalsExp(pokemonMoveEntries.moveId),
                ),
                innerJoin(
                  versionGroupEntries,
                  versionGroupEntries.id.equalsExp(
                    pokemonMoveEntries.versionGroupId,
                  ),
                ),
                innerJoin(
                  moveLearnMethodEntries,
                  moveLearnMethodEntries.id.equalsExp(
                    pokemonMoveEntries.learnMethodId,
                  ),
                ),
              ])
              ..where(pokemonMoveEntries.pokemonId.equals(id))
              ..orderBy([
                OrderingTerm.asc(pokemonMoveEntries.versionGroupId),
                OrderingTerm.asc(pokemonMoveEntries.learnMethodId),
                OrderingTerm.asc(pokemonMoveEntries.level),
                OrderingTerm.asc(pokemonMoveEntries.moveId),
              ]))
            .map((r) {
              return LearnedMoveEntry(
                move: r.readTable(moveEntries),
                versionGroup: r.readTable(versionGroupEntries),
                method: r.readTable(moveLearnMethodEntries),
                level: r.readTable(pokemonMoveEntries).level,
              );
            })
            .get();

    final eggGroups =
        await (select(speciesEggGroupEntries).join([
                innerJoin(
                  eggGroupEntries,
                  eggGroupEntries.id.equalsExp(
                    speciesEggGroupEntries.eggGroupId,
                  ),
                ),
              ])
              ..where(speciesEggGroupEntries.speciesId.equals(speciesId))
              ..orderBy([OrderingTerm.asc(eggGroupEntries.id)]))
            .map((r) => r.readTable(eggGroupEntries))
            .get();

    final forms =
        await (select(pokemonFormEntries)
              ..where((f) => f.pokemonId.equals(id))
              ..orderBy([(f) => OrderingTerm.asc(f.sortOrder)]))
            .get();

    final species = await (select(
      speciesEntries,
    )..where((s) => s.id.equals(speciesId))).getSingleOrNull();
    final chainId = species?.evolutionChainId;
    final chain = chainId == null
        ? <SpeciesRow>[]
        : await (select(speciesEntries)
                ..where((s) => s.evolutionChainId.equals(chainId))
                ..orderBy([
                  (s) => OrderingTerm.asc(s.sortOrder),
                  (s) => OrderingTerm.asc(s.id),
                ]))
              .get();
    final evolutions = chain.isEmpty
        ? <EvolutionRow>[]
        : await (select(evolutionEntries)
                ..where((e) => e.speciesId.isIn([for (final s in chain) s.id]))
                ..orderBy([(e) => OrderingTerm.asc(e.id)]))
              .get();

    return DetailEntry(
      pokemon: pokemon,
      stats: stats,
      abilities: abilities,
      moves: moves,
      eggGroups: eggGroups,
      forms: forms,
      varieties: await _catalog.getSpeciesEntries(speciesId),
      chain: chain,
      evolutions: evolutions,
    );
  });

  /// Guarda la ficha completa en UNA transacción: o queda todo, o nada.
  ///
  /// - Las tablas de consulta van por upsert, así otro Pokémon que comparta
  ///   habilidad o movimiento no pierde nada.
  /// - Las relaciones del Pokémon (estadísticas, habilidades, movimientos,
  ///   formas, tipos, grupos huevo, evoluciones de la cadena) se borran y se
  ///   vuelven a insertar: si PokeAPI quitó algo, no queda la fila vieja.
  /// - Las variantes se guardan con los campos del catálogo; el upsert solo
  ///   escribe las columnas presentes, así no se borra su detalle si ya
  ///   estaba descargado.
  Future<void> saveDetail(DetailRows rows) => transaction(() async {
    final pokemonIds = {
      rows.pokemonId,
      for (final v in rows.varieties) v.id.value,
    };
    final speciesIds = [for (final s in rows.species) s.id.value];

    await batch((b) {
      b.insertAllOnConflictUpdate(typeEntries, rows.types);
      b.insertAllOnConflictUpdate(pokemonEntries, rows.varieties);
      b.insertAllOnConflictUpdate(pokemonEntries, [rows.pokemon]);
      b.deleteWhere(pokemonTypeEntries, (t) => t.pokemonId.isIn(pokemonIds));
      b.insertAll(pokemonTypeEntries, rows.pokemonTypes);

      b.insertAllOnConflictUpdate(statEntries, rows.stats);
      b.insertAllOnConflictUpdate(abilityEntries, rows.abilities);
      b.insertAllOnConflictUpdate(moveEntries, rows.moves);
      b.insertAllOnConflictUpdate(versionGroupEntries, rows.versionGroups);
      b.insertAllOnConflictUpdate(moveLearnMethodEntries, rows.learnMethods);
      b.insertAllOnConflictUpdate(eggGroupEntries, rows.eggGroups);
      b.insertAllOnConflictUpdate(speciesEntries, rows.species);

      b.deleteWhere(
        pokemonStatEntries,
        (t) => t.pokemonId.equals(rows.pokemonId),
      );
      b.insertAll(pokemonStatEntries, rows.pokemonStats);
      b.deleteWhere(
        pokemonAbilityEntries,
        (t) => t.pokemonId.equals(rows.pokemonId),
      );
      b.insertAll(pokemonAbilityEntries, rows.pokemonAbilities);
      b.deleteWhere(
        pokemonMoveEntries,
        (t) => t.pokemonId.equals(rows.pokemonId),
      );
      b.insertAll(pokemonMoveEntries, rows.pokemonMoves);
      b.deleteWhere(
        pokemonFormEntries,
        (t) => t.pokemonId.equals(rows.pokemonId),
      );
      b.insertAllOnConflictUpdate(pokemonFormEntries, rows.forms);
      b.deleteWhere(
        speciesEggGroupEntries,
        (t) => t.speciesId.equals(rows.speciesId),
      );
      b.insertAll(speciesEggGroupEntries, rows.speciesEggGroups);
      b.deleteWhere(evolutionEntries, (t) => t.speciesId.isIn(speciesIds));
      b.insertAllOnConflictUpdate(evolutionEntries, rows.evolutions);
    });
    // La ficha también escribe filas de `pokemon` (y de sus variantes): la
    // huella tiene que seguirlas, o la revisión las vería como alteradas.
    await attachedDatabase.pokemonDao.stampFingerprints(pokemonIds);
  });
}
