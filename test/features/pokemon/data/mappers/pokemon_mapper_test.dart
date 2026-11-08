import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/mappers/pokemon_mapper.dart';
import 'package:pokedex/features/pokemon/data/remote/dtos/catalog_page_dto.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';

/// Pruebas de DTOs y mappers contra respuestas reales de PokeAPI (ADR-0002).
CatalogPageDto loadFixture(String name) {
  final json = jsonDecode(File('test/fixtures/$name.json').readAsStringSync());
  return CatalogPageDto.fromJson(
    (json as Map<String, dynamic>)['data'] as Map<String, dynamic>,
  );
}

void main() {
  group('CatalogPageDto.fromJson', () {
    test('lee la primera página completa', () {
      final page = loadFixture('catalog_page_first');

      expect(page.pokemon, hasLength(20));
      expect(page.totalCount, 1351);

      final bulbasaur = page.pokemon.first;
      expect(bulbasaur.id, 1);
      expect(bulbasaur.name, 'bulbasaur');
      expect(bulbasaur.speciesId, 1);
      expect(bulbasaur.generationId, 1);
      expect(bulbasaur.isDefault, isTrue);
      expect(bulbasaur.types.map((t) => (t.slot, t.typeName)), [
        (1, 'grass'),
        (2, 'poison'),
      ]);
      expect(bulbasaur.artworkUrl, endsWith('/official-artwork/1.png'));
      expect(bulbasaur.spriteUrl, endsWith('/pokemon/1.png'));
      expect(bulbasaur.baseStatTotal, 318);
    });

    test('el total base viene del agregado de PokeAPI (RF-FIL-03)', () {
      final page = loadFixture('catalog_page_first');

      expect(page.pokemon.map((p) => p.baseStatTotal).take(3), [318, 405, 525]);
      expect(page.pokemon.every((p) => p.baseStatTotal != null), isTrue);
    });

    test('la última página trae formas alternativas sin imagen (PS-08)', () {
      final page = loadFixture('catalog_page_last');

      expect(page.pokemon, hasLength(71));
      expect(page.pokemon.every((p) => !p.isDefault), isTrue);

      final noImage = page.pokemon.firstWhere((p) => p.id == 10264);
      expect(noImage.artworkUrl, isNull);
      expect(noImage.spriteUrl, isNull);
      // Una forma alternativa comparte número de Pokédex con su especie.
      expect(noImage.speciesId, lessThan(noImage.id));
    });

    test('lanza FormatException si falta un campo obligatorio', () {
      final broken = {
        'pokemon': [
          {'id': 1, 'name': 'bulbasaur'},
        ],
        'pokemon_aggregate': {
          'aggregate': {'count': 1},
        },
      };

      expect(
        () => CatalogPageDto.fromJson(broken),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('pokemonspecy'),
          ),
        ),
      );
    });

    test('acepta pokemonsprites vacío como Pokémon sin imagen', () {
      final dto = PokemonDto.fromJson({
        'id': 1,
        'name': 'x',
        'pokemon_species_id': 1,
        'is_default': true,
        'pokemonspecy': {'generation_id': 1},
        'pokemontypes': <Object>[],
        'pokemonsprites': <Object>[],
      });

      expect(dto.artworkUrl, isNull);
      expect(dto.spriteUrl, isNull);
      // Sin `pokemonstats_aggregate` (respuestas viejas) no hay total.
      expect(dto.baseStatTotal, isNull);
    });
  });

  group('PokemonMapper.toRows', () {
    test('una fila por Pokémon y cada tipo una sola vez', () {
      final page = loadFixture('catalog_page_first');
      final rows = PokemonMapper.toRows(page.pokemon);

      expect(rows.pokemon, hasLength(20));
      final typeIds = rows.types.map((t) => t.id.value).toList();
      expect(typeIds.toSet(), hasLength(typeIds.length));
      expect(
        rows.pokemonTypes,
        hasLength(page.pokemon.fold<int>(0, (n, p) => n + p.types.length)),
      );
    });

    test('dexNumber sale de pokemon_species_id', () {
      final page = loadFixture('catalog_page_last');
      final dto = page.pokemon.first;
      final row = PokemonMapper.toPokemonRow(dto);

      expect(row.id.value, dto.id);
      expect(row.dexNumber.value, dto.speciesId);
      expect(row.isDefault.value, isFalse);
      expect(row.baseStatTotal.value, dto.baseStatTotal);
    });

    test('sin total base la columna queda fuera del upsert', () {
      final dto = loadFixture('catalog_page_first').pokemon.first;
      final row = PokemonMapper.toPokemonRow(
        PokemonDto(
          id: dto.id,
          name: dto.name,
          speciesId: dto.speciesId,
          isDefault: dto.isDefault,
          generationId: dto.generationId,
          types: dto.types,
        ),
      );

      expect(row.baseStatTotal.present, isFalse);
    });
  });

  group('ida y vuelta por Drift', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    Future<void> save(CatalogPageDto page) {
      final rows = PokemonMapper.toRows(page.pokemon);
      return db.batch((b) {
        b.insertAllOnConflictUpdate(db.typeEntries, rows.types);
        b.insertAllOnConflictUpdate(db.pokemonEntries, rows.pokemon);
        b.insertAllOnConflictUpdate(db.pokemonTypeEntries, rows.pokemonTypes);
      });
    }

    test(
      'DTO → filas → entidad conserva los datos y el orden de tipos',
      () async {
        await save(loadFixture('catalog_page_first'));

        final catalog = await db.pokemonDao.watchCatalog().first;
        final pokemon = catalog.map(PokemonMapper.toEntity).toList();

        expect(pokemon, hasLength(20));
        final bulbasaur = pokemon.first;
        expect(bulbasaur.name, 'bulbasaur');
        expect(bulbasaur.dexNumber, 1);
        expect(bulbasaur.primaryType, const PokemonType(id: 12, name: 'grass'));
        expect(
          bulbasaur.secondaryType,
          const PokemonType(id: 4, name: 'poison'),
        );
        expect(bulbasaur.baseStatTotal, 318);
      },
    );

    test('guardar la misma página dos veces no duplica filas', () async {
      final page = loadFixture('catalog_page_last');
      await save(page);
      await save(page);

      final catalog = await db.pokemonDao.watchCatalog().first;
      expect(catalog, hasLength(71));

      final noImage = catalog
          .map(PokemonMapper.toEntity)
          .firstWhere((p) => p.id == 10264);
      expect(noImage.artworkUrl, isNull);
    });
  });
}
