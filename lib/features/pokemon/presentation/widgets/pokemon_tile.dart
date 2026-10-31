import 'package:flutter/material.dart';

import '../../domain/entities/pokemon.dart';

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
      leading: SizedBox.square(
        dimension: 56,
        child: _Sprite(url: pokemon.spriteUrl),
      ),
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

/// Sprite del Pokémon o una silueta si no tiene imagen (PS-08) o falla la
/// descarga.
class _Sprite extends StatelessWidget {
  const _Sprite({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(
      Icons.catching_pokemon,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    final url = this.url;
    if (url == null) return placeholder;
    return Image.network(
      url,
      // Decodifica al tamaño en pantalla, no al original (RNF-REN-01).
      cacheWidth: 112,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
