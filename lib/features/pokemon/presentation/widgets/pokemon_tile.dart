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

  /// Alto fijo de cada fila; [CatalogPage] lo pasa como `itemExtent`.
  static const height = 72.0;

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
