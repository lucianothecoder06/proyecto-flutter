import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/mappers/pokemon_detail_mapper.dart';
import 'package:pokedex/features/pokemon/data/mappers/pokemon_mapper.dart';
import 'package:pokedex/features/pokemon/data/remote/dtos/pokemon_detail_dto.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';

import '../remote/pokemon_detail_dto_test.dart'
    show loadDetailFixture, loadMoveDetailsFixture;

/// Guardado y lectura de la ficha (RF-DET) con base en memoria y las
/// respuestas reales de PokeAPI.
void main() {
  late AppDatabase db;
  final fetchedAt = DateTime(2026, 11, 8, 12);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> save(PokemonDetailDto dto) => db.pokemonDetailDao.saveDetail(
    PokemonDetailMapper.toRows(dto, fetchedAt: fetchedAt),
  );

  Future<int> count(TableInfo<Table, Object?> table) async {
    final c = countAll();
    final row = await (db.selectOnly(table)..addColumns([c])).getSingle();
    return row.read(c)!;
  }

  test('sin el Pokémon en la base, la ficha es null', () async {
    expect(await db.pokemonDetailDao.getDetail(133), isNull);
    expect(await db.pokemonDetailDao.detailFetchedAt(133), isNull);
  });

  test('guarda la ficha de Eevee y la lee completa', () async {
    final dto = loadDetailFixture('pokemon_detail_eevee');
    await save(dto);

    final detail = PokemonDetailMapper.toEntity(
      (await db.pokemonDetailDao.getDetail(133))!,
    );

    expect(detail.pokemon.name, 'eevee');
    expect(detail.pokemon.baseStatTotal, 325);
    expect(detail.fetchedAt, fetchedAt);
    expect(detail.isDownloaded, isTrue);
    expect(detail.heightMeters, closeTo(0.3, 1e-9));
    expect(detail.weightKilograms, closeTo(6.5, 1e-9));
    expect(detail.shinyArtworkUrl, endsWith('/shiny/133.png'));

    expect(detail.stats.map((s) => s.name).first, 'hp');
    expect(detail.baseStatTotal, 325);
    expect(detail.abilities.map((a) => a.displayName), [
      'Fuga',
      'Adaptable',
      'Anticipación',
    ]);
    expect(detail.abilities.last.isHidden, isTrue);
    expect(detail.eggGroups.map((g) => g.name), ['ground']);
    expect(detail.forms.single.formName, isNull);
    // Eevee compañero (Let's Go) y Gigamax son variantes con id propio.
    expect(detail.varieties.map((v) => v.id), [133, 10159, 10205]);

    expect(detail.moves, hasLength(dto.moves.length));
    expect(detail.moves.first.versionGroup, 'red-blue');
    expect(detail.moves.first.learnMethod, 'level-up');
  });

  test('la cadena de Eevee conserva sus ocho ramas y condiciones', () async {
    await save(loadDetailFixture('pokemon_detail_eevee'));

    final chain = PokemonDetailMapper.toEntity(
      (await db.pokemonDetailDao.getDetail(133))!,
    ).evolutionChain!;

    expect(chain.root.name, 'eevee');
    expect(chain.root.conditions, isEmpty);
    expect(chain.evolutionsOf(133), hasLength(8));
    expect(chain.isSingleStage, isFalse);

    final espeon = chain.species.firstWhere((s) => s.name == 'espeon');
    expect(espeon.conditions.single.trigger, 'level-up');
    expect(espeon.conditions.single.minHappiness, 160);
    expect(espeon.conditions.single.timeOfDay, 'day');

    final vaporeon = chain.species.firstWhere((s) => s.name == 'vaporeon');
    expect(vaporeon.conditions.single.item, 'water-stone');
    // Cadena vacía de PokeAPI → sin hora.
    expect(vaporeon.conditions.single.timeOfDay, isNull);

    final leafeon = chain.species.firstWhere((s) => s.name == 'leafeon');
    expect(leafeon.conditions.length, greaterThan(1));
  });

  test('Tauros: cadena de una especie y variantes de Paldea', () async {
    await save(loadDetailFixture('pokemon_detail_tauros'));

    final detail = PokemonDetailMapper.toEntity(
      (await db.pokemonDetailDao.getDetail(128))!,
    );

    expect(detail.evolutionChain!.isSingleStage, isTrue);
    expect(detail.evolutionChain!.root.name, 'tauros');
    expect(detail.varieties.map((v) => v.id), [128, 10250, 10251, 10252]);
    final blaze = detail.varieties.firstWhere((v) => v.id == 10251);
    expect(blaze.types.map((t) => t.name), ['fighting', 'fire']);

    // Las variantes quedan en el catálogo, pero sin ficha descargada.
    expect(await db.pokemonDetailDao.detailFetchedAt(10251), isNull);
  });

  group('datos de batalla de los movimientos (v6)', () {
    Future<List<PokemonMove>> movesAfter(
      List<List<MoveDetailDto>> saves,
    ) async {
      final dto = loadDetailFixture('pokemon_detail_eevee');
      for (final details in saves) {
        await db.pokemonDetailDao.saveDetail(
          PokemonDetailMapper.toRows(
            dto,
            fetchedAt: fetchedAt,
            moveDetails: details,
          ),
        );
      }
      return PokemonDetailMapper.toEntity(
        (await db.pokemonDetailDao.getDetail(133))!,
      ).moves;
    }

    PokemonMove named(List<PokemonMove> moves, String name) =>
        moves.firstWhere((m) => m.name == name);

    test('los guarda y los lee con la ficha', () async {
      final moves = await movesAfter([
        loadMoveDetailsFixture('move_details_eevee'),
      ]);

      final tackle = named(moves, 'tackle');
      expect(tackle.hasBattleData, isTrue);
      expect(tackle.power, 40);
      expect(tackle.accuracy, 100);
      expect(tackle.pp, 35);
      expect(tackle.typeId, 1);
      expect(tackle.damageClass, 'physical');
      expect(tackle.spanishName, 'Placaje');
      expect(tackle.flavorText('es')!.language, 'es');
      expect(tackle.flavorText('en')!.language, 'en');
      // Sin saltos de línea del texto del juego.
      expect(tackle.flavorTextEs, isNot(contains('\n')));

      expect(named(moves, 'growl').damageClass, 'status');
      expect(named(moves, 'swift').damageClass, 'special');
      expect(named(moves, 'swift').accuracy, isNull);
    });

    test('sin datos de batalla, los movimientos quedan como antes', () async {
      final moves = await movesAfter([const []]);
      expect(moves, isNotEmpty);
      expect(moves.every((m) => !m.hasBattleData), isTrue);
    });

    test('volver a guardar sin datos no borra los que había', () async {
      final moves = await movesAfter([
        loadMoveDetailsFixture('move_details_eevee'),
        const [],
      ]);
      expect(named(moves, 'tackle').power, 40);
    });
  });

  test('guardar dos veces no duplica filas', () async {
    final dto = loadDetailFixture('pokemon_detail_eevee');
    await save(dto);
    await save(dto);

    expect(await count(db.pokemonStatEntries), 6);
    expect(await count(db.pokemonAbilityEntries), 3);
    expect(await count(db.pokemonMoveEntries), dto.moves.length);
    expect(await count(db.speciesEntries), 9);
  });

  test('la sincronización del catálogo no borra el detalle', () async {
    final dto = loadDetailFixture('pokemon_detail_eevee');
    await save(dto);

    // Lo mismo que hace SyncCoordinator con una página.
    final rows = PokemonMapper.toRows([dto.pokemon]);
    await db.batch(
      (b) => b.insertAllOnConflictUpdate(db.pokemonEntries, rows.pokemon),
    );

    final row = (await db.pokemonDetailDao.getDetail(133))!.pokemon.pokemon;
    expect(row.detailFetchedAt, fetchedAt);
    expect(row.height, 3);
    expect(row.shinySpriteUrl, isNotNull);
  });

  test('si algo falla al guardar, no queda nada a medias', () async {
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await db.customStatement('DROP TABLE pokemon_move');

    await expectLater(
      save(loadDetailFixture('pokemon_detail_eevee')),
      throwsA(isA<SqliteException>()),
    );

    expect(await count(db.pokemonEntries), 0);
    expect(await count(db.pokemonStatEntries), 0);
    expect(await count(db.speciesEntries), 0);
  });

  test('borrar el Pokémon borra su ficha en cascada', () async {
    await save(loadDetailFixture('pokemon_detail_tauros'));

    await (db.delete(db.pokemonEntries)..where((p) => p.id.equals(128))).go();

    expect(await count(db.pokemonStatEntries), 0);
    expect(await count(db.pokemonMoveEntries), 0);
    expect(await count(db.pokemonFormEntries), 0);
  });

  test('watchDetail emite de nuevo al guardar la ficha', () async {
    final dto = loadDetailFixture('pokemon_detail_tauros');
    final emissions = db.pokemonDetailDao
        .watchDetail(128)
        .map((e) => e?.pokemon.pokemon.detailFetchedAt);

    expect(emissions, emitsInOrder([isNull, fetchedAt]));
    await Future<void>.delayed(Duration.zero);
    await save(dto);
  });

  group('PokemonDetailMapper', () {
    test('elige el efecto en español y si no, en inglés', () {
      const es = LocalizedTextDto(language: 'es', text: 'Huye seguro.');
      const en = LocalizedTextDto(language: 'en', text: 'Flees.');

      expect(PokemonDetailMapper.pickEffect([en, es]), same(es));
      expect(PokemonDetailMapper.pickEffect([en]), same(en));
      expect(PokemonDetailMapper.pickEffect(const []), isNull);
    });

    test('las filas no repiten movimientos, versiones ni métodos', () {
      final dto = loadDetailFixture('pokemon_detail_eevee');
      final rows = PokemonDetailMapper.toRows(dto, fetchedAt: fetchedAt);

      expect(rows.pokemonMoves, hasLength(dto.moves.length));
      final moveIds = rows.moves.map((m) => m.id.value).toList();
      expect(moveIds.toSet(), hasLength(moveIds.length));
      expect(rows.learnMethods.length, lessThan(10));
      expect(rows.pokemon.detailFetchedAt.value, fetchedAt);
      // El Pokémon no se repite entre sus propias variantes.
      expect(rows.varieties.map((v) => v.id.value), isNot(contains(133)));
    });
  });
}
