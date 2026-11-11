import 'package:flutter/painting.dart';

/// Límites de la caché de imágenes decodificadas (RNF-REN-03 · RNF-REN-04).
///
/// Flutter guarda por defecto hasta 1000 imágenes o 100 MB. Con un catálogo
/// de más de 1300 Pokémon, hacer scroll de punta a punta llenaría esos
/// 100 MB de bitmaps que ya no se ven, y en un teléfono de gama baja eso
/// acaba en tirones del recolector o en que el sistema mate la app.
///
/// - [maximumSize]: 250 imágenes. Una pantalla muestra unas 10–15 filas,
///   así que caben varias pantallas hacia arriba y hacia abajo sin volver
///   a decodificar al regresar.
/// - [maximumSizeBytes]: 32 MB. Las miniaturas se decodifican a su tamaño
///   en pantalla (`memCacheWidth` en `PokemonSprite`), unos 50 KB cada una: las 250
///   ocupan ~12 MB y queda margen para los artworks grandes del detalle
///   (475 px, ~0,9 MB cada uno).
///
/// Solo limita la caché en memoria. La caché en disco de los sprites la
/// lleva `cached_network_image` (`PokemonSprite`).
abstract final class ImageCacheConfig {
  static const maximumSize = 250;
  static const maximumSizeBytes = 32 * 1024 * 1024;

  /// Aplica los límites a [cache], o a la caché global si no se pasa.
  /// Se llama una vez en `main`, después de `ensureInitialized`.
  static void apply([ImageCache? cache]) {
    (cache ?? PaintingBinding.instance.imageCache)
      ..maximumSize = maximumSize
      ..maximumSizeBytes = maximumSizeBytes;
  }
}
