import 'package:flutter/material.dart';

import '../../domain/entities/pokemon.dart';
import 'pokemon_sprite.dart';

/// Una fila del catálogo: sprite, número, nombre y tipos.
class PokemonTile extends StatelessWidget {
  const PokemonTile({required this.pokemon, super.key});

  /// Alto fijo de cada fila; [CatalogPage] lo pasa como `itemExtent`.
  static const height = 72.0;

  final Pokemon pokemon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: PokemonSprite(url: pokemon.spriteUrl),
      title: Text(_capitalize(pokemon.name)),
      subtitle: Text(pokemon.types.map((t) => _capitalize(t.name)).join(' · ')),
      trailing: Text(
        '#${pokemon.dexNumber.toString().padLeft(4, '0')}',
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.outline,
        ),
      ),
    );
  }

  static String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}
