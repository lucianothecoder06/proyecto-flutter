import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/pokemon.dart';
import 'favorite_star.dart';
import 'motion.dart';
import 'pokemon_sprite.dart';
import 'type_style.dart';

/// Una fila del catálogo: sprite, nombre, tipos, número y, si se pasa
/// [onToggleFavorite], la estrella de favorito (RF-FAV-01).
///
/// El sprite es el origen de la animación Hero hacia la ficha (RF-COM-02).
/// Para el lector de pantalla la fila se lee de una vez («Bulbasaur, número
/// 1, tipo Planta y Veneno») y la estrella queda como botón aparte con su
/// propia etiqueta (RNF-ACC).
class PokemonTile extends StatelessWidget {
  const PokemonTile({
    required this.pokemon,
    this.isFavorite = false,
    this.onToggleFavorite,
    this.onTap,
    super.key,
  });

  /// Alto fijo de cada fila con el tamaño de letra normal.
  static const height = 72.0;

  /// Alto para el `itemExtent` de las listas (RNF-REN-01). Con la letra más
  /// grande que la normal (accesibilidad) devuelve `null`: el nombre y los
  /// tipos ya no caben en [height] y, forzado, cada fila pisaba la siguiente.
  static double? extentFor(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) > 1 ? null : height;

  final Pokemon pokemon;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final name = displayPokemonName(pokemon.name);
    final types = pokemon.types
        .map((t) => TypeStyle.localizedName(t, l10n))
        .join(l10n.typesJoiner);
    return ListTile(
      onTap: onTap,
      leading: ExcludeSemantics(
        child: Hero(
          tag: pokemonHeroTag(pokemon.id),
          child: PokemonSprite(url: pokemon.spriteUrl),
        ),
      ),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        semanticsLabel: l10n.tileSemantics(name, pokemon.dexNumber, types),
      ),
      subtitle: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 4,
            runSpacing: 2,
            children: [
              for (final type in pokemon.types)
                TypeBadge(type: type, dense: true),
            ],
          ),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Text(
              dexLabel(pokemon.dexNumber),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (onToggleFavorite != null)
            IconButton(
              onPressed: onToggleFavorite,
              tooltip: isFavorite
                  ? l10n.removeNamedFromFavorites(name)
                  : l10n.addNamedToFavorites(name),
              icon: FavoriteStarIcon(
                isFavorite: isFavorite,
                emptyColor: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
