import 'package:flutter/material.dart';

import '../../domain/entities/pokemon.dart';
import 'pokemon_sprite.dart';
import 'type_style.dart';

/// Una fila del catálogo: sprite, nombre, tipos, número y, si se pasa
/// [onToggleFavorite], la estrella de favorito (RF-FAV-01).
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
    final name = displayPokemonName(pokemon.name);
    return ListTile(
      onTap: onTap,
      leading: PokemonSprite(url: pokemon.spriteUrl),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Wrap(
          spacing: 4,
          children: [
            for (final type in pokemon.types)
              TypeBadge(type: type, dense: true),
          ],
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            dexLabel(pokemon.dexNumber),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.outline,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (onToggleFavorite != null)
            IconButton(
              onPressed: onToggleFavorite,
              tooltip: isFavorite
                  ? 'Quitar $name de favoritos'
                  : 'Agregar $name a favoritos',
              icon: Icon(
                isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                color: isFavorite
                    ? const Color(0xFFF2B01E)
                    : theme.colorScheme.outline,
              ),
            ),
        ],
      ),
    );
  }
}
