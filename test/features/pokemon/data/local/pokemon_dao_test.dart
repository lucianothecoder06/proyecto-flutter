import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> insertPokemon(int id, String name, int dex, List<int> types) {
    return db.batch((b) {
      b.insert(
        db.pokemonEntries,
        PokemonEntriesCompanion.insert(
          id: Value(id),
          name: name,
          dexNumber: dex,
          generationId: 1,
        ),
      );
      for (var i = 0; i < types.length; i++) {
        b.insert(
          db.pokemonTypeEntries,
          PokemonTypeEntriesCompanion.insert(
            pokemonId: id,
            typeId: types[i],
            slot: i + 1,
          ),
        );
      }
    });
  }

  test('crea las cinco tablas y los cuatro índices de RNF-REN-02', () async {
    final rows = await db
        .customSelect(
          "SELECT type, name FROM sqlite_master WHERE name NOT LIKE 'sqlite_%'",
        )
        .get();
    final names = rows.map((r) => r.read<String>('name')).toSet();

    expect(
      names,
      containsAll([
        'pokemon',
        'type',
        'pokemon_type',
        'favorite',
        'sync_metadata',
        'idx_pokemon_name',
        'idx_pokemon_generation_id',
        'idx_pokemon_dex_number',
        'idx_pokemon_type_type_id',
      ]),
    );
  });

  test(
    'watchCatalog agrupa los tipos por Pokémon y ordena por número',
    () async {
      await db.batch((b) {
        b.insertAll(db.typeEntries, [
          TypeEntriesCompanion.insert(id: const Value(4), name: 'poison'),
          TypeEntriesCompanion.insert(id: const Value(10), name: 'fire'),
          TypeEntriesCompanion.insert(id: const Value(12), name: 'grass'),
        ]);
      });
      await insertPokemon(4, 'charmander', 4, [10]);
      await insertPokemon(1, 'bulbasaur', 1, [12, 4]);

      final catalog = await db.pokemonDao.watchCatalog().first;

      expect(catalog.map((e) => e.pokemon.name), ['bulbasaur', 'charmander']);
      expect(catalog.first.types.map((t) => t.name), ['grass', 'poison']);
      expect(catalog.last.types.map((t) => t.name), ['fire']);
    },
  );

  test('watchCatalog vuelve a emitir cuando se insertan Pokémon', () async {
    final emissions = db.pokemonDao.watchCatalog().map((c) => c.length);
    final expectation = expectLater(emissions, emitsInOrder([0, 1]));

    // Esperar a la primera emisión (lista vacía) antes de escribir.
    await db.pokemonDao.watchCatalog().first;
    await insertPokemon(25, 'pikachu', 25, []);

    await expectation;
  });
}
