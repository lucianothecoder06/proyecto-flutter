import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/settings/ajustes_page.dart';
import '../../../../core/connectivity/connectivity_providers.dart';
import '../../../../core/connectivity/connectivity_status.dart';
import '../../../../l10n/l10n.dart';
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
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DataStatusIcon(),
            const SizedBox(width: 4),
            Flexible(
              child: Semantics(
                header: true,
                child: Text(l10n.appTitle, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.favorites,
            icon: const Icon(Icons.star_rounded),
            onPressed: () => context.push(PokemonRoutes.favorites),
          ),
          IconButton(
            tooltip: l10n.trivia,
            icon: const Icon(Icons.quiz_outlined),
            onPressed: () => context.push(PokemonRoutes.trivia),
          ),
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(ajustesRoute),
          ),
        ],
      ),
      body: switch (catalog) {
        AsyncData(:final value) when value.isEmpty => switch (sync) {
          // Al reintentar, Riverpod conserva el error anterior mientras
          // recarga; la recarga manda para que el error no se quede pegado.
          AsyncValue(isLoading: true) => CatalogLoading(
            message: l10n.catalogDownloading,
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
        Expanded(
          // Jalar hacia abajo desde la lista actualiza el catálogo (PS-04 ·
          // PA-08), como en Instagram.
          child: RefreshIndicator(
            onRefresh: () => _pullToRefresh(context, ref),
            child: list,
          ),
        ),
      ],
    );
  }
}

/// Pide una actualización del catálogo. Sin conexión no hace petición y avisa.
/// Con conexión fuerza la pasada aunque los datos estén vigentes; si la API
/// no responde, el indicador muestra el estado y los datos locales se quedan.
Future<void> _pullToRefresh(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  if (ref.read(connectivityStatusProvider).value != ConnectivityStatus.online) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.catalogRefreshOffline)));
    return;
  }
  ref.read(catalogForceRefreshProvider.notifier).request();
  ref.invalidate(catalogSyncProvider);
  try {
    await ref.read(catalogSyncProvider.future);
  } catch (error) {
    if (context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(error))));
    }
  } finally {
    ref.read(catalogForceRefreshProvider.notifier).consume();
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
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.search_off,
                size: 64,
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.noResultsTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              partial ? l10n.noResultsPartial : l10n.noResults,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => unawaited(
                ref.read(catalogQueryProvider.notifier).clearFilters(),
              ),
              icon: const Icon(Icons.filter_alt_off),
              label: Text(l10n.clearFilters),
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
    final l10n = context.l10n;
    final count = missing;
    final text = count == null || count == 0
        ? (filtering
              ? l10n.partialDownloadingFiltering
              : l10n.partialDownloadingSorting)
        : (filtering
              ? l10n.partialMissingFiltering(count)
              : l10n.partialMissingSorting(count));
    return Material(
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.info_outline,
                color: colors.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: colors.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
