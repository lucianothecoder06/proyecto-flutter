import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/pokemon/data/local/pokemon_dao.dart';
import '../../features/pokemon/data/local/tables.dart';

part 'app_database.g.dart';

/// Base de datos SQLite de la app (D6). Es la única fuente que lee la UI.
@DriftDatabase(
  tables: [
    PokemonEntries,
    TypeEntries,
    PokemonTypeEntries,
    FavoriteEntries,
    SyncMetadataEntries,
  ],
  daos: [PokemonDao],
)
class AppDatabase extends _$AppDatabase {
  /// Sin argumentos abre el archivo `pokedex` del dispositivo; las pruebas
  /// pasan una base en memoria.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'pokedex'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // SQLite trae las claves foráneas apagadas; sin esto, borrar un Pokémon
    // no borraría en cascada sus tipos ni su favorito.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
