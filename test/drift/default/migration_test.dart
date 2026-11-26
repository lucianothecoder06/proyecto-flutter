// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;

/// Pruebas de migración (PS-10). La base y los esquemas de `generated/` salen
/// de `drift_schemas/` con `dart run drift_dev make-migrations`.
///
/// - «esquema»: cada salto posible entre versiones deja exactamente el
///   esquema que espera el código (tablas, columnas, índices).
/// - «datos»: una prueba por versión que comprueba que lo guardado por la
///   versión anterior (catálogo, favoritos, cursor) sobrevive.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('esquema', () {
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('desde v$fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('hasta v$toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  group('datos', () {
    test(
      'v1 → v2: el catálogo, los favoritos y el cursor sobreviven',
      () async {
        // Fechas como las guarda Drift: segundos desde 1970.
        const favoritedAt = 1762560000;
        const startedAt = 1762473600;

        const oldPokemon = [
          v1.PokemonData(
            id: 1,
            name: 'bulbasaur',
            dexNumber: 1,
            generationId: 1,
            isDefault: 1,
            artworkUrl: 'https://example.com/1.png',
            spriteUrl: 'https://example.com/s1.png',
          ),
          v1.PokemonData(
            id: 10264,
            name: 'forma-sin-imagen',
            dexNumber: 1017,
            generationId: 9,
            isDefault: 0,
          ),
        ];
        const oldTypes = [
          v1.TypeData(id: 12, name: 'grass'),
          v1.TypeData(id: 4, name: 'poison'),
        ];
        const oldPokemonTypes = [
          v1.PokemonTypeData(pokemonId: 1, typeId: 12, slot: 1),
          v1.PokemonTypeData(pokemonId: 1, typeId: 4, slot: 2),
          v1.PokemonTypeData(pokemonId: 10264, typeId: 12, slot: 1),
        ];
        const oldFavorites = [
          v1.FavoriteData(pokemonId: 1, createdAt: favoritedAt),
        ];
        const oldSync = [
          v1.SyncMetadataData(
            resource: 'catalog',
            cursorOffset: 700,
            totalCount: 1351,
            startedAt: startedAt,
          ),
        ];

        // Lo mismo en v2, con las columnas nuevas vacías.
        const expectedPokemon = [
          v2.PokemonData(
            id: 1,
            name: 'bulbasaur',
            dexNumber: 1,
            generationId: 1,
            isDefault: 1,
            artworkUrl: 'https://example.com/1.png',
            spriteUrl: 'https://example.com/s1.png',
          ),
          v2.PokemonData(
            id: 10264,
            name: 'forma-sin-imagen',
            dexNumber: 1017,
            generationId: 9,
            isDefault: 0,
          ),
        ];

        await verifier.testWithDataIntegrity(
          oldVersion: 1,
          newVersion: 2,
          createOld: v1.DatabaseAtV1.new,
          createNew: v2.DatabaseAtV2.new,
          openTestedDatabase: AppDatabase.new,
          createItems: (batch, oldDb) {
            batch.insertAll(oldDb.pokemon, oldPokemon);
            batch.insertAll(oldDb.type, oldTypes);
            batch.insertAll(oldDb.pokemonType, oldPokemonTypes);
            batch.insertAll(oldDb.favorite, oldFavorites);
            batch.insertAll(oldDb.syncMetadata, oldSync);
          },
          validateItems: (newDb) async {
            expect(await newDb.select(newDb.pokemon).get(), expectedPokemon);
            expect(
              await newDb.select(newDb.type).get(),
              unorderedEquals(const [
                v2.TypeData(id: 12, name: 'grass'),
                v2.TypeData(id: 4, name: 'poison'),
              ]),
            );
            expect(await newDb.select(newDb.pokemonType).get(), const [
              v2.PokemonTypeData(pokemonId: 1, typeId: 12, slot: 1),
              v2.PokemonTypeData(pokemonId: 1, typeId: 4, slot: 2),
              v2.PokemonTypeData(pokemonId: 10264, typeId: 12, slot: 1),
            ]);
            expect(await newDb.select(newDb.favorite).get(), const [
              v2.FavoriteData(pokemonId: 1, createdAt: favoritedAt),
            ]);
            // Una sincronización a medias sigue pudiendo reanudarse (PS-07).
            expect(await newDb.select(newDb.syncMetadata).get(), const [
              v2.SyncMetadataData(
                resource: 'catalog',
                cursorOffset: 700,
                totalCount: 1351,
                startedAt: startedAt,
              ),
            ]);
            // Las tablas del detalle existen y empiezan vacías.
            expect(await newDb.select(newDb.pokemonStat).get(), isEmpty);
            expect(await newDb.select(newDb.pokemonMove).get(), isEmpty);
          },
        );
      },
    );

    test(
      'v1 → v2: la app migrada lee el catálogo y mantiene las cascadas',
      () async {
        final schema = await verifier.schemaAt(1);
        final oldDb = v1.DatabaseAtV1(schema.newConnection());
        await oldDb
            .into(oldDb.pokemon)
            .insert(
              const v1.PokemonData(
                id: 133,
                name: 'eevee',
                dexNumber: 133,
                generationId: 1,
                isDefault: 1,
              ),
            );
        await oldDb
            .into(oldDb.favorite)
            .insert(const v1.FavoriteData(pokemonId: 133, createdAt: 0));
        await oldDb.close();

        final db = AppDatabase(schema.newConnection());
        final catalog = await db.pokemonDao.watchCatalog().first;
        expect(catalog.single.pokemon.name, 'eevee');
        expect(catalog.single.pokemon.baseStatTotal, isNull);
        expect(catalog.single.pokemon.detailFetchedAt, isNull);

        // Las claves foráneas siguen activas tras migrar: borrar el Pokémon
        // arrastra su favorito.
        await db.delete(db.pokemonEntries).go();
        expect(await db.select(db.favoriteEntries).get(), isEmpty);
        await db.close();
      },
    );

    test(
      'v2 → v3: el catálogo, el detalle y los favoritos sobreviven',
      () async {
        const favoritedAt = 1762560000;
        const oldPokemon = [
          v2.PokemonData(
            id: 133,
            name: 'eevee',
            dexNumber: 133,
            generationId: 1,
            isDefault: 1,
            baseStatTotal: 325,
            detailFetchedAt: favoritedAt,
          ),
        ];
        const oldFavorites = [
          v2.FavoriteData(pokemonId: 133, createdAt: favoritedAt),
        ];

        await verifier.testWithDataIntegrity(
          oldVersion: 2,
          newVersion: 3,
          createOld: v2.DatabaseAtV2.new,
          createNew: v3.DatabaseAtV3.new,
          openTestedDatabase: AppDatabase.new,
          createItems: (batch, oldDb) {
            batch.insertAll(oldDb.pokemon, oldPokemon);
            batch.insertAll(oldDb.favorite, oldFavorites);
          },
          validateItems: (newDb) async {
            expect(await newDb.select(newDb.pokemon).get(), const [
              v3.PokemonData(
                id: 133,
                name: 'eevee',
                dexNumber: 133,
                generationId: 1,
                isDefault: 1,
                baseStatTotal: 325,
                detailFetchedAt: favoritedAt,
              ),
            ]);
            expect(await newDb.select(newDb.favorite).get(), const [
              v3.FavoriteData(pokemonId: 133, createdAt: favoritedAt),
            ]);
            // Las tablas de la trivia existen y empiezan vacías.
            expect(await newDb.select(newDb.triviaResult).get(), isEmpty);
            expect(await newDb.select(newDb.triviaAnswer).get(), isEmpty);
            expect(await newDb.select(newDb.achievement).get(), isEmpty);
          },
        );
      },
    );
  });
}
