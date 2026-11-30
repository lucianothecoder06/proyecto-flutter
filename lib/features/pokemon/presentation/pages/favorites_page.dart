import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../pokemon_routes.dart';
import '../providers/favorites_provider.dart';
import '../widgets/catalog_states.dart';
import '../widgets/data_status_indicator.dart';
import '../widgets/favorite_actions.dart';
import '../widgets/pokemon_tile.dart';

/// Favoritos del usuario en el orden en que los agregó (RF-FAV-04).
///
/// Son solo locales: se ven igual sin conexión y la sincronización del
/// catálogo nunca los borra.
class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.favorites),
        actions: const [DataStatusIcon()],
      ),
      body: switch (favorites) {
        AsyncData(:final value) when value.isEmpty => const _EmptyFavorites(),
        AsyncData(:final value) => ListView.builder(
          itemCount: value.length,
          itemExtent: PokemonTile.extentFor(context),
          itemBuilder: (context, index) {
            final p = value[index];
            return PokemonTile(
              pokemon: p,
              isFavorite: true,
              onTap: () => context.push(PokemonRoutes.detail(p.id)),
              onToggleFavorite: () => unawaited(
                toggleFavorite(context, ref, pokemonId: p.id, name: p.name),
              ),
            );
          },
        ),
        AsyncError(:final error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(failureMessage(error, l10n), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(favoritesProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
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
                Icons.star_outline_rounded,
                size: 64,
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.favoritesEmptyTitle,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.favoritesEmptyMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
