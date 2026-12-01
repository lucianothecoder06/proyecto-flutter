import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/pokemon/data/local/detail_tables.dart';
import '../../features/pokemon/data/local/pokemon_dao.dart';
import '../../features/pokemon/data/local/pokemon_detail_dao.dart';
import '../../features/pokemon/data/local/tables.dart';
import '../../features/pokemon/data/local/trivia_dao.dart';
import '../../features/pokemon/data/local/trivia_tables.dart';
import 'app_database.steps.dart';

part 'app_database.g.dart';

/// Base de datos SQLite de la app (D6). Es la única fuente que lee la UI.
@DriftDatabase(
  tables: [
    PokemonEntries,
    TypeEntries,
    PokemonTypeEntries,
    FavoriteEntries,
    SyncMetadataEntries,
    // v2: detalle (RF-DET).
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
    // v3: trivia (RF-TRV).
    TriviaResultEntries,
    TriviaAnswerEntries,
    AchievementEntries,
  ],
  daos: [PokemonDao, PokemonDetailDao, TriviaDao],
)
class AppDatabase extends _$AppDatabase {
  /// Sin argumentos abre el archivo `pokedex` del dispositivo; las pruebas
  /// pasan una base en memoria.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'pokedex'));

  @override
  int get schemaVersion => 6;

  /// Migraciones por pasos (PS-10). Cada versión del esquema está guardada en
  /// `drift_schemas/` y `app_database.steps.dart` se genera desde ahí con
  /// `dart run drift_dev make-migrations`. Cada paso usa el esquema de *su*
  /// versión ([Schema2]…), no el actual: así un paso viejo sigue funcionando
  /// aunque más adelante cambien las tablas.
  ///
  /// Para añadir una versión: cambiar las tablas, subir [schemaVersion],
  /// ejecutar `make-migrations` y escribir aquí el paso `fromNToN+1`.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      // v1 → v2: detalle del Pokémon (RF-DET) y total base (RF-FIL-03).
      // Solo añade columnas opcionales y tablas nuevas, así que el catálogo y
      // los favoritos guardados no se tocan.
      from1To2: (m, schema) async {
        for (final column in [
          schema.pokemon.baseStatTotal,
          schema.pokemon.height,
          schema.pokemon.weight,
          schema.pokemon.shinyArtworkUrl,
          schema.pokemon.shinySpriteUrl,
          schema.pokemon.detailFetchedAt,
        ]) {
          await m.addColumn(schema.pokemon, column);
        }
        for (final table in [
          schema.stat,
          schema.pokemonStat,
          schema.ability,
          schema.pokemonAbility,
          schema.move,
          schema.versionGroup,
          schema.moveLearnMethod,
          schema.pokemonMove,
          schema.pokemonSpecies,
          schema.evolution,
          schema.eggGroup,
          schema.speciesEggGroup,
          schema.pokemonForm,
        ]) {
          await m.createTable(table);
        }
        for (final index in [
          schema.idxPokemonBaseStatTotal,
          schema.idxPokemonAbilityAbilityId,
          schema.idxPokemonMoveMoveId,
          schema.idxPokemonSpeciesEvolutionChainId,
          schema.idxEvolutionSpeciesId,
          schema.idxPokemonFormPokemonId,
        ]) {
          await m.createIndex(index);
        }
      },
      // v2 → v3: trivia (RF-TRV). Solo son tablas nuevas; el catálogo, el
      // detalle y los favoritos no se tocan.
      from2To3: (m, schema) async {
        await m.createTable(schema.triviaResult);
        await m.createTable(schema.triviaAnswer);
        await m.createTable(schema.achievement);
        await m.createIndex(schema.idxTriviaAnswerResultId);
      },
      // v3 → v4: imagen propia de cada forma (RF-DET-08). Columna opcional:
      // las formas guardadas antes quedan sin imagen hasta la siguiente
      // descarga de la ficha, y la UI usa la del Pokémon base.
      from3To4: (m, schema) async {
        await m.addColumn(schema.pokemonForm, schema.pokemonForm.spriteUrl);
      },
      // v4 → v5: huella del catálogo (OF-19). Columna opcional: las filas de
      // antes quedan sin huella y la primera revisión la calcula sin marcarlas
      // como alteradas.
      from4To5: (m, schema) async {
        await m.addColumn(schema.pokemon, schema.pokemon.sha1);
      },
      // v5 → v6: datos de batalla de cada movimiento (tipo, poder, precisión,
      // PP, clase, nombre en español y descripción). Columnas opcionales; y
      // como las fichas guardadas no los traen, se marcan para volver a
      // descargarse al abrirlas. El catálogo y los favoritos no se tocan.
      from5To6: (m, schema) async {
        for (final column in [
          schema.move.power,
          schema.move.accuracy,
          schema.move.pp,
          schema.move.priority,
          schema.move.typeId,
          schema.move.damageClass,
          schema.move.spanishName,
          schema.move.flavorTextEs,
          schema.move.flavorTextEn,
        ]) {
          await m.addColumn(schema.move, column);
        }
        await m.database.customStatement(
          'UPDATE pokemon SET detail_fetched_at = NULL',
        );
      },
    ),
    // SQLite trae las claves foráneas apagadas; sin esto, borrar un Pokémon
    // no borraría en cascada sus tipos ni su favorito. Va después de migrar
    // para que un paso que reconstruya tablas no choque con ellas.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
