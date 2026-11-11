/// Estado guardado de la sincronización del catálogo: de dónde salen los
/// datos que ve el usuario y desde cuándo (IND-05).
///
/// Dart puro (RNF-MAN-02): la capa de datos lo arma desde `sync_metadata`.
class SyncStatus {
  const SyncStatus({
    this.lastCompletedAt,
    this.savedCount = 0,
    this.totalCount,
    this.isIncomplete = false,
  });

  /// Nunca se ha sincronizado: la base está vacía.
  static const never = SyncStatus();

  /// Cuándo terminó la última sincronización completa, o `null` si nunca
  /// terminó ninguna.
  final DateTime? lastCompletedAt;

  /// Pokémon guardados por la sincronización en curso o la última cortada.
  final int savedCount;

  /// Total que anunció PokeAPI, o `null` si aún no respondió nunca.
  final int? totalCount;

  /// Nunca terminó una pasada completa: faltan Pokémon por descargar.
  /// Una actualización cortada después de una pasada completa no cuenta,
  /// porque los Pokémon de la pasada anterior siguen guardados.
  final bool isIncomplete;

  @override
  bool operator ==(Object other) =>
      other is SyncStatus &&
      other.lastCompletedAt == lastCompletedAt &&
      other.savedCount == savedCount &&
      other.totalCount == totalCount &&
      other.isIncomplete == isIncomplete;

  @override
  int get hashCode =>
      Object.hash(lastCompletedAt, savedCount, totalCount, isIncomplete);
}
