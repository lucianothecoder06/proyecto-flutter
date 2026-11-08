import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/preferences/catalog_preferences_providers.dart';
import '../../domain/entities/catalog_query.dart';
import '../../domain/failures/failure.dart';

/// Búsqueda, filtros y orden actuales del catálogo (RF-FIL-04).
///
/// Al crearse carga la última consulta guardada; mientras tanto el provider
/// está en `AsyncLoading`, que dura lo que tarda en abrir las preferencias.
/// Cada cambio se aplica en el acto y luego se guarda, así al volver a abrir
/// la app el catálogo queda como lo dejó el usuario.
///
/// Este provider solo describe la consulta; aplicarla al catálogo (SQL de
/// búsqueda y filtros) es trabajo aparte.
final catalogQueryProvider =
    AsyncNotifierProvider<CatalogQueryNotifier, CatalogQuery>(
      CatalogQueryNotifier.new,
    );

class CatalogQueryNotifier extends AsyncNotifier<CatalogQuery> {
  @override
  Future<CatalogQuery> build() =>
      ref.watch(catalogPreferencesRepositoryProvider).loadCatalogQuery();

  /// Cada pulsación guarda; si hiciera falta, el campo de búsqueda puede
  /// aplicar un debounce antes de llamar aquí.
  Future<void> setSearchText(String text) =>
      _update((q) => q.copyWith(searchText: text));

  Future<void> toggleType(int typeId) => _update((q) => q.toggleType(typeId));

  Future<void> setTypes(Set<int> typeIds) =>
      _update((q) => q.copyWith(typeIds: typeIds));

  /// `null` quita el filtro de generación.
  Future<void> setGeneration(int? generationId) =>
      _update((q) => q.copyWith(generationId: generationId));

  /// Cambia el criterio; si no se indica [direction], conserva la actual.
  Future<void> setSort(CatalogSortField field, {SortDirection? direction}) =>
      _update((q) => q.copyWith(sortField: field, sortDirection: direction));

  Future<void> toggleSortDirection() => _update(
    (q) => q.copyWith(
      sortDirection: q.sortDirection == SortDirection.ascending
          ? SortDirection.descending
          : SortDirection.ascending,
    ),
  );

  /// Quita búsqueda y filtros, pero conserva el orden elegido.
  Future<void> clearFilters() => _update(
    (q) => q.copyWith(searchText: '', typeIds: const {}, generationId: null),
  );

  /// Vuelve a [CatalogQuery.initial], orden incluido.
  Future<void> reset() => _update((_) => CatalogQuery.initial);

  Future<void> _update(CatalogQuery Function(CatalogQuery) change) async {
    // Si todavía está cargando, espera a lo guardado para no pisarlo. Se lee
    // `state` después del await para encadenar cambios hechos seguidos.
    await future;
    if (!ref.mounted) return;

    final current = state.requireValue;
    final next = change(current);
    if (next == current) return;
    state = AsyncData(next);

    try {
      await ref
          .read(catalogPreferencesRepositoryProvider)
          .saveCatalogQuery(next);
    } on Failure {
      // El cambio ya se ve en pantalla; si no se pudo guardar, solo se
      // pierde al cerrar la app. No vale la pena interrumpir al usuario.
    }
  }
}
