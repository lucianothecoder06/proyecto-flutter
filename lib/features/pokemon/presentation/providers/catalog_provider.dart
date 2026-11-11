import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/pokemon_providers.dart';
import '../../domain/entities/catalog_completeness.dart';
import '../../domain/entities/pokemon.dart';
import 'catalog_query_provider.dart';

/// Catálogo que pinta [CatalogPage]. Sale de la base local, así que vuelve a
/// emitir solo cuando la sincronización guarda nuevas páginas.
///
/// Para reintentar tras un error basta con `ref.invalidate(catalogProvider)`.
/// Se apaga el reintento automático de Riverpod 3: sin él la pantalla se
/// quedaría cargando en vez de mostrar el error con «Reintentar».
final catalogProvider = StreamProvider<List<Pokemon>>(
  (ref) => ref.watch(pokemonRepositoryProvider).watchCatalog(),
  retry: (_, _) => null,
);

/// Descarga del catálogo, lanzada en el arranque por `createAppContainer`
/// sin esperarla (OF-03 · PA-01); si nadie la lanzó antes, la lanza
/// [CatalogPage] al observarla. Mientras corre, las
/// páginas ya guardadas aparecen solas en [catalogProvider].
///
/// Termina con el `Failure` de la sincronización; «Reintentar» hace
/// `ref.invalidate(catalogSyncProvider)` y la retoma desde el último offset.
final catalogSyncProvider = FutureProvider<void>(
  (ref) => ref.watch(pokemonRepositoryProvider).syncCatalog(),
  retry: (_, _) => null,
);

/// Catálogo con la búsqueda, los filtros y el orden de [catalogQueryProvider]
/// aplicados en la base (RF-FIL-01 · RF-FIL-03). Cada cambio de la consulta
/// abre una consulta SQL nueva; mientras llega, Riverpod conserva la lista
/// anterior como valor de la recarga.
///
/// Al arrancar espera a que [catalogQueryProvider] cargue lo guardado en vez
/// de empezar con `CatalogQuery.initial`: esa carga es una lectura de
/// preferencias de milisegundos, nunca falla (cae a la inicial) y así la
/// lista no aparece primero por número para reordenarse un instante después.
///
/// Igual que [catalogProvider], sin reintento automático: para reintentar,
/// `ref.invalidate(filteredCatalogProvider)`.
final filteredCatalogProvider = StreamProvider<List<Pokemon>>((ref) async* {
  final query = await ref.watch(catalogQueryProvider.future);
  yield* ref.watch(pokemonRepositoryProvider).watchFilteredCatalog(query);
}, retry: (_, _) => null);

/// Si el catálogo local está completo o cuántos faltan, para el aviso de
/// catálogo parcial (RF-FIL-05 · PA-05). Se actualiza con cada página que
/// guarda [catalogSyncProvider].
final catalogCompletenessProvider = StreamProvider<CatalogCompleteness>(
  (ref) => ref.watch(pokemonRepositoryProvider).watchCatalogCompleteness(),
  retry: (_, _) => null,
);
