import 'pokemon.dart';

/// Ficha completa de un Pokémon (RF-DET) tal como la usa el dominio.
///
/// Dart puro (RNF-MAN-02). Se arma siempre desde la base local (D6): si la
/// ficha aún no se descargó, [pokemon] trae los datos del catálogo, las
/// listas llegan vacías y [fetchedAt] es nulo; así la UI puede pintar la
/// cabecera mientras baja el resto.
class PokemonDetail {
  const PokemonDetail({
    required this.pokemon,
    this.height,
    this.weight,
    this.shinyArtworkUrl,
    this.shinySpriteUrl,
    this.stats = const [],
    this.abilities = const [],
    this.moves = const [],
    this.eggGroups = const [],
    this.forms = const [],
    this.varieties = const [],
    this.evolutionChain,
    this.fetchedAt,
  });

  /// Los datos del catálogo: nombre, número, tipos, imágenes, total base.
  final Pokemon pokemon;

  /// Altura en decímetros y peso en hectogramos, como los da PokeAPI.
  final int? height;
  final int? weight;
  final String? shinyArtworkUrl;
  final String? shinySpriteUrl;

  /// Las seis estadísticas base en el orden de PokeAPI (hp primero).
  final List<PokemonStat> stats;

  /// Por `slot`; la oculta tiene [PokemonAbility.isHidden].
  final List<PokemonAbility> abilities;

  /// De todas las versiones, ordenados por versión, método y nivel.
  final List<PokemonMove> moves;
  final List<EggGroup> eggGroups;

  /// Formas cosméticas del propio Pokémon (Unown A, B…).
  final List<PokemonForm> forms;

  /// Todos los Pokémon de la especie (regionales, megas…), este incluido,
  /// ordenados por id. Vacía si el catálogo aún no los tiene.
  final List<Pokemon> varieties;

  /// Nula si no se descargó o la especie no tiene cadena.
  final EvolutionChain? evolutionChain;

  /// Cuándo se guardó la ficha; nulo si solo hay datos del catálogo.
  final DateTime? fetchedAt;

  /// `true` si la ficha completa está guardada en la base.
  bool get isDownloaded => fetchedAt != null;

  /// En metros y kilogramos, para mostrar.
  double? get heightMeters => height == null ? null : height! / 10;
  double? get weightKilograms => weight == null ? null : weight! / 10;

  /// Suma de [stats]; coincide con `pokemon.baseStatTotal` cuando ambos
  /// están.
  int? get baseStatTotal => stats.isEmpty
      ? pokemon.baseStatTotal
      : stats.fold<int>(0, (sum, s) => sum + s.baseStat);

  @override
  String toString() =>
      'PokemonDetail(${pokemon.name}, '
      '${isDownloaded ? 'descargado' : 'solo catálogo'})';
}

/// Una estadística base (`hp`, `attack`, `defense`, `special-attack`,
/// `special-defense`, `speed`).
class PokemonStat {
  const PokemonStat({
    required this.id,
    required this.name,
    required this.baseStat,
    required this.effort,
  });

  final int id;
  final String name;
  final int baseStat;

  /// Puntos de esfuerzo (EV) que da al ser derrotado.
  final int effort;

  (int, String, int, int) get _key => (id, name, baseStat, effort);

  @override
  bool operator ==(Object other) => other is PokemonStat && other._key == _key;

  @override
  int get hashCode => _key.hashCode;

  @override
  String toString() => 'PokemonStat($name: $baseStat)';
}

class PokemonAbility {
  const PokemonAbility({
    required this.id,
    required this.name,
    required this.slot,
    required this.isHidden,
    this.spanishName,
    this.shortEffect,
    this.shortEffectLanguage,
  });

  final int id;

  /// Nombre interno de PokeAPI (`run-away`).
  final String name;
  final String? spanishName;
  final int slot;
  final bool isHidden;

  /// Efecto corto en español si PokeAPI lo tiene; si no, en inglés.
  final String? shortEffect;

  /// `es` o `en`: en qué idioma quedó [shortEffect].
  final String? shortEffectLanguage;

  /// El nombre en español si existe; si no, el interno.
  String get displayName => spanishName ?? name;

  (int, String, String?, int, bool, String?, String?) get _key =>
      (id, name, spanishName, slot, isHidden, shortEffect, shortEffectLanguage);

  @override
  bool operator ==(Object other) =>
      other is PokemonAbility && other._key == _key;

  @override
  int get hashCode => _key.hashCode;

  @override
  String toString() => 'PokemonAbility($name${isHidden ? ', oculta' : ''})';
}

/// Un movimiento que aprende el Pokémon en una versión y por un método.
class PokemonMove {
  const PokemonMove({
    required this.moveId,
    required this.name,
    required this.versionGroupId,
    required this.versionGroup,
    required this.learnMethod,
    required this.level,
    this.power,
    this.accuracy,
    this.pp,
    this.priority,
    this.typeId,
    this.damageClass,
    this.spanishName,
    this.flavorTextEs,
    this.flavorTextEn,
  });

  final int moveId;
  final String name;
  final int versionGroupId;

  /// `red-blue`, `scarlet-violet`…
  final String versionGroup;

  /// `level-up`, `egg`, `tutor`, `machine`…
  final String learnMethod;

  /// Nivel al que lo aprende; 0 si [learnMethod] no es por nivel.
  final int level;

  // Datos de batalla (v6). Todos nulos si la ficha se guardó sin ellos.

  /// Nulo en los de estado o de poder variable.
  final int? power;

  /// Nulo si nunca falla.
  final int? accuracy;
  final int? pp;
  final int? priority;

  /// Id de tipo de PokeAPI (1 = normal … 18 = hada).
  final int? typeId;

  /// `physical`, `special` o `status`.
  final String? damageClass;
  final String? spanishName;
  final String? flavorTextEs;
  final String? flavorTextEn;

  /// `true` si llegaron los datos de batalla.
  bool get hasBattleData => typeId != null || damageClass != null;

  /// Descripción en [language] (`es` o `en`) o, si no la hay, en el otro
  /// idioma; con el idioma en que quedó, para avisar si no coincide.
  ({String text, String language})? flavorText(String language) {
    final es = flavorTextEs;
    final en = flavorTextEn;
    final preferred = language == 'en' ? en : es;
    if (preferred != null) return (text: preferred, language: language);
    if (language == 'en' && es != null) return (text: es, language: 'es');
    if (language != 'en' && en != null) return (text: en, language: 'en');
    return null;
  }

  Object get _key => (
    (moveId, name, versionGroupId, versionGroup, learnMethod, level),
    (power, accuracy, pp, priority, typeId, damageClass),
    (spanishName, flavorTextEs, flavorTextEn),
  );

  @override
  bool operator ==(Object other) => other is PokemonMove && other._key == _key;

  @override
  int get hashCode => _key.hashCode;

  @override
  String toString() => 'PokemonMove($name, $versionGroup, $learnMethod)';
}

class EggGroup {
  const EggGroup({required this.id, required this.name});

  final int id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is EggGroup && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  @override
  String toString() => 'EggGroup($name)';
}

/// Forma cosmética de un Pokémon. Las variantes con estadísticas propias van
/// en [PokemonDetail.varieties].
class PokemonForm {
  const PokemonForm({
    required this.id,
    required this.name,
    required this.isDefault,
    required this.isMega,
    required this.isBattleOnly,
    this.formName,
    this.spriteUrl,
  });

  final int id;
  final String name;

  /// Nulo en la forma por defecto.
  final String? formName;
  final bool isDefault;
  final bool isMega;
  final bool isBattleOnly;

  /// Imagen propia de la forma; nula si no tiene. Sin ella la ficha usa la
  /// del Pokémon base.
  final String? spriteUrl;

  (int, String, String?, bool, bool, bool, String?) get _key =>
      (id, name, formName, isDefault, isMega, isBattleOnly, spriteUrl);

  @override
  bool operator ==(Object other) => other is PokemonForm && other._key == _key;

  @override
  int get hashCode => _key.hashCode;

  @override
  String toString() => 'PokemonForm($name)';
}

/// Cadena de evolución como lista de especies; cada una dice de cuál
/// evoluciona, así se recorren las ramas sin anidar (Eevee tiene ocho).
class EvolutionChain {
  const EvolutionChain({required this.id, required this.species});

  final int id;

  /// En el orden de PokeAPI: la raíz (o el bebé) primero.
  final List<EvolutionSpecies> species;

  /// La especie de la que parte la cadena.
  EvolutionSpecies get root =>
      species.firstWhere((s) => s.evolvesFromSpeciesId == null);

  /// Especies que evolucionan directamente de [speciesId]. Más de una es una
  /// rama.
  List<EvolutionSpecies> evolutionsOf(int speciesId) => [
    for (final s in species)
      if (s.evolvesFromSpeciesId == speciesId) s,
  ];

  /// `true` si la especie no evoluciona ni viene de otra (Tauros).
  bool get isSingleStage => species.length <= 1;

  @override
  String toString() => 'EvolutionChain($id, ${species.length} especies)';
}

class EvolutionSpecies {
  const EvolutionSpecies({
    required this.speciesId,
    required this.name,
    this.evolvesFromSpeciesId,
    this.conditions = const [],
  });

  /// Igual al número de Pokédex; el Pokémon por defecto de la especie suele
  /// tener este mismo id.
  final int speciesId;
  final String name;

  /// Nulo en la raíz.
  final int? evolvesFromSpeciesId;

  /// Formas de llegar a esta especie desde la anterior; vacía en la raíz.
  final List<EvolutionCondition> conditions;

  @override
  String toString() => 'EvolutionSpecies($name)';
}

/// Qué hace falta para evolucionar. Solo vienen los campos que aplican.
class EvolutionCondition {
  const EvolutionCondition({
    required this.trigger,
    this.minLevel,
    this.item,
    this.heldItem,
    this.knownMove,
    this.knownMoveType,
    this.location,
    this.minHappiness,
    this.minAffection,
    this.minBeauty,
    this.timeOfDay,
    this.genderId,
    this.needsOverworldRain = false,
    this.turnUpsideDown = false,
    this.relativePhysicalStats,
  });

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

  /// `day` o `night`; nulo si no importa la hora.
  final String? timeOfDay;

  /// 1 = hembra, 2 = macho.
  final int? genderId;
  final bool needsOverworldRain;
  final bool turnUpsideDown;

  /// Tyrogue: 1 ataque > defensa, -1 ataque < defensa, 0 iguales.
  final int? relativePhysicalStats;

  @override
  String toString() => 'EvolutionCondition($trigger)';
}
