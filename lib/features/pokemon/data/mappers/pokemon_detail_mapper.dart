import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/pokemon_detail.dart';
import '../local/pokemon_detail_dao.dart';
import '../remote/dtos/pokemon_detail_dto.dart';
import 'pokemon_mapper.dart';

/// Conversiones de la ficha (RF-DET): DTO → filas de Drift → entidad.
///
/// Como en el catálogo, nunca se pasa del DTO a la entidad: la ficha se
/// guarda primero y la UI la lee de la base (D6).
abstract final class PokemonDetailMapper {
  /// Idiomas del efecto de una habilidad, del preferido al de respaldo.
  static const effectLanguages = ['es', 'en'];

  /// `move_damage_class_id` de PokeAPI → clase del movimiento.
  static const damageClasses = {1: 'status', 2: 'physical', 3: 'special'};

  /// DTO → filas para [PokemonDetailDao.saveDetail]. [fetchedAt] queda en
  /// `pokemon.detail_fetched_at` para saber si la ficha está vieja.
  ///
  /// [moveDetails] son los datos de batalla de la consulta `MoveDetails`. Si
  /// no llegaron, los movimientos se guardan solo con su nombre y, como el
  /// guardado hace upsert, no se borran los datos que ya hubiera.
  static DetailRows toRows(
    PokemonDetailDto dto, {
    required DateTime fetchedAt,
    List<MoveDetailDto> moveDetails = const [],
  }) {
    final battle = {for (final d in moveDetails) d.id: d};
    final id = dto.pokemon.id;
    final speciesId = dto.pokemon.speciesId;
    final varieties = [
      for (final v in dto.species.varieties)
        if (v.id != id) v,
    ];

    // Tipos del Pokémon y de sus variantes, como una página del catálogo.
    final catalog = PokemonMapper.toRows([dto.pokemon, ...varieties]);

    final versionGroups = <int, VersionGroupEntriesCompanion>{};
    final methods = <int, MoveLearnMethodEntriesCompanion>{};
    final moves = <int, MoveEntriesCompanion>{};
    final pokemonMoves = <PokemonMoveEntriesCompanion>[];
    for (final m in dto.moves) {
      versionGroups.putIfAbsent(
        m.versionGroupId,
        () => VersionGroupEntriesCompanion.insert(
          id: Value(m.versionGroupId),
          name: m.versionGroupName,
        ),
      );
      methods.putIfAbsent(
        m.methodId,
        () => MoveLearnMethodEntriesCompanion.insert(
          id: Value(m.methodId),
          name: m.methodName,
        ),
      );
      moves.putIfAbsent(
        m.moveId,
        () => _moveRow(m.moveId, m.moveName, battle[m.moveId]),
      );
      pokemonMoves.add(
        PokemonMoveEntriesCompanion.insert(
          pokemonId: id,
          versionGroupId: m.versionGroupId,
          learnMethodId: m.methodId,
          moveId: m.moveId,
          level: m.level,
        ),
      );
    }

    return DetailRows(
      pokemonId: id,
      speciesId: speciesId,
      pokemon: PokemonMapper.toPokemonRow(dto.pokemon).copyWith(
        height: Value(dto.height),
        weight: Value(dto.weight),
        shinyArtworkUrl: Value(dto.shinyArtworkUrl),
        shinySpriteUrl: Value(dto.shinySpriteUrl),
        // El total también se puede sacar de las estadísticas recién bajadas.
        baseStatTotal: Value(
          dto.pokemon.baseStatTotal ??
              dto.stats.fold<int>(0, (sum, s) => sum + s.baseStat),
        ),
        detailFetchedAt: Value(fetchedAt),
      ),
      varieties: [for (final v in varieties) PokemonMapper.toPokemonRow(v)],
      types: catalog.types,
      pokemonTypes: catalog.pokemonTypes,
      stats: [
        for (final s in dto.stats)
          StatEntriesCompanion.insert(id: Value(s.statId), name: s.statName),
      ],
      pokemonStats: [
        for (final s in dto.stats)
          PokemonStatEntriesCompanion.insert(
            pokemonId: id,
            statId: s.statId,
            baseStat: s.baseStat,
            effort: s.effort,
          ),
      ],
      abilities: [for (final a in dto.abilities) _abilityRow(a.ability)],
      pokemonAbilities: [
        for (final a in dto.abilities)
          PokemonAbilityEntriesCompanion.insert(
            pokemonId: id,
            slot: a.slot,
            abilityId: a.ability.id,
            isHidden: a.isHidden,
          ),
      ],
      moves: moves.values.toList(),
      versionGroups: versionGroups.values.toList(),
      learnMethods: methods.values.toList(),
      pokemonMoves: pokemonMoves,
      species: _speciesRows(dto),
      evolutions: [
        for (final s in dto.species.chain)
          for (final e in s.evolutions) _evolutionRow(s.id, e),
      ],
      eggGroups: [
        for (final g in dto.species.eggGroups)
          EggGroupEntriesCompanion.insert(id: Value(g.id), name: g.name),
      ],
      speciesEggGroups: [
        for (final g in dto.species.eggGroups)
          SpeciesEggGroupEntriesCompanion.insert(
            speciesId: speciesId,
            eggGroupId: g.id,
          ),
      ],
      forms: [
        for (final (i, f) in dto.forms.indexed)
          PokemonFormEntriesCompanion.insert(
            id: Value(f.id),
            pokemonId: id,
            name: f.name,
            formName: Value(f.formName.isEmpty ? null : f.formName),
            isDefault: f.isDefault,
            isMega: f.isMega,
            isBattleOnly: f.isBattleOnly,
            spriteUrl: Value(f.spriteUrl),
            sortOrder: i,
          ),
      ],
    );
  }

  /// Elige el efecto corto según [effectLanguages]: español si existe, si no
  /// inglés; nulo si PokeAPI no tiene ninguno de los dos.
  static LocalizedTextDto? pickEffect(List<LocalizedTextDto> effects) {
    for (final language in effectLanguages) {
      for (final e in effects) {
        if (e.language == language && e.text.trim().isNotEmpty) return e;
      }
    }
    return null;
  }

  static MoveEntriesCompanion _moveRow(int id, String name, MoveDetailDto? d) {
    final row = MoveEntriesCompanion.insert(id: Value(id), name: name);
    if (d == null) return row;
    String? flavor(String language) {
      for (final f in d.flavorTexts) {
        if (f.language != language) continue;
        // PokeAPI trae saltos de línea y \f del texto del juego.
        final text = f.text.replaceAll(RegExp(r'\s+'), ' ').trim();
        return text.isEmpty ? null : text;
      }
      return null;
    }

    return row.copyWith(
      power: Value(d.power),
      accuracy: Value(d.accuracy),
      pp: Value(d.pp),
      priority: Value(d.priority),
      typeId: Value(d.typeId),
      damageClass: Value(damageClasses[d.damageClassId]),
      spanishName: Value(d.spanishName),
      flavorTextEs: Value(flavor('es')),
      flavorTextEn: Value(flavor('en')),
    );
  }

  static AbilityEntriesCompanion _abilityRow(AbilityDto a) {
    final effect = pickEffect(a.effects);
    return AbilityEntriesCompanion.insert(
      id: Value(a.id),
      name: a.name,
      spanishName: Value(a.spanishName),
      shortEffect: Value(effect?.text),
      shortEffectLanguage: Value(effect?.language),
    );
  }

  /// La especie del Pokémon y todas las de su cadena. Si la cadena no llegó,
  /// al menos la propia especie, para colgarle los grupos huevo.
  static List<SpeciesEntriesCompanion> _speciesRows(PokemonDetailDto dto) {
    final chainId = dto.species.evolutionChainId;
    final rows = <int, SpeciesEntriesCompanion>{
      for (final s in dto.species.chain)
        s.id: SpeciesEntriesCompanion.insert(
          id: Value(s.id),
          name: s.name,
          evolutionChainId: Value(chainId),
          evolvesFromSpeciesId: Value(s.evolvesFromSpeciesId),
          sortOrder: Value(s.order),
        ),
    };
    rows.putIfAbsent(
      dto.pokemon.speciesId,
      () => SpeciesEntriesCompanion.insert(
        id: Value(dto.pokemon.speciesId),
        name: dto.species.name,
        evolutionChainId: Value(chainId),
        evolvesFromSpeciesId: Value(dto.species.evolvesFromSpeciesId),
      ),
    );
    return rows.values.toList();
  }

  static EvolutionEntriesCompanion _evolutionRow(
    int speciesId,
    EvolutionDto e,
  ) => EvolutionEntriesCompanion.insert(
    id: Value(e.id),
    speciesId: speciesId,
    trigger: e.trigger,
    minLevel: Value(e.minLevel),
    item: Value(e.item),
    heldItem: Value(e.heldItem),
    knownMove: Value(e.knownMove),
    knownMoveType: Value(e.knownMoveType),
    location: Value(e.location),
    minHappiness: Value(e.minHappiness),
    minAffection: Value(e.minAffection),
    minBeauty: Value(e.minBeauty),
    // PokeAPI manda cadena vacía cuando no importa la hora.
    timeOfDay: Value(e.timeOfDay.isEmpty ? null : e.timeOfDay),
    genderId: Value(e.genderId),
    needsOverworldRain: Value(e.needsOverworldRain),
    turnUpsideDown: Value(e.turnUpsideDown),
    relativePhysicalStats: Value(e.relativePhysicalStats),
  );

  /// Filas de Drift → entidad del dominio.
  static PokemonDetail toEntity(DetailEntry entry) {
    final row = entry.pokemon.pokemon;
    final chain = entry.chain;
    return PokemonDetail(
      pokemon: PokemonMapper.toEntity(entry.pokemon),
      height: row.height,
      weight: row.weight,
      shinyArtworkUrl: row.shinyArtworkUrl,
      shinySpriteUrl: row.shinySpriteUrl,
      fetchedAt: row.detailFetchedAt,
      stats: [
        for (final (s, stat) in entry.stats)
          PokemonStat(
            id: stat.id,
            name: stat.name,
            baseStat: s.baseStat,
            effort: s.effort,
          ),
      ],
      abilities: [
        for (final (a, ability) in entry.abilities)
          PokemonAbility(
            id: ability.id,
            name: ability.name,
            spanishName: ability.spanishName,
            slot: a.slot,
            isHidden: a.isHidden,
            shortEffect: ability.shortEffect,
            shortEffectLanguage: ability.shortEffectLanguage,
          ),
      ],
      moves: [
        for (final m in entry.moves)
          PokemonMove(
            moveId: m.move.id,
            name: m.move.name,
            versionGroupId: m.versionGroup.id,
            versionGroup: m.versionGroup.name,
            learnMethod: m.method.name,
            level: m.level,
            power: m.move.power,
            accuracy: m.move.accuracy,
            pp: m.move.pp,
            priority: m.move.priority,
            typeId: m.move.typeId,
            damageClass: m.move.damageClass,
            spanishName: m.move.spanishName,
            flavorTextEs: m.move.flavorTextEs,
            flavorTextEn: m.move.flavorTextEn,
          ),
      ],
      eggGroups: [
        for (final g in entry.eggGroups) EggGroup(id: g.id, name: g.name),
      ],
      forms: [
        for (final f in entry.forms)
          PokemonForm(
            id: f.id,
            name: f.name,
            formName: f.formName,
            isDefault: f.isDefault,
            isMega: f.isMega,
            isBattleOnly: f.isBattleOnly,
            spriteUrl: f.spriteUrl,
          ),
      ],
      varieties: [for (final v in entry.varieties) PokemonMapper.toEntity(v)],
      evolutionChain: chain.isEmpty || chain.first.evolutionChainId == null
          ? null
          : EvolutionChain(
              id: chain.first.evolutionChainId!,
              species: [
                for (final s in chain)
                  EvolutionSpecies(
                    speciesId: s.id,
                    name: s.name,
                    evolvesFromSpeciesId: s.evolvesFromSpeciesId,
                    conditions: [
                      for (final e in entry.evolutions)
                        if (e.speciesId == s.id) _condition(e),
                    ],
                  ),
              ],
            ),
    );
  }

  static EvolutionCondition _condition(EvolutionRow e) => EvolutionCondition(
    trigger: e.trigger,
    minLevel: e.minLevel,
    item: e.item,
    heldItem: e.heldItem,
    knownMove: e.knownMove,
    knownMoveType: e.knownMoveType,
    location: e.location,
    minHappiness: e.minHappiness,
    minAffection: e.minAffection,
    minBeauty: e.minBeauty,
    timeOfDay: e.timeOfDay,
    genderId: e.genderId,
    needsOverworldRain: e.needsOverworldRain,
    turnUpsideDown: e.turnUpsideDown,
    relativePhysicalStats: e.relativePhysicalStats,
  );
}
