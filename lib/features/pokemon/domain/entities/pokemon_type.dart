/// Un tipo elemental (fuego, agua…) tal como lo usa el dominio.
///
/// Dart puro (RNF-MAN-02): sin imports de Flutter, Dio ni Drift, para que el
/// dominio no dependa de cómo se pinta ni de dónde salen los datos.
class PokemonType {
  const PokemonType({required this.id, required this.name});

  /// Id de PokeAPI, estable entre sincronizaciones.
  final int id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is PokemonType && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  @override
  String toString() => 'PokemonType($id, $name)';
}
