import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/local/pokemon_fingerprints.dart';
import 'package:pokedex/features/pokemon/data/remote/dtos/catalog_page_dto.dart';
import 'package:pokedex/features/pokemon/data/sync/catalog_integrity.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';

/// Lo que PokeAPI devuelve hoy para el Pokémon 1.
PokemonDto _remote() => PokemonDto.fromJson({
  'id': 1,
  'name': 'bulbasaur',
  'pokemon_species_id': 1,
  'is_default': true,
  'pokemonspecy': {'generation_id': 1},
  'pokemontypes': [
    {
      'slot': 1,
      'type': {'id': 12, 'name': 'grass'},
    },
    {
      'slot': 2,
      'type': {'id': 4, 'name': 'poison'},
    },
  ],
  'pokemonsprites': [
    {'artwork': 'https://a/1.png', 'sprite': 'https://a/s1.png'},
  ],
  'pokemonstats_aggregate': {
    'aggregate': {
      'sum': {'base_stat': 318},
    },
  },
});

void main() {
  late AppDatabase db;
  late List<int> fetched;
  late Object? apiError;
  late CatalogIntegrity integrity;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    fetched = [];
    apiError = null;
    integrity = CatalogIntegrity(
      database: db,
      fetchById: (id) async {
        fetched.add(id);
        if (apiError != null) throw apiError!;
        return _remote();
      },
    );

    // Un Pokémon guardado como lo deja la sincronización: con huella.
    for (final (id, name) in [(4, 'poison'), (12, 'grass')]) {
      await db
          .into(db.typeEntries)
          .insert(TypeEntriesCompanion.insert(id: Value(id), name: name));
    }
    await db
        .into(db.pokemonEntries)
        .insert(
          PokemonEntriesCompanion.insert(
            id: const Value(1),
            name: 'bulbasaur',
            dexNumber: 1,
            generationId: 1,
            artworkUrl: const Value('https://a/1.png'),
            spriteUrl: const Value('https://a/s1.png'),
          ),
        );
    await db
        .into(db.pokemonTypeEntries)
        .insert(
          PokemonTypeEntriesCompanion.insert(pokemonId: 1, typeId: 12, slot: 1),
        );
    await db
        .into(db.pokemonTypeEntries)
        .insert(
          PokemonTypeEntriesCompanion.insert(pokemonId: 1, typeId: 4, slot: 2),
        );
    await db.pokemonDao.stampFingerprints([1]);
  });

  tearDown(() => db.close());

  Future<String?> nameOf1() async => (await (db.select(
    db.pokemonEntries,
  )..where((p) => p.id.equals(1))).getSingle()).name;

  Future<void> alterName(String name) =>
      (db.update(db.pokemonEntries)..where((p) => p.id.equals(1))).write(
        PokemonEntriesCompanion(name: Value(name)),
      );

  test('sin alteraciones no pide nada a PokeAPI', () async {
    expect(await integrity.check(), 0);
    expect(fetched, isEmpty);
  });

  test('un nombre cambiado en la base vuelve al de PokeAPI (OF-19)', () async {
    await alterName('hackeado');

    expect(await integrity.check(), 1);
    expect(fetched, [1]);
    expect(await nameOf1(), 'bulbasaur');
  });

  test('tras restaurar, una nueva revisión no vuelve a pedirlo', () async {
    await alterName('hackeado');
    await integrity.check();

    expect(await integrity.check(), 0);
    expect(fetched, [1]);
  });

  test('un tipo cambiado en la base también se restaura', () async {
    await (db.update(db.pokemonTypeEntries)
          ..where((t) => t.pokemonId.equals(1) & t.slot.equals(1)))
        .write(const PokemonTypeEntriesCompanion(typeId: Value(4)));

    expect(await integrity.check(), 1);
    final types = await (db.select(
      db.pokemonTypeEntries,
    )..where((t) => t.pokemonId.equals(1))).get();
    expect(types.map((t) => (t.slot, t.typeId)).toList(), [(1, 12), (2, 4)]);
  });

  test('restaurar no toca los favoritos (OF-21)', () async {
    await db
        .into(db.favoriteEntries)
        .insert(FavoriteEntriesCompanion.insert(pokemonId: const Value(1)));
    await alterName('hackeado');

    await integrity.check();

    final favorites = await db.select(db.favoriteEntries).get();
    expect(favorites.map((f) => f.pokemonId), [1]);
  });

  test('sin red lanza el fallo y el dato local se queda como está', () async {
    await alterName('hackeado');
    apiError = const NetworkFailure('sin conexión');

    await expectLater(integrity.check(), throwsA(isA<NetworkFailure>()));
    expect(await nameOf1(), 'hackeado');
  });

  test('cambiar datos de la ficha no cuenta como alteración', () async {
    await (db.update(db.pokemonEntries)..where((p) => p.id.equals(1))).write(
      const PokemonEntriesCompanion(baseStatTotal: Value(318)),
    );

    expect(await db.pokemonDao.findAlteredIds(), isEmpty);
  });

  test('una fila sin huella recibe la actual y no se restaura', () async {
    await (db.update(db.pokemonEntries)..where((p) => p.id.equals(1))).write(
      const PokemonEntriesCompanion(sha1: Value(null)),
    );

    expect(await integrity.check(), 0);
    expect(fetched, isEmpty);
    final row = await (db.select(
      db.pokemonEntries,
    )..where((p) => p.id.equals(1))).getSingle();
    expect(row.sha1, isNotNull);
  });

  test('dos revisiones a la vez comparten la misma ejecución', () async {
    await alterName('hackeado');

    final first = integrity.check();
    final second = integrity.check();

    expect(identical(first, second), isTrue);
    expect(await first, 1);
    expect(fetched, [1]);
  });
}
