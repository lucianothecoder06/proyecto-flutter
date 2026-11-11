import 'pokemon_type.dart';

/// Un Pokémon del catálogo tal como lo usa el dominio.
///
/// Dart puro (RNF-MAN-02): la capa de datos convierte las filas de Drift
/// (`PokemonRow`, `TypeRow`) a esta clase, y la UI solo conoce esta.
class Pokemon {
  const Pokemon({
    required this.id,
    required this.name,
    required this.dexNumber,
    required this.generationId,
    required this.types,
    this.isDefault = true,
    this.artworkUrl,
    this.spriteUrl,
    this.baseStatTotal,
  });

  /// Id de PokeAPI. Distingue las formas alternativas de una misma especie.
  final int id;
  final String name;

  /// Número de la Pokédex nacional; las formas alternativas lo comparten.
  final int dexNumber;
  final int generationId;

  /// Uno o dos tipos, el primario primero.
  final List<PokemonType> types;

  /// `false` en las formas alternativas (megas, regionales…).
  final bool isDefault;

  /// Pueden faltar en algunas formas (PS-08); la UI muestra una silueta.
  final String? artworkUrl;
  final String? spriteUrl;

  /// Suma de las seis estadísticas base, para ordenar por ella (RF-FIL-03).
  /// Nula si aún no se sincronizó con un catálogo que la traiga.
  final int? baseStatTotal;

  PokemonType get primaryType => types.first;
  PokemonType? get secondaryType => types.length > 1 ? types[1] : null;

  @override
  bool operator ==(Object other) =>
      other is Pokemon &&
      other.id == id &&
      other.name == name &&
      other.dexNumber == dexNumber &&
      other.generationId == generationId &&
      other.isDefault == isDefault &&
      other.artworkUrl == artworkUrl &&
      other.spriteUrl == spriteUrl &&
      other.baseStatTotal == baseStatTotal &&
      _sameTypes(other.types, types);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    dexNumber,
    generationId,
    isDefault,
    artworkUrl,
    spriteUrl,
    baseStatTotal,
    Object.hashAll(types),
  );

  @override
  String toString() => 'Pokemon(#$dexNumber $name, id: $id)';

  static bool _sameTypes(List<PokemonType> a, List<PokemonType> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
