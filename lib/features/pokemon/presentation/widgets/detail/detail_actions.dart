import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/pokemon_detail.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/share_provider.dart';
import '../favorite_actions.dart';
import '../type_style.dart';
import 'detail_labels.dart';

/// Estrella de favorito de la ficha (RF-DET-10). Al marcarla da un salto y
/// cambia de icono con un fundido; al quitarla solo hace el fundido.
class AnimatedFavoriteButton extends ConsumerStatefulWidget {
  const AnimatedFavoriteButton({
    required this.pokemonId,
    required this.name,
    super.key,
  });

  final int pokemonId;
  final String name;

  @override
  ConsumerState<AnimatedFavoriteButton> createState() =>
      _AnimatedFavoriteButtonState();
}

class _AnimatedFavoriteButtonState extends ConsumerState<AnimatedFavoriteButton>
    with SingleTickerProviderStateMixin {
  late final _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );

  /// 1 → 1,35 → 1: un salto corto, sin rebote largo.
  late final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.35), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.35, end: 1), weight: 60),
  ]).animate(CurvedAnimation(parent: _bounce, curve: Curves.easeOut));

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // El salto se lanza cuando la base confirma el cambio, no al tocar: si
    // guardar falla, la estrella no finge haberse marcado.
    ref.listen(isFavoriteProvider(widget.pokemonId), (previous, next) {
      if (previous?.value == false && next.value == true) {
        unawaited(_bounce.forward(from: 0));
      }
    });
    final isFavorite =
        ref.watch(isFavoriteProvider(widget.pokemonId)).value ?? false;

    return IconButton(
      tooltip: isFavorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
      onPressed: () => unawaited(
        toggleFavorite(
          context,
          ref,
          pokemonId: widget.pokemonId,
          name: widget.name,
        ),
      ),
      icon: ScaleTransition(
        scale: _scale,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          child: Icon(
            isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
            key: ValueKey(isFavorite),
            color: isFavorite ? const Color(0xFFF2B01E) : null,
          ),
        ),
      ),
    );
  }
}

/// Botón para compartir la ficha como texto (RF-DET-10).
class ShareDetailButton extends ConsumerWidget {
  const ShareDetailButton({required this.detail, super.key});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: 'Compartir',
    icon: const Icon(Icons.share_outlined),
    onPressed: () => unawaited(ref.read(shareTextProvider)(shareText(detail))),
  );

  /// «Bulbasaur #0001 · Planta / Veneno», y lo que haya de la ficha: total
  /// base, región y el enlace a su imagen oficial.
  static String shareText(PokemonDetail detail) {
    final p = detail.pokemon;
    final types = p.types.map(TypeStyle.spanishName).join(' / ');
    final region = generationRegions[p.generationId];
    return [
      '${displayPokemonName(p.name)} ${dexLabel(p.dexNumber)} · $types',
      if (detail.baseStatTotal case final total?) 'Total base: $total',
      if (region != null) 'Región: $region',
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
    final generation = detail.pokemon.generationId;
    final region = generationRegions[generation];
    final games = gamesOf(detail.moves);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          region == null
              ? 'Generación ${generationLabels[generation] ?? generation}'
              : 'Debutó en $region · '
                    'Generación ${generationLabels[generation] ?? generation}',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        if (games.isEmpty)
          Text(
            'Sin juegos registrados.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          )
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final g in games)
                Chip(
                  label: Text(versionGroupName(g)),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
      ],
    );
  }
}
