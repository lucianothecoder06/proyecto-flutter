import 'package:flutter/material.dart';

import '../../../../../l10n/l10n.dart';
import '../../../domain/entities/pokemon_detail.dart';
import '../motion.dart';
import '../pokemon_sprite.dart';
import '../type_style.dart';

/// Cabecera de la ficha (RF-DET-01): imagen, número, nombre y tipos.
///
/// La imagen es el artwork oficial y, si falta o no carga, el sprite. Con
/// [shiny] se usan las versiones shiny con el mismo respaldo (RF-DET-09); el
/// interruptor solo aparece si el Pokémon tiene alguna.
///
/// La imagen es el destino de la animación Hero que sale de la fila del
/// catálogo (RF-COM-02).
class DetailHeader extends StatelessWidget {
  const DetailHeader({
    required this.detail,
    required this.accent,
    required this.shiny,
    required this.onShinyChanged,
    this.formImageUrl,
    super.key,
  });

  final PokemonDetail detail;
  final Color accent;
  final bool shiny;
  final ValueChanged<bool> onShinyChanged;

  /// Imagen de la forma elegida en el selector (RF-DET-08); nula para la del
  /// Pokémon. No aplica a la vista shiny, que sigue la del Pokémon.
  final String? formImageUrl;

  /// `true` si hay alguna imagen shiny que mostrar.
  static bool hasShiny(PokemonDetail d) =>
      (d.shinyArtworkUrl ?? d.shinySpriteUrl) != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final pokemon = detail.pokemon;
    final name = displayPokemonName(pokemon.name);
    final showShiny = shiny && hasShiny(detail);
    final (primary, fallback) = showShiny
        ? (detail.shinyArtworkUrl, detail.shinySpriteUrl)
        : (formImageUrl ?? pokemon.artworkUrl, pokemon.spriteUrl);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.28),
            accent.withValues(alpha: 0.04),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Hero(
                  tag: pokemonHeroTag(pokemon.id),
                  child: AnimatedSwitcher(
                    duration: Motion.of(
                      context,
                      const Duration(milliseconds: 250),
                    ),
                    child: Semantics(
                      key: ValueKey(showShiny),
                      image: true,
                      label: showShiny
                          ? l10n.shinyImageOf(name)
                          : l10n.imageOf(name),
                      excludeSemantics: true,
                      child: PokemonSprite(
                        url: primary ?? fallback,
                        fallbackUrl: fallback,
                        size: 200,
                      ),
                    ),
                  ),
                ),
                if (hasShiny(detail))
                  Positioned(
                    right: 0,
                    top: 0,
                    child: IconButton.filledTonal(
                      isSelected: showShiny,
                      tooltip: showShiny ? l10n.showNormal : l10n.showShiny,
                      icon: const Icon(Icons.auto_awesome_outlined),
                      selectedIcon: const Icon(Icons.auto_awesome),
                      onPressed: () => onShinyChanged(!showShiny),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              dexLabel(pokemon.dexNumber),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [for (final t in pokemon.types) TypeBadge(type: t)],
            ),
          ],
        ),
      ),
    );
  }
}
