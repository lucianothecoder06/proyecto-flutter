import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Sprite de un Pokémon descargado una sola vez y guardado en disco con
/// `cached_network_image`: al volver a la lista, o sin red, sale del caché.
///
/// Si el Pokémon no tiene imagen (PS-08), mientras se descarga o si la
/// descarga falla, se pinta [PokemonSilhouette] en su lugar.
class PokemonSprite extends StatelessWidget {
  const PokemonSprite({
    required this.url,
    this.size = 56,
    this.cacheManager,
    super.key,
  });

  final String? url;
  final double size;

  /// Solo para pruebas; en la app se usa el caché por defecto.
  final BaseCacheManager? cacheManager;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final silhouette = PokemonSilhouette(size: size);
    if (url == null || url.isEmpty) return silhouette;

    // Decodifica al tamaño en pantalla, no al original (RNF-REN-01).
    final decodeSize = (size * MediaQuery.devicePixelRatioOf(context)).round();

    return CachedNetworkImage(
      imageUrl: url,
      cacheManager: cacheManager,
      width: size,
      height: size,
      fit: BoxFit.contain,
      memCacheWidth: decodeSize,
      placeholder: (_, _) => silhouette,
      errorWidget: (_, _, _) => silhouette,
      fadeInDuration: const Duration(milliseconds: 150),
    );
  }
}

/// Silueta de respaldo para un Pokémon sin imagen: una Poké Ball apagada
/// sobre un círculo, del mismo tamaño que el sprite para que la fila no
/// salte cuando llega la imagen.
class PokemonSilhouette extends StatelessWidget {
  const PokemonSilhouette({this.size = 56, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Sin imagen',
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.catching_pokemon,
            size: size * 0.6,
            color: colors.outlineVariant,
          ),
        ),
      ),
    );
  }
}
