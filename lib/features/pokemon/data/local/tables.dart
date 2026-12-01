import 'package:drift/drift.dart';

// Tablas de la base local (PS-01 · D6). La UI solo lee de aquí; la red
// únicamente escribe en estas tablas a través de la sincronización.
//
// Las clases de datos llevan el sufijo `Row` para no chocar con las entidades
// del dominio (`Pokemon`, `PokemonType`) ni con `Type` de dart:core.

/// Un Pokémon del catálogo. `id` es el de PokeAPI, así el upsert por id
/// (RNF-RES-04) no crea duplicados al sincronizar varias veces.
///
/// Índices de RNF-REN-02: búsqueda por nombre, filtro por generación y orden
/// por número de Pokédex; y desde el esquema v2, orden por total base
/// (RF-FIL-03).
///
/// Las columnas añadidas en v2 son todas opcionales: las filas que ya había
/// en v1 siguen siendo válidas y el detalle las rellena al abrirse (RF-DET).
@DataClassName('PokemonRow')
@TableIndex(name: 'idx_pokemon_name', columns: {#name})
@TableIndex(name: 'idx_pokemon_generation_id', columns: {#generationId})
@TableIndex(name: 'idx_pokemon_dex_number', columns: {#dexNumber})
@TableIndex(name: 'idx_pokemon_base_stat_total', columns: {#baseStatTotal})
class PokemonEntries extends Table {
  @override
  String get tableName => 'pokemon';

  IntColumn get id => integer()();
  TextColumn get name => text()();

  /// Número de la Pokédex nacional (`pokemon_species_id` en PokeAPI). Las
  /// formas alternativas comparten número con su especie.
  IntColumn get dexNumber => integer()();
  IntColumn get generationId => integer()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(true))();

  /// Pueden faltar en algunas formas (PS-08); la UI usa una silueta.
  TextColumn get artworkUrl => text().nullable()();
  TextColumn get spriteUrl => text().nullable()();

  /// Suma de las seis estadísticas base (v2). La rellena la sincronización
  /// del catálogo con el agregado de PokeAPI; nula en filas guardadas por la
  /// v1 hasta la siguiente sincronización.
  IntColumn get baseStatTotal => integer().nullable()();

  /// Altura en decímetros y peso en hectogramos, como los da PokeAPI (v2).
  IntColumn get height => integer().nullable()();
  IntColumn get weight => integer().nullable()();
  TextColumn get shinyArtworkUrl => text().nullable()();
  TextColumn get shinySpriteUrl => text().nullable()();

  /// Cuándo se guardó el detalle por última vez (v2). Nulo si nunca se abrió
  /// la ficha: entonces solo están los campos del catálogo.
  DateTimeColumn get detailFetchedAt => dateTime().nullable()();

  /// Huella sha1 de los datos del catálogo tal como los escribió la app (v5,
  /// OF-19). Nula en filas guardadas antes; la primera revisión la calcula.
  TextColumn get sha1 => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Catálogo de tipos (fuego, agua…). Se guarda aparte para no repetir el
/// nombre en cada Pokémon y para poder filtrar por tipo.
@DataClassName('TypeRow')
class TypeEntries extends Table {
  @override
  String get tableName => 'type';

  IntColumn get id => integer()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Relación muchos a muchos: un Pokémon tiene uno o dos tipos y `slot` dice
/// cuál es el primario (1) y cuál el secundario (2).
@DataClassName('PokemonTypeRow')
@TableIndex(name: 'idx_pokemon_type_type_id', columns: {#typeId})
class PokemonTypeEntries extends Table {
  @override
  String get tableName => 'pokemon_type';

  IntColumn get pokemonId =>
      integer().references(PokemonEntries, #id, onDelete: KeyAction.cascade)();
  IntColumn get typeId => integer().references(TypeEntries, #id)();
  IntColumn get slot => integer()();

  @override
  Set<Column<Object>> get primaryKey => {pokemonId, slot};
}

/// Favoritos del usuario. Solo existen en local: la sincronización nunca
/// toca esta tabla.
@DataClassName('FavoriteRow')
class FavoriteEntries extends Table {
  @override
  String get tableName => 'favorite';

  IntColumn get pokemonId =>
      integer().references(PokemonEntries, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {pokemonId};
}

/// Estado de cada sincronización, una fila por recurso (por ahora solo
/// `catalog`). `cursorOffset` es el siguiente offset a pedir, para reanudar
/// tras un corte (PS-07); `completedAt` es cuándo terminó la última pasada
/// completa (nulo si nunca terminó), y si `startedAt` es posterior la pasada
/// actual quedó a medias.
@DataClassName('SyncMetadataRow')
class SyncMetadataEntries extends Table {
  @override
  String get tableName => 'sync_metadata';

  TextColumn get resource => text()();
  IntColumn get cursorOffset => integer().withDefault(const Constant(0))();
  IntColumn get totalCount => integer().nullable()();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {resource};
}
