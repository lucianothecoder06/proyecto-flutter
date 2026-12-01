import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../sync/catalog_fingerprint.dart';
import 'pokemon_dao.dart';

/// Huellas del catálogo guardado (OF-19 · OF-21 · PS-12).
///
/// Quien escribe un Pokémon del catálogo (sincronización, ficha, restauración)
/// recalcula su huella dentro de la misma transacción. Así la huella guardada
/// siempre refleja lo que la app escribió, y solo una edición externa la deja
/// distinta de los datos.
extension PokemonFingerprints on PokemonDao {
  /// Recalcula la huella de [ids] a partir de lo que hay guardado ahora.
  /// Llamarlo dentro de la transacción que escribió esas filas.
  Future<void> stampFingerprints(Iterable<int> ids) async {
    final list = ids.toSet().toList();
    if (list.isEmpty) return;
    final rows = await (select(
      pokemonEntries,
    )..where((p) => p.id.isIn(list))).get();
    final types = await (select(
      pokemonTypeEntries,
    )..where((t) => t.pokemonId.isIn(list))).get();
    final byPokemon = _groupTypes(types);
    await batch((b) {
      for (final row in rows) {
        b.update(
          pokemonEntries,
          PokemonEntriesCompanion(
            sha1: Value(_fingerprintOf(row, byPokemon[row.id] ?? const [])),
          ),
          where: (p) => p.id.equals(row.id),
        );
      }
    });
  }

  /// Ids de los Pokémon cuyos datos ya no coinciden con su huella: alguien
  /// los cambió en la base local (OF-19, PA-16).
  ///
  /// Las filas sin huella (guardadas antes de la v5) reciben la actual y no
  /// cuentan como alteradas: no hay con qué compararlas.
  Future<List<int>> findAlteredIds() async {
    final rows = await select(pokemonEntries).get();
    final types = await select(pokemonTypeEntries).get();
    final byPokemon = _groupTypes(types);
    final altered = <int>[];
    final unstamped = <int>[];
    for (final row in rows) {
      final stored = row.sha1;
      if (stored == null) {
        unstamped.add(row.id);
      } else if (stored != _fingerprintOf(row, byPokemon[row.id] ?? const [])) {
        altered.add(row.id);
      }
    }
    await stampFingerprints(unstamped);
    return altered;
  }
}

Map<int, List<({int slot, int typeId})>> _groupTypes(
  List<PokemonTypeRow> types,
) {
  final grouped = <int, List<({int slot, int typeId})>>{};
  for (final t in types) {
    grouped.putIfAbsent(t.pokemonId, () => []).add((
      slot: t.slot,
      typeId: t.typeId,
    ));
  }
  return grouped;
}

String _fingerprintOf(PokemonRow row, List<({int slot, int typeId})> types) =>
    catalogFingerprint(
      id: row.id,
      name: row.name,
      dexNumber: row.dexNumber,
      generationId: row.generationId,
      isDefault: row.isDefault,
      artworkUrl: row.artworkUrl,
      spriteUrl: row.spriteUrl,
      types: types,
    );
