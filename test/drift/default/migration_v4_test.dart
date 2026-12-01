// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;

/// Migración v3 → v4 (RF-DET-08): la imagen de cada forma es una columna
/// opcional nueva. Lo guardado antes sigue ahí y queda sin imagen.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('v3 → v4: las formas guardadas sobreviven sin imagen', () async {
    const oldPokemon = [
      v3.PokemonData(
        id: 201,
        name: 'unown',
        dexNumber: 201,
        generationId: 2,
        isDefault: 1,
      ),
    ];
    const oldForms = [
      v3.PokemonFormData(
        id: 201,
        pokemonId: 201,
        name: 'unown-a',
        isDefault: 1,
        isMega: 0,
        isBattleOnly: 0,
        sortOrder: 0,
      ),
      v3.PokemonFormData(
        id: 10001,
        pokemonId: 201,
        name: 'unown-b',
        formName: 'b',
        isDefault: 0,
        isMega: 0,
        isBattleOnly: 0,
        sortOrder: 1,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.pokemon, oldPokemon);
        batch.insertAll(oldDb.pokemonForm, oldForms);
      },
      validateItems: (newDb) async {
        final forms = await newDb.select(newDb.pokemonForm).get();
        expect(
          forms.map((f) => f.name),
          unorderedEquals(['unown-a', 'unown-b']),
        );
        expect(forms.every((f) => f.spriteUrl == null), isTrue);
      },
    );
  });
}
