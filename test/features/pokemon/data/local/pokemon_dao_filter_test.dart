import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/local/pokemon_dao.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';

// Tipos de PokeAPI usados en las pruebas.
const normal = 1, flying = 3, poison = 4, fire = 10, water = 11, grass = 12;
const electric = 13;

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.batch((b) {
      b.insertAll(db.typeEntries, [
        for (final (id, name) in [
          (normal, 'normal'),
          (flying, 'flying'),
          (poison, 'poison'),
          (fire, 'fire'),
          (water, 'water'),
          (grass, 'grass'),
          (electric, 'electric'),
        ])
          TypeEntriesCompanion.insert(id: Value(id), name: name),
      ]);
    });
  });

  tearDown(() => db.close());

  Future<void> insert(
    int id,
    String name, {
    required int dex,
    int generation = 1,
    int? bst,
    List<int> types = const [normal],
  }) {
    return db.batch((b) {
      b.insert(
        db.pokemonEntries,
        PokemonEntriesCompanion.insert(
          id: Value(id),
          name: name,
          dexNumber: dex,
          generationId: generation,
          baseStatTotal: Value(bst),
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

  /// Un catálogo pequeño con variantes, generaciones y totales nulos.
  Future<void> seed() async {
    await insert(1, 'bulbasaur', dex: 1, bst: 318, types: [grass, poison]);
    await insert(4, 'charmander', dex: 4, bst: 309, types: [fire]);
    await insert(6, 'charizard', dex: 6, bst: 534, types: [fire, flying]);
    await insert(25, 'pikachu', dex: 25, bst: 320, types: [electric]);
    await insert(122, 'mr-mime', dex: 122, types: [normal]);
    await insert(
      172,
      'pichu',
      dex: 172,
      generation: 2,
      bst: 205,
      types: [electric],
    );
    await insert(
      10094,
      'pikachu-original-cap',
      dex: 25,
      generation: 1,
      bst: 320,
      types: [electric],
    );
    await insert(
      10034,
      'charizard-mega-x',
      dex: 6,
      bst: 634,
      types: [fire, flying],
    );
  }

  Future<List<String>> names(CatalogQuery query) async {
    final entries = await db.pokemonDao.watchCatalogFiltered(query).first;
    return [for (final e in entries) e.pokemon.name];
  }

  group('sin filtros', () {
    test('equivale a watchCatalog: por número y luego por id', () async {
      await seed();

      final filtered = await names(CatalogQuery.initial);
      final plain = [
        for (final e in await db.pokemonDao.watchCatalog().first)
          e.pokemon.name,
      ];

      expect(filtered, plain);
      expect(filtered, [
        'bulbasaur',
        'charmander',
        'charizard',
        'charizard-mega-x',
        'pikachu',
        'pikachu-original-cap',
        'mr-mime',
        'pichu',
      ]);
    });

    test('devuelve los tipos de cada Pokémon por slot', () async {
      await seed();

      final entries = await db.pokemonDao
          .watchCatalogFiltered(CatalogQuery.initial)
          .first;

      expect(entries.first.types.map((t) => t.name), ['grass', 'poison']);
    });
  });

  group('búsqueda por nombre (RF-FIL-01)', () {
    test('encuentra por subcadena', () async {
      await seed();

      expect(await names(const CatalogQuery(searchText: 'chu')), [
        'pikachu',
        'pikachu-original-cap',
        'pichu',
      ]);
    });

    test('ignora mayúsculas y espacios alrededor', () async {
      await seed();

      expect(await names(const CatalogQuery(searchText: '  CHARI ')), [
        'charizard',
        'charizard-mega-x',
      ]);
    });

    test('un espacio busca el guion de PokeAPI', () async {
      await seed();

      expect(await names(const CatalogQuery(searchText: 'mr mime')), [
        'mr-mime',
      ]);
    });

    test('solo espacios cuenta como sin búsqueda', () async {
      await seed();

      expect(await names(const CatalogQuery(searchText: '   ')), hasLength(8));
    });

    test('% y _ son texto, no comodines', () async {
      await seed();
      await insert(9001, 'test_100%', dex: 9001);

      expect(await names(const CatalogQuery(searchText: '%')), ['test_100%']);
      expect(await names(const CatalogQuery(searchText: '_')), ['test_100%']);
      expect(await names(const CatalogQuery(searchText: 'test_1')), [
        'test_100%',
      ]);
      // Sin escapar, `t_st` encontraría `test_100%` con `_` como comodín.
      expect(await names(const CatalogQuery(searchText: 't_st')), isEmpty);
    });

    test('la barra invertida y las comillas también son texto', () async {
      await seed();
      await insert(9002, r"o'\a", dex: 9002);

      expect(await names(const CatalogQuery(searchText: r'\')), [r"o'\a"]);
      expect(await names(const CatalogQuery(searchText: "'")), [r"o'\a"]);
    });

    test('sin coincidencias da una lista vacía', () async {
      await seed();

      expect(await names(const CatalogQuery(searchText: 'zzz')), isEmpty);
    });

    test('searchPattern escapa y normaliza', () {
      expect(PokemonDao.searchPattern(''), isNull);
      expect(PokemonDao.searchPattern(' Mr  Mime '), '%mr-mime%');
      expect(PokemonDao.searchPattern(r'5%_\'), r'%5\%\_\\%');
    });
  });

  group('filtro por tipos', () {
    test('un tipo: los que lo tienen en cualquier slot', () async {
      await seed();

      expect(await names(const CatalogQuery(typeIds: {flying})), [
        'charizard',
        'charizard-mega-x',
      ]);
      expect(await names(const CatalogQuery(typeIds: {poison})), ['bulbasaur']);
    });

    test('dos tipos: solo los que tienen ambos', () async {
      await seed();

      expect(await names(const CatalogQuery(typeIds: {fire, flying})), [
        'charizard',
        'charizard-mega-x',
      ]);
      expect(await names(const CatalogQuery(typeIds: {fire, grass})), isEmpty);
    });

    test('tres tipos nunca coinciden', () async {
      await seed();

      expect(
        await names(const CatalogQuery(typeIds: {fire, flying, grass})),
        isEmpty,
      );
    });

    test('conserva también el tipo que no se eligió', () async {
      await seed();

      final entries = await db.pokemonDao
          .watchCatalogFiltered(const CatalogQuery(typeIds: {flying}))
          .first;

      expect(entries.first.types.map((t) => t.name), ['fire', 'flying']);
    });
  });

  group('filtro por generación', () {
    test('solo los de esa generación', () async {
      await seed();

      expect(await names(const CatalogQuery(generationId: 2)), ['pichu']);
      expect(await names(const CatalogQuery(generationId: 9)), isEmpty);
    });
  });

  group('combinaciones', () {
    test('búsqueda, tipo y generación se suman (AND)', () async {
      await seed();

      expect(
        await names(
          const CatalogQuery(
            searchText: 'chu',
            typeIds: {electric},
            generationId: 1,
          ),
        ),
        ['pikachu', 'pikachu-original-cap'],
      );
      expect(
        await names(const CatalogQuery(searchText: 'chari', typeIds: {water})),
        isEmpty,
      );
    });

    test('los filtros respetan el orden elegido', () async {
      await seed();

      expect(
        await names(
          const CatalogQuery(
            typeIds: {electric},
            sortField: CatalogSortField.name,
            sortDirection: SortDirection.descending,
          ),
        ),
        ['pikachu-original-cap', 'pikachu', 'pichu'],
      );
    });
  });

  group('orden (RF-FIL-03)', () {
    test(
      'por número descendente: la forma base antes que sus variantes',
      () async {
        await seed();

        expect(
          await names(
            const CatalogQuery(sortDirection: SortDirection.descending),
          ),
          [
            'pichu',
            'mr-mime',
            'pikachu',
            'pikachu-original-cap',
            'charizard',
            'charizard-mega-x',
            'charmander',
            'bulbasaur',
          ],
        );
      },
    );

    test('por nombre ascendente', () async {
      await seed();

      expect(
        await names(const CatalogQuery(sortField: CatalogSortField.name)),
        [
          'bulbasaur',
          'charizard',
          'charizard-mega-x',
          'charmander',
          'mr-mime',
          'pichu',
          'pikachu',
          'pikachu-original-cap',
        ],
      );
    });

    test(
      'por total base ascendente, empates por número y nulos al final',
      () async {
        await seed();

        expect(
          await names(
            const CatalogQuery(sortField: CatalogSortField.baseStatTotal),
          ),
          [
            'pichu', // 205
            'charmander', // 309
            'bulbasaur', // 318
            'pikachu', // 320, dex 25, id 25
            'pikachu-original-cap', // 320, dex 25, id 10094
            'charizard', // 534
            'charizard-mega-x', // 634
            'mr-mime', // null
          ],
        );
      },
    );

    test('por total base descendente, los nulos siguen al final', () async {
      await seed();

      expect(
        await names(
          const CatalogQuery(
            sortField: CatalogSortField.baseStatTotal,
            sortDirection: SortDirection.descending,
          ),
        ),
        [
          'charizard-mega-x',
          'charizard',
          'pikachu',
          'pikachu-original-cap',
          'bulbasaur',
          'charmander',
          'pichu',
          'mr-mime',
        ],
      );
    });
  });

  test('vuelve a emitir cuando la base cambia', () async {
    await seed();
    final stream = db.pokemonDao.watchCatalogFiltered(
      const CatalogQuery(typeIds: {water}),
    );

    final emissions = expectLater(
      stream.map((e) => [for (final x in e) x.pokemon.name]),
      emitsInOrder([
        isEmpty,
        ['squirtle'],
      ]),
    );
    await pumpEventQueue();
    await insert(7, 'squirtle', dex: 7, types: [water]);

    await emissions;
  });

  group('plan de consulta (RNF-REN-02)', () {
    Future<String> plan(CatalogQuery query) async {
      final statement = db.pokemonDao.filteredStatementForTesting(query);
      final ctx = statement.constructQuery();
      final rows = await db
          .customSelect(
            'EXPLAIN QUERY PLAN ${ctx.sql}',
            variables: [for (final v in ctx.boundVariables) Variable(v)],
          )
          .get();
      return rows.map((r) => r.read<String>('detail')).join('\n');
    }

    test('filtrar por generación usa idx_pokemon_generation_id', () async {
      await seed();

      expect(
        await plan(const CatalogQuery(generationId: 1)),
        contains('idx_pokemon_generation_id'),
      );
    });

    test('filtrar por tipo usa idx_pokemon_type_type_id', () async {
      await seed();

      expect(
        await plan(const CatalogQuery(typeIds: {fire, flying})),
        contains('idx_pokemon_type_type_id'),
      );
    });
  });
}
