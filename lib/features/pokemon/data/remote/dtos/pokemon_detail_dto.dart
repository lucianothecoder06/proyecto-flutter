/// DTOs de la consulta `PokemonDetail` (RF-DET, ver `pokemon_queries.dart`).
///
/// Igual que los del catálogo, reflejan el JSON tal cual: elegir idioma,
/// limpiar textos vacíos o armar la cadena de evolución lo hacen los mappers.
library;

import 'catalog_page_dto.dart';
import 'json_read.dart';

/// Un Pokémon con todo lo que muestra su ficha.
class PokemonDetailDto {
  const PokemonDetailDto({
    required this.pokemon,
    required this.height,
    required this.weight,
    required this.species,
    required this.stats,
    required this.abilities,
    required this.forms,
    required this.moves,
    this.shinyArtworkUrl,
    this.shinySpriteUrl,
  });

  /// Recibe un elemento de la lista `pokemon` de la respuesta.
  factory PokemonDetailDto.fromJson(Map<String, dynamic> json) {
    final shiny = readField<List<dynamic>>(json, 'shiny');
    final sprite = shiny.isNotEmpty
        ? castField<Map<String, dynamic>>(shiny.first, 'shiny[0]')
        : const <String, dynamic>{};

    return PokemonDetailDto(
      pokemon: PokemonDto.fromJson(json),
      height: readField<int>(json, 'height'),
      weight: readField<int>(json, 'weight'),
      shinyArtworkUrl: readOptional<String>(sprite, 'artwork'),
      shinySpriteUrl: readOptional<String>(sprite, 'sprite'),
      species: SpeciesDto.fromJson(
        readField<Map<String, dynamic>>(json, 'pokemonspecy'),
      ),
      stats: readList(json, 'pokemonstats', StatDto.fromJson),
      abilities: readList(json, 'pokemonabilities', AbilitySlotDto.fromJson),
      forms: readList(json, 'pokemonforms', FormDto.fromJson),
      moves: readList(json, 'pokemonmoves', LearnedMoveDto.fromJson),
    );
  }

  /// Los mismos campos que trae el catálogo.
  final PokemonDto pokemon;

  /// En decímetros y hectogramos, como los da PokeAPI.
  final int height;
  final int weight;
  final String? shinyArtworkUrl;
  final String? shinySpriteUrl;
  final SpeciesDto species;
  final List<StatDto> stats;
  final List<AbilitySlotDto> abilities;
  final List<FormDto> forms;
  final List<LearnedMoveDto> moves;
}

/// La especie del Pokémon: variantes, grupos huevo y cadena de evolución.
class SpeciesDto {
  const SpeciesDto({
    required this.name,
    required this.varieties,
    required this.eggGroups,
    required this.chain,
    this.evolutionChainId,
    this.evolvesFromSpeciesId,
  });

  factory SpeciesDto.fromJson(Map<String, dynamic> json) {
    final chain = readOptional<Map<String, dynamic>>(json, 'evolutionchain');
    return SpeciesDto(
      name: readField<String>(json, 'name'),
      evolutionChainId: readOptional<int>(json, 'evolution_chain_id'),
      evolvesFromSpeciesId: readOptional<int>(json, 'evolves_from_species_id'),
      varieties: readList(json, 'pokemons', PokemonDto.fromJson),
      eggGroups: readList(
        json,
        'pokemonegggroups',
        (item) => EggGroupDto.fromJson(
          readField<Map<String, dynamic>>(item, 'egggroup'),
        ),
      ),
      chain: chain == null
          ? const []
          : readList(chain, 'pokemonspecies', ChainSpeciesDto.fromJson),
    );
  }

  final String name;
  final int? evolutionChainId;
  final int? evolvesFromSpeciesId;

  /// Todos los Pokémon de la especie, incluido este, ordenados por id.
  final List<PokemonDto> varieties;
  final List<EggGroupDto> eggGroups;

  /// Especies de la cadena en orden de Pokédex. Vacía si la especie no
  /// tiene cadena; con un solo elemento si no evoluciona (Tauros).
  final List<ChainSpeciesDto> chain;
}

class EggGroupDto {
  const EggGroupDto({required this.id, required this.name});

  factory EggGroupDto.fromJson(Map<String, dynamic> json) => EggGroupDto(
    id: readField<int>(json, 'id'),
    name: readField<String>(json, 'name'),
  );

  final int id;
  final String name;
}

/// Una especie dentro de la cadena de evolución.
class ChainSpeciesDto {
  const ChainSpeciesDto({
    required this.id,
    required this.name,
    required this.order,
    required this.evolutions,
    this.evolvesFromSpeciesId,
  });

  factory ChainSpeciesDto.fromJson(Map<String, dynamic> json) =>
      ChainSpeciesDto(
        id: readField<int>(json, 'id'),
        name: readField<String>(json, 'name'),
        order: readField<int>(json, 'order'),
        evolvesFromSpeciesId: readOptional<int>(
          json,
          'evolves_from_species_id',
        ),
        evolutions: readList(json, 'pokemonevolutions', EvolutionDto.fromJson),
      );

  final int id;
  final String name;
  final int order;

  /// `null` en la raíz de la cadena.
  final int? evolvesFromSpeciesId;

  /// Formas de llegar a esta especie desde la anterior; vacía en la raíz.
  final List<EvolutionDto> evolutions;
}

/// Una condición de evolución. Casi todos los campos son opcionales: cada
/// evolución usa solo los que le aplican.
class EvolutionDto {
  const EvolutionDto({
    required this.id,
    required this.trigger,
    required this.timeOfDay,
    required this.needsOverworldRain,
    required this.turnUpsideDown,
    this.minLevel,
    this.item,
    this.heldItem,
    this.knownMove,
    this.knownMoveType,
    this.location,
    this.minHappiness,
    this.minAffection,
    this.minBeauty,
    this.genderId,
    this.relativePhysicalStats,
  });

  factory EvolutionDto.fromJson(Map<String, dynamic> json) => EvolutionDto(
    id: readField<int>(json, 'id'),
    trigger: readName(json, 'evolutiontrigger') ?? 'unknown',
    minLevel: readOptional<int>(json, 'min_level'),
    item: readName(json, 'item'),
    heldItem: readName(json, 'held_item'),
    knownMove: readName(json, 'known_move'),
    knownMoveType: readName(json, 'known_move_type'),
    location: readName(json, 'location'),
    minHappiness: readOptional<int>(json, 'min_happiness'),
    minAffection: readOptional<int>(json, 'min_affection'),
    minBeauty: readOptional<int>(json, 'min_beauty'),
    timeOfDay: readOptional<String>(json, 'time_of_day') ?? '',
    genderId: readOptional<int>(json, 'gender_id'),
    needsOverworldRain:
        readOptional<bool>(json, 'needs_overworld_rain') ?? false,
    turnUpsideDown: readOptional<bool>(json, 'turn_upside_down') ?? false,
    relativePhysicalStats: readOptional<int>(json, 'relative_physical_stats'),
  );

  /// Id de `pokemonevolution` en PokeAPI.
  final int id;

  /// `level-up`, `use-item`, `trade`…
  final String trigger;
  final int? minLevel;
  final String? item;
  final String? heldItem;
  final String? knownMove;
  final String? knownMoveType;
  final String? location;
  final int? minHappiness;
  final int? minAffection;
  final int? minBeauty;

  /// `day`, `night` o cadena vacía si no importa la hora.
  final String timeOfDay;

  /// 1 = hembra, 2 = macho.
  final int? genderId;
  final bool needsOverworldRain;
  final bool turnUpsideDown;

  /// Tyrogue: 1 ataque > defensa, -1 menor, 0 iguales.
  final int? relativePhysicalStats;
}

class StatDto {
  const StatDto({
    required this.statId,
    required this.statName,
    required this.baseStat,
    required this.effort,
  });

  factory StatDto.fromJson(Map<String, dynamic> json) {
    final stat = readField<Map<String, dynamic>>(json, 'stat');
    return StatDto(
      statId: readField<int>(stat, 'id'),
      statName: readField<String>(stat, 'name'),
      baseStat: readField<int>(json, 'base_stat'),
      effort: readField<int>(json, 'effort'),
    );
  }

  final int statId;

  /// `hp`, `attack`, `defense`, `special-attack`, `special-defense`, `speed`.
  final String statName;
  final int baseStat;

  /// Puntos de esfuerzo (EV) que da al ser derrotado.
  final int effort;
}

class AbilitySlotDto {
  const AbilitySlotDto({
    required this.slot,
    required this.isHidden,
    required this.ability,
  });

  factory AbilitySlotDto.fromJson(Map<String, dynamic> json) => AbilitySlotDto(
    slot: readField<int>(json, 'slot'),
    isHidden: readField<bool>(json, 'is_hidden'),
    ability: AbilityDto.fromJson(
      readField<Map<String, dynamic>>(json, 'ability'),
    ),
  );

  final int slot;
  final bool isHidden;
  final AbilityDto ability;
}

class AbilityDto {
  const AbilityDto({
    required this.id,
    required this.name,
    required this.effects,
    this.spanishName,
  });

  factory AbilityDto.fromJson(Map<String, dynamic> json) {
    final names = readList(
      json,
      'abilitynames',
      (item) => readField<String>(item, 'name'),
    );
    return AbilityDto(
      id: readField<int>(json, 'id'),
      name: readField<String>(json, 'name'),
      spanishName: names.isEmpty ? null : names.first,
      effects: readList(json, 'abilityeffecttexts', LocalizedTextDto.fromJson),
    );
  }

  final int id;

  /// Nombre interno en inglés (`run-away`).
  final String name;
  final String? spanishName;

  /// Efectos cortos en español y/o inglés, en el orden de PokeAPI.
  final List<LocalizedTextDto> effects;
}

class LocalizedTextDto {
  const LocalizedTextDto({required this.language, required this.text});

  factory LocalizedTextDto.fromJson(Map<String, dynamic> json) =>
      LocalizedTextDto(
        language: readField<String>(
          readField<Map<String, dynamic>>(json, 'language'),
          'name',
        ),
        text: readField<String>(json, 'short_effect'),
      );

  /// Código de idioma de PokeAPI (`es`, `en`).
  final String language;
  final String text;
}

/// Una forma del Pokémon (Unown A, Pikachu con gorra…). Las variantes con
/// estadísticas propias son otros Pokémon y van en [SpeciesDto.varieties].
class FormDto {
  const FormDto({
    required this.id,
    required this.name,
    required this.formName,
    required this.isDefault,
    required this.isMega,
    required this.isBattleOnly,
    this.spriteUrl,
  });

  factory FormDto.fromJson(Map<String, dynamic> json) => FormDto(
    id: readField<int>(json, 'id'),
    name: readField<String>(json, 'name'),
    formName: readOptional<String>(json, 'form_name') ?? '',
    isDefault: readField<bool>(json, 'is_default'),
    isMega: readField<bool>(json, 'is_mega'),
    isBattleOnly: readField<bool>(json, 'is_battle_only'),
    spriteUrl: _spriteOf(json['pokemonformsprites']),
  );

  final int id;
  final String name;

  /// Cadena vacía en la forma por defecto.
  final String formName;
  final bool isDefault;
  final bool isMega;
  final bool isBattleOnly;

  /// Imagen de la forma (home, o la de por defecto). Nula si PokeAPI no la
  /// tiene; la UI cae a la imagen del Pokémon base.
  final String? spriteUrl;

  /// `pokemonformsprites` trae una lista con un objeto `sprites`; la imagen
  /// está en `other.home.front_default`, o en `front_default` si falta.
  static String? _spriteOf(Object? raw) {
    if (raw is! List || raw.isEmpty) return null;
    final first = raw.first;
    if (first is! Map) return null;
    final sprites = first['sprites'];
    if (sprites is! Map) return null;
    final other = sprites['other'];
    final home = other is Map ? other['home'] : null;
    final url =
        (home is Map ? home['front_default'] : null) ??
        sprites['front_default'];
    return url is String && url.isNotEmpty ? url : null;
  }
}

/// Un movimiento que aprende el Pokémon en una versión y por un método.
class LearnedMoveDto {
  const LearnedMoveDto({
    required this.moveId,
    required this.moveName,
    required this.versionGroupId,
    required this.versionGroupName,
    required this.methodId,
    required this.methodName,
    required this.level,
  });

  factory LearnedMoveDto.fromJson(Map<String, dynamic> json) {
    final move = readField<Map<String, dynamic>>(json, 'move');
    final group = readField<Map<String, dynamic>>(json, 'versiongroup');
    final method = readField<Map<String, dynamic>>(json, 'movelearnmethod');
    return LearnedMoveDto(
      moveId: readField<int>(move, 'id'),
      moveName: readField<String>(move, 'name'),
      versionGroupId: readField<int>(group, 'id'),
      versionGroupName: readField<String>(group, 'name'),
      methodId: readField<int>(method, 'id'),
      methodName: readField<String>(method, 'name'),
      level: readField<int>(json, 'level'),
    );
  }

  final int moveId;
  final String moveName;
  final int versionGroupId;

  /// `red-blue`, `scarlet-violet`…
  final String versionGroupName;
  final int methodId;

  /// `level-up`, `egg`, `tutor`, `machine`…
  final String methodName;

  /// Nivel al que lo aprende; 0 si el método no es por nivel.
  final int level;
}

/// Datos de batalla de un movimiento (consulta `MoveDetails`, v6).
class MoveDetailDto {
  const MoveDetailDto({
    required this.id,
    required this.name,
    this.power,
    this.accuracy,
    this.pp,
    this.priority,
    this.typeId,
    this.damageClassId,
    this.spanishName,
    this.flavorTexts = const [],
  });

  /// Recibe un elemento de la lista `move` de la respuesta.
  factory MoveDetailDto.fromJson(Map<String, dynamic> json) {
    final names = readList(
      json,
      'movenames',
      (item) => readField<String>(item, 'name'),
    );
    return MoveDetailDto(
      id: readField<int>(json, 'id'),
      name: readField<String>(json, 'name'),
      power: readOptional<int>(json, 'power'),
      accuracy: readOptional<int>(json, 'accuracy'),
      pp: readOptional<int>(json, 'pp'),
      priority: readOptional<int>(json, 'priority'),
      typeId: readOptional<int>(json, 'type_id'),
      damageClassId: readOptional<int>(json, 'move_damage_class_id'),
      spanishName: names.isEmpty ? null : names.first,
      flavorTexts: readList(
        json,
        'moveflavortexts',
        (item) => (
          language: readField<String>(
            readField<Map<String, dynamic>>(item, 'language'),
            'name',
          ),
          text: readField<String>(item, 'flavor_text'),
        ),
      ),
    );
  }

  final int id;
  final String name;
  final int? power;
  final int? accuracy;
  final int? pp;
  final int? priority;
  final int? typeId;

  /// 1 = estado, 2 = físico, 3 = especial.
  final int? damageClassId;
  final String? spanishName;

  /// Descripción más reciente en cada idioma (`es`, `en`).
  final List<({String language, String text})> flavorTexts;
}
