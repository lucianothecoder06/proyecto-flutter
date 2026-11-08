/// Cuánto del catálogo hay en la base local, para el aviso de catálogo
/// parcial (RF-FIL-05 · PA-05): si la sincronización no terminó, una
/// búsqueda sin resultados puede deberse a que falta ese Pokémon, no a que
/// no exista.
///
/// Dart puro (RNF-MAN-02).
class CatalogCompleteness {
  const CatalogCompleteness({
    required this.storedCount,
    required this.totalCount,
    required this.isComplete,
  });

  /// Pokémon guardados en la base.
  final int storedCount;

  /// Total que informó PokeAPI en la última página descargada, o `null` si
  /// nunca se llegó a bajar ninguna.
  final int? totalCount;

  /// `true` si el catálogo local está entero: la última sincronización
  /// terminó, o ya hay tantos Pokémon como el total conocido. Lo segundo
  /// cubre una resincronización en curso sobre un catálogo que ya estaba
  /// completo, que no debe mostrar el aviso.
  final bool isComplete;

  /// Pokémon que faltan según el total conocido, o `null` si no se conoce.
  int? get missingCount {
    final total = totalCount;
    if (total == null) return null;
    final missing = total - storedCount;
    return missing > 0 ? missing : 0;
  }

  @override
  bool operator ==(Object other) =>
      other is CatalogCompleteness &&
      other.storedCount == storedCount &&
      other.totalCount == totalCount &&
      other.isComplete == isComplete;

  @override
  int get hashCode => Object.hash(storedCount, totalCount, isComplete);

  @override
  String toString() =>
      'CatalogCompleteness($storedCount/${totalCount ?? '?'}, '
      'complete: $isComplete)';
}
