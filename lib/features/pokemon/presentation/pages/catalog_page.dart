import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/settings/ajustes_page.dart';
import '../../domain/entities/catalog_query.dart';
import '../../domain/entities/pokemon.dart';
import '../pokemon_routes.dart';
import '../providers/catalog_provider.dart';
import '../providers/catalog_query_provider.dart';
import '../providers/data_status_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/catalog_filters_bar.dart';
import '../widgets/catalog_states.dart';
import '../widgets/data_status_indicator.dart';
import '../widgets/favorite_actions.dart';
import '../widgets/pokemon_tile.dart';

/// Catálogo con búsqueda, filtros, orden y favoritos.
///
/// Combina dos fuentes: lo que ya hay en la base local ([catalogProvider]) y
/// la descarga en curso ([catalogSyncProvider]). Así la lista aparece en
/// cuanto llega la primera página, y un fallo de red solo tapa la pantalla
/// si no hay nada guardado que mostrar.
///
/// Sin búsqueda ni filtros y con el orden por defecto se pinta
/// [catalogProvider] tal cual; en cuanto el usuario cambia algo se pasa a
/// [filteredCatalogProvider], que resuelve la consulta en SQL (RNF-REN-02).
class CatalogPage extends ConsumerWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final sync = ref.watch(catalogSyncProvider);
    final isIncomplete =
        ref.watch(syncStatusProvider).value?.isIncomplete ?? true;

    void retrySync() => ref.invalidate(catalogSyncProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [DataStatusIcon(), SizedBox(width: 4), Text('Pokédex')],
        ),
        actions: [
          IconButton(
            tooltip: 'Favoritos',
            icon: const Icon(Icons.star_rounded),
            onPressed: () => context.push(PokemonRoutes.favorites),
          ),
          IconButton(
            tooltip: 'Trivia',
            icon: const Icon(Icons.quiz_outlined),
            onPressed: () => context.push(PokemonRoutes.trivia),
          ),
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(ajustesRoute),
          ),
        ],
      ),
      body: switch (catalog) {
        AsyncData(:final value) when value.isEmpty => switch (sync) {
          // Al reintentar, Riverpod conserva el error anterior mientras
          // recarga; la recarga manda para que el error no se quede pegado.
          AsyncValue(isLoading: true) => const CatalogLoading(
            message: 'Descargando el catálogo…',
          ),
          AsyncError(:final error) => CatalogError(
            error: error,
            onRetry: retrySync,
          ),
          _ => const CatalogEmpty(),
        },
        AsyncData(:final value) => Column(
          children: [
            const CatalogFiltersBar(),
            // Quedaron páginas guardadas pero la descarga se cortó: se sigue
            // mostrando lo que hay y se ofrece retomarla.
            if (sync case AsyncError(:final error, isLoading: false))
              CatalogSyncErrorBanner(
                error: error,
                onRetry: retrySync,
                isIncomplete: isIncomplete,
              ),
            Expanded(
              child: _CatalogBody(
                fullCatalog: value,
                // El aviso de error ya dice que el catálogo está incompleto.
                showPartialNotice: sync is! AsyncError || sync.isLoading,
              ),
            ),
          ],
        ),
        AsyncError(:final error, isLoading: false) => CatalogError(
          error: error,
          onRetry: () => ref.invalidate(catalogProvider),
        ),
        _ => const CatalogLoading(),
      },
    );
  }
}

/// Elige entre el catálogo completo y el filtrado, y pinta el aviso de
/// catálogo parcial (RF-FIL-05 · PA-05) en cuanto hay búsqueda, filtros u
/// otro orden: con el catálogo a medias pueden faltar resultados, y el
/// primero de un orden (por ejemplo el mayor total base) puede no estar
/// descargado todavía.
class _CatalogBody extends ConsumerWidget {
  const _CatalogBody({
    required this.fullCatalog,
    required this.showPartialNotice,
  });

  final List<Pokemon> fullCatalog;

  /// `false` si otro aviso (el de error de descarga) ya lo cuenta.
  final bool showPartialNotice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(catalogQueryProvider).value ?? CatalogQuery.initial;
    if (query == CatalogQuery.initial) {
      return _CatalogList(pokemon: fullCatalog);
    }

    final filtered = ref.watch(filteredCatalogProvider);
    final completeness = ref.watch(catalogCompletenessProvider).value;
    final partial = completeness != null && !completeness.isComplete;

    final Widget list = switch (filtered) {
      // Mientras llega la consulta nueva se mantiene la lista anterior.
      AsyncValue(:final value?) when value.isNotEmpty => _CatalogList(
        pokemon: value,
      ),
      AsyncValue(value: final value?) when value.isEmpty => _NoResults(
        partial: partial,
      ),
      AsyncError(:final error) => CatalogError(
        error: error,
        onRetry: () => ref.invalidate(filteredCatalogProvider),
      ),
      _ => const CatalogLoading(),
    };

    return Column(
      children: [
        if (partial && showPartialNotice)
          _PartialCatalogNotice(
            missing: completeness.missingCount,
            filtering: query.hasFilters,
          ),
        Expanded(child: list),
      ],
    );
  }
}

class _CatalogList extends ConsumerWidget {
  const _CatalogList({required this.pokemon});

  final List<Pokemon> pokemon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Un solo conjunto de ids para todas las estrellas, no una consulta por
    // fila (RF-FAV-01).
    final favorites = ref.watch(favoriteIdsProvider).value ?? const <int>{};

    // RNF-REN-01: ListView.builder solo construye las filas visibles, y con
    // `itemExtent` fijo no tiene que medir cada una al hacer scroll (salvo
    // con letra grande, donde cada fila mide lo que necesita).
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: pokemon.length,
      itemExtent: PokemonTile.extentFor(context),
      itemBuilder: (context, index) {
        final p = pokemon[index];
        return PokemonTile(
          pokemon: p,
          isFavorite: favorites.contains(p.id),
          onTap: () => context.push(PokemonRoutes.detail(p.id)),
          onToggleFavorite: () => unawaited(
            toggleFavorite(context, ref, pokemonId: p.id, name: p.name),
          ),
        );
      },
    );
  }
}

class _NoResults extends ConsumerWidget {
  const _NoResults({required this.partial});

  final bool partial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text('Sin resultados', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              partial
                  ? 'Ningún Pokémon guardado coincide. El catálogo aún se está descargando, así que puede aparecer más tarde.'
                  : 'Ningún Pokémon coincide con la búsqueda y los filtros.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => unawaited(
                ref.read(catalogQueryProvider.notifier).clearFilters(),
              ),
              icon: const Icon(Icons.filter_alt_off),
              label: const Text('Limpiar filtros'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PartialCatalogNotice extends StatelessWidget {
  const _PartialCatalogNotice({required this.missing, required this.filtering});

  final int? missing;

  /// Con búsqueda o filtros pueden faltar resultados; solo con otro orden,
  /// lo que falta es parte de la lista ordenada.
  final bool filtering;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final count = missing;
    return Material(
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: colors.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${count == null || count == 0 ? 'El catálogo aún se está descargando' : 'Faltan $count Pokémon por descargar'}: '
                '${filtering ? 'puede que falten resultados.' : 'el orden solo incluye los ya guardados.'}',
                style: TextStyle(color: colors.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
