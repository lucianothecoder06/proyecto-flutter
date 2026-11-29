import '../../../../core/database/app_database.dart';
import '../local/pokemon_fingerprints.dart';
import '../mappers/pokemon_mapper.dart';
import '../remote/dtos/catalog_page_dto.dart';

/// Revisión de alteraciones del catálogo (OF-19 · OF-20 · OF-21 · PA-16).
///
/// Compara cada Pokémon guardado con su huella. Si no coincide, lo vuelve a
/// pedir a PokeAPI y reescribe sus datos del catálogo: PokeAPI gana siempre
/// (OF-19). Solo toca `pokemon`, `type` y `pokemon_type`; favoritos, trivia y
/// logros no se modifican (OF-21).
///
/// No conoce cómo se dispara: lo llaman el arranque, la reconexión, la
/// apertura de una ficha y el intervalo periódico.
class CatalogIntegrity {
  CatalogIntegrity({required AppDatabase database, required this._fetchById})
    : _db = database;

  final AppDatabase _db;

  /// Datos del catálogo de un Pokémon por id; `null` si PokeAPI no lo tiene.
  final Future<PokemonDto?> Function(int id) _fetchById;

  Future<int>? _inFlight;

  /// Revisa y restaura. Devuelve cuántos Pokémon restauró.
  ///
  /// Si la API no responde, lanza su fallo y los datos locales quedan como
  /// están. Quien llama decide si lo muestra. Una sola revisión a la vez
  /// (RNF-RES-03): una llamada mientras corre recibe el mismo resultado.
  Future<int> check() =>
      _inFlight ??= _run().whenComplete(() => _inFlight = null);

  Future<int> _run() async {
    final altered = await _db.pokemonDao.findAlteredIds();
    var restored = 0;
    for (final id in altered) {
      final dto = await _fetchById(id);
      if (dto == null) continue; // PokeAPI ya no tiene ese id: no se toca.
      await _restore(id, dto);
      restored++;
    }
    return restored;
  }

  /// Escribe los datos de PokeAPI en una transacción y recalcula la huella.
  /// Usa upsert: la fila no se borra, así los favoritos (FK con cascada)
  /// siguen.
  Future<void> _restore(int id, PokemonDto dto) => _db.transaction(() async {
    final rows = PokemonMapper.toRows([dto]);
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(_db.typeEntries, rows.types);
      b.insertAllOnConflictUpdate(_db.pokemonEntries, rows.pokemon);
      b.deleteWhere(_db.pokemonTypeEntries, (t) => t.pokemonId.equals(id));
      b.insertAll(_db.pokemonTypeEntries, rows.pokemonTypes);
    });
    await _db.pokemonDao.stampFingerprints([id]);
  });
}
