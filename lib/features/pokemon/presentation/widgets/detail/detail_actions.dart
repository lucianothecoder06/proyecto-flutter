import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../l10n/l10n.dart';
import '../../../domain/entities/pokemon_detail.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/share_provider.dart';
import '../favorite_actions.dart';
import '../favorite_star.dart';
import '../type_style.dart';
import 'detail_labels.dart';

/// Estrella de favorito de la ficha (RF-DET-10). Al marcarla da un salto y
/// cambia de icono con un fundido; al quitarla solo hace el fundido
/// (RF-COM-03, ver [FavoriteStarIcon]).
class AnimatedFavoriteButton extends ConsumerWidget {
  const AnimatedFavoriteButton({
    required this.pokemonId,
    required this.name,
    super.key,
  });

  final int pokemonId;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isFavorite = ref.watch(isFavoriteProvider(pokemonId)).value ?? false;

    return IconButton(
      tooltip: isFavorite ? l10n.removeFromFavorites : l10n.addToFavorites,
      onPressed: () => unawaited(
        toggleFavorite(context, ref, pokemonId: pokemonId, name: name),
      ),
      icon: FavoriteStarIcon(isFavorite: isFavorite),
    );
  }
}

/// Botón para compartir la ficha como texto (RF-DET-10).
class ShareDetailButton extends ConsumerWidget {
  const ShareDetailButton({required this.detail, super.key});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: context.l10n.share,
    icon: const Icon(Icons.share_outlined),
    onPressed: () =>
        unawaited(ref.read(shareTextProvider)(shareText(detail, context.l10n))),
  );

  /// «Bulbasaur #0001 · Planta / Veneno», y lo que haya de la ficha: total
  /// base, región y el enlace a su imagen oficial. Sin [l10n], en español.
  static String shareText(PokemonDetail detail, [AppLocalizations? l10n]) {
    final l = l10n ?? spanishStrings;
    final p = detail.pokemon;
    final types = p.types.map((t) => TypeStyle.localizedName(t, l)).join(' / ');
    final region = regionName(p.generationId, l);
    return [
      '${displayPokemonName(p.name)} ${dexLabel(p.dexNumber)} · $types',
      if (detail.baseStatTotal case final total?) l.shareBaseTotal(total),
      if (region != null) l.shareRegion(region),
      ?(p.artworkUrl ?? p.spriteUrl),
    ].join('\n');
  }
}

/// Región de origen y juegos en que aparece (RF-DET-10).
///
/// Los juegos salen de los movimientos guardados: PokeAPI da cada movimiento
/// por grupo de versiones, así que un grupo con movimientos es un juego en el
/// que el Pokémon está.
class RegionsAndGamesView extends StatelessWidget {
  const RegionsAndGamesView({required this.detail, super.key});

  final PokemonDetail detail;

  /// Grupos de versiones distintos de [moves], por fecha de salida.
  static List<String> gamesOf(List<PokemonMove> moves) {
    final groups = <String, int>{
      for (final m in moves) m.versionGroup: m.versionGroupId,
    };
    return groups.keys.toList()..sort(
      (a, b) => versionGroupReleaseRank(
        a,
        groups[a]!,
      ).compareTo(versionGroupReleaseRank(b, groups[b]!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final generation = detail.pokemon.generationId;
    final region = regionName(generation, l10n);
    final label = generationLabels[generation] ?? '$generation';
    final games = gamesOf(detail.moves);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          region == null
              ? l10n.generationLong(label)
              : l10n.debutedIn(region, label),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        if (games.isEmpty)
          Text(
            l10n.noGames,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final g in games)
                Chip(
                  label: Text(versionGroupName(g, l10n)),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
      ],
    );
  }
}
