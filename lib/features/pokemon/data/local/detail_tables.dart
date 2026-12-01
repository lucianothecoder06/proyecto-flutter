import 'package:drift/drift.dart';

import 'tables.dart';

// Tablas del detalle de un Pokémon (RF-DET · esquema v2).
//
// Criterio de normalización: lo que se repite entre muchos Pokémon y tiene id
// propio en PokeAPI (estadísticas, habilidades, movimientos, versiones,
// métodos de aprendizaje, grupos huevo, especies) va en su tabla y se enlaza
// por id; los datos sueltos de una evolución (objeto, lugar, movimiento
// requerido) se guardan como texto en la propia fila, porque solo se
// muestran ahí. Todo lo que cuelga de un Pokémon se borra en cascada con él.

/// Las seis estadísticas (`hp`, `attack`…).
@DataClassName('StatRow')
class StatEntries extends Table {
  @override
  String get tableName => 'stat';

  IntColumn get id => integer()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Valor base de cada estadística de un Pokémon.
@DataClassName('PokemonStatRow')
class PokemonStatEntries extends Table {
  @override
  String get tableName => 'pokemon_stat';

  IntColumn get pokemonId =>
      integer().references(PokemonEntries, #id, onDelete: KeyAction.cascade)();
  IntColumn get statId => integer().references(StatEntries, #id)();
  IntColumn get baseStat => integer()();

  /// Puntos de esfuerzo (EV) que da al ser derrotado.
  IntColumn get effort => integer()();

  @override
  Set<Column<Object>> get primaryKey => {pokemonId, statId};
}

/// Una habilidad. El efecto corto se guarda ya elegido: en español si
/// PokeAPI lo tiene, si no en inglés; `shortEffectLanguage` dice cuál.
@DataClassName('AbilityRow')
class AbilityEntries extends Table {
  @override
  String get tableName => 'ability';

  IntColumn get id => integer()();

  /// Nombre interno de PokeAPI (`run-away`).
  TextColumn get name => text()();
  TextColumn get spanishName => text().nullable()();
  TextColumn get shortEffect => text().nullable()();
  TextColumn get shortEffectLanguage => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Habilidades de un Pokémon; la oculta suele ir en el `slot` 3.
@DataClassName('PokemonAbilityRow')
@TableIndex(name: 'idx_pokemon_ability_ability_id', columns: {#abilityId})
class PokemonAbilityEntries extends Table {
  @override
  String get tableName => 'pokemon_ability';

  IntColumn get pokemonId =>
      integer().references(PokemonEntries, #id, onDelete: KeyAction.cascade)();
  IntColumn get slot => integer()();
  IntColumn get abilityId => integer().references(AbilityEntries, #id)();
  BoolColumn get isHidden => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {pokemonId, slot};
}

/// Un movimiento con sus datos de batalla (v6). Todo lo que no es `id` ni
/// `name` es opcional: llega en una consulta aparte (`MoveDetails`) y, si
/// esa falla, la ficha se guarda igual sin ellos.
@DataClassName('MoveRow')
class MoveEntries extends Table {
  @override
  String get tableName => 'move';

  IntColumn get id => integer()();
  TextColumn get name => text()();

  /// Nulo en los movimientos de estado (Gruñido) o de poder variable.
  IntColumn get power => integer().nullable()();

  /// Nulo si nunca falla (Golpe aéreo).
  IntColumn get accuracy => integer().nullable()();
  IntColumn get pp => integer().nullable()();
  IntColumn get priority => integer().nullable()();

  /// Id de tipo de PokeAPI (1 = normal … 18 = hada).
  IntColumn get typeId => integer().nullable()();

  /// `physical`, `special` o `status`.
  TextColumn get damageClass => text().nullable()();
  TextColumn get spanishName => text().nullable()();

  /// Descripción del juego más reciente que la tenga, en cada idioma.
  TextColumn get flavorTextEs => text().nullable()();
  TextColumn get flavorTextEn => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Grupo de versiones de los juegos (`red-blue`, `scarlet-violet`…).
@DataClassName('VersionGroupRow')
class VersionGroupEntries extends Table {
  @override
  String get tableName => 'version_group';

  IntColumn get id => integer()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Cómo se aprende un movimiento (`level-up`, `egg`, `machine`…).
@DataClassName('MoveLearnMethodRow')
class MoveLearnMethodEntries extends Table {
  @override
  String get tableName => 'move_learn_method';

  IntColumn get id => integer()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Movimientos que aprende un Pokémon, por versión y método. La clave
/// primaria empieza por `pokemonId` y `versionGroupId`, que es como se
/// consulta la pestaña de movimientos (un Pokémon, una versión), así que no
/// hace falta otro índice para eso.
@DataClassName('PokemonMoveRow')
@TableIndex(name: 'idx_pokemon_move_move_id', columns: {#moveId})
class PokemonMoveEntries extends Table {
  @override
  String get tableName => 'pokemon_move';

  IntColumn get pokemonId =>
      integer().references(PokemonEntries, #id, onDelete: KeyAction.cascade)();
  IntColumn get versionGroupId =>
      integer().references(VersionGroupEntries, #id)();
  IntColumn get learnMethodId =>
      integer().references(MoveLearnMethodEntries, #id)();
  IntColumn get moveId => integer().references(MoveEntries, #id)();

  /// Nivel al que lo aprende; 0 si el método no es por nivel.
  IntColumn get level => integer()();

  @override
  Set<Column<Object>> get primaryKey => {
    pokemonId,
    versionGroupId,
    learnMethodId,
    moveId,
    level,
  };
}

/// Una especie. Su `id` es el número de Pokédex, el mismo que
/// `pokemon.dex_number`. Se guardan todas las de la cadena de evolución
/// aunque no se haya abierto su ficha.
@DataClassName('SpeciesRow')
@TableIndex(
  name: 'idx_pokemon_species_evolution_chain_id',
  columns: {#evolutionChainId},
)
class SpeciesEntries extends Table {
  @override
  String get tableName => 'pokemon_species';

  IntColumn get id => integer()();
  TextColumn get name => text()();

  /// Las especies de una misma cadena comparten este id.
  IntColumn get evolutionChainId => integer().nullable()();

  /// De qué especie evoluciona; nulo en la raíz de la cadena. Varias
  /// especies con el mismo valor son ramas (Eevee).
  IntColumn get evolvesFromSpeciesId => integer().nullable()();

  /// Orden de PokeAPI dentro de la cadena (los bebés van primero).
  IntColumn get sortOrder => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Una forma de llegar a [speciesId] desde la especie anterior. Puede haber
/// varias por especie (Leafeon: piedra hoja o subir de nivel en un lugar).
@DataClassName('EvolutionRow')
@TableIndex(name: 'idx_evolution_species_id', columns: {#speciesId})
class EvolutionEntries extends Table {
  @override
  String get tableName => 'evolution';

  /// Id de `pokemonevolution` en PokeAPI.
  IntColumn get id => integer()();
  IntColumn get speciesId =>
      integer().references(SpeciesEntries, #id, onDelete: KeyAction.cascade)();

  /// `level-up`, `use-item`, `trade`…
  TextColumn get trigger => text()();
  IntColumn get minLevel => integer().nullable()();
  TextColumn get item => text().nullable()();
  TextColumn get heldItem => text().nullable()();
  TextColumn get knownMove => text().nullable()();
  TextColumn get knownMoveType => text().nullable()();
  TextColumn get location => text().nullable()();
  IntColumn get minHappiness => integer().nullable()();
  IntColumn get minAffection => integer().nullable()();
  IntColumn get minBeauty => integer().nullable()();

  /// `day` o `night`; nulo si no importa la hora.
  TextColumn get timeOfDay => text().nullable()();

  /// 1 = hembra, 2 = macho.
  IntColumn get genderId => integer().nullable()();
  BoolColumn get needsOverworldRain =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get turnUpsideDown =>
      boolean().withDefault(const Constant(false))();

  /// Tyrogue: 1 ataque > defensa, -1 ataque < defensa, 0 iguales.
  IntColumn get relativePhysicalStats => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('EggGroupRow')
class EggGroupEntries extends Table {
  @override
  String get tableName => 'egg_group';

  IntColumn get id => integer()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Grupos huevo de una especie (uno o dos).
@DataClassName('SpeciesEggGroupRow')
class SpeciesEggGroupEntries extends Table {
  @override
  String get tableName => 'species_egg_group';

  IntColumn get speciesId =>
      integer().references(SpeciesEntries, #id, onDelete: KeyAction.cascade)();
  IntColumn get eggGroupId => integer().references(EggGroupEntries, #id)();

  @override
  Set<Column<Object>> get primaryKey => {speciesId, eggGroupId};
}

/// Formas de un Pokémon (Unown A, Pikachu con gorra…). Las variantes con
/// estadísticas propias (megas, regionales) no van aquí: son otros Pokémon
/// de la tabla `pokemon` con el mismo `dex_number`.
@DataClassName('PokemonFormRow')
@TableIndex(name: 'idx_pokemon_form_pokemon_id', columns: {#pokemonId})
class PokemonFormEntries extends Table {
  @override
  String get tableName => 'pokemon_form';

  IntColumn get id => integer()();
  IntColumn get pokemonId =>
      integer().references(PokemonEntries, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();

  /// Nulo en la forma por defecto.
  TextColumn get formName => text().nullable()();
  BoolColumn get isDefault => boolean()();
  BoolColumn get isMega => boolean()();
  BoolColumn get isBattleOnly => boolean()();

  /// Imagen de la forma (v4). Nula si PokeAPI no la tiene.
  TextColumn get spriteUrl => text().nullable()();

  /// Posición en la lista de formas, tal como llega de PokeAPI.
  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
