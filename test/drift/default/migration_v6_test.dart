// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;

/// Migración v5 → v6: los datos de batalla de los movimientos son columnas
/// opcionales. Los movimientos y favoritos guardados siguen ahí, y las fichas
/// quedan marcadas para volver a descargarse con esos datos.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('v5 → v6: los movimientos quedan sin datos de batalla y la ficha '
      'se vuelve a descargar', () async {
    final fetchedAt = DateTime(2026, 11, 30);

    await verifier.testWithDataIntegrity(
      oldVersion: 5,
      newVersion: 6,
      createOld: v5.DatabaseAtV5.new,
      createNew: v6.DatabaseAtV6.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.pokemon,
            v5.PokemonData(
              id: 6,
              name: 'charizard',
              dexNumber: 6,
              generationId: 1,
              isDefault: 1,
              detailFetchedAt: fetchedAt.millisecondsSinceEpoch ~/ 1000,
            ),
          )
          ..insert(
            oldDb.favorite,
            const v5.FavoriteData(pokemonId: 6, createdAt: 0),
          )
          ..insert(oldDb.move, const v5.MoveData(id: 53, name: 'flamethrower'));
      },
      validateItems: (newDb) async {
        final pokemon = await newDb.select(newDb.pokemon).getSingle();
        expect(pokemon.detailFetchedAt, isNull);
        expect(await newDb.select(newDb.favorite).get(), hasLength(1));
        final move = await newDb.select(newDb.move).getSingle();
        expect(move.name, 'flamethrower');
        expect(move.power, isNull);
        expect(move.typeId, isNull);
        expect(move.flavorTextEs, isNull);
      },
    );
  });
}
