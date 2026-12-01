// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;

/// Migración v4 → v5 (OF-19): la huella del catálogo es una columna opcional.
/// Lo guardado antes sigue ahí y queda sin huella hasta la primera revisión.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('v4 → v5: el catálogo sobrevive sin huella', () async {
    const oldPokemon = [
      v4.PokemonData(
        id: 1,
        name: 'bulbasaur',
        dexNumber: 1,
        generationId: 1,
        isDefault: 1,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.pokemon, oldPokemon);
      },
      validateItems: (newDb) async {
        final rows = await newDb.select(newDb.pokemon).get();
        expect(rows.map((r) => r.name), ['bulbasaur']);
        expect(rows.single.sha1, isNull);
      },
    );
  });
}
