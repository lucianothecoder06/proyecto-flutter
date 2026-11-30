import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Abre la hoja de compartir del sistema con un texto (RF-DET-10).
///
/// Es un provider para que las pruebas lo sustituyan: en una prueba de
/// widget no hay plataforma que abra la hoja.
final shareTextProvider = Provider<Future<void> Function(String text)>(
  (ref) =>
      (text) => SharePlus.instance.share(ShareParams(text: text)),
);

/// Lo que se manda a la hoja de compartir con la Pokémon Card (RF-COM-01).
typedef SharedImage = ({
  Uint8List png,
  String fileName,
  String text,
  Rect? origin,
});

/// Abre la hoja de compartir con una imagen PNG (RF-COM-01). `share_plus`
/// la guarda en un archivo temporal; [SharedImage.origin] es el botón que
/// la abrió, que el iPad necesita para colocar la hoja.
final shareImageProvider = Provider<Future<void> Function(SharedImage image)>(
  (ref) =>
      (image) => SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              image.png,
              mimeType: 'image/png',
              name: image.fileName,
            ),
          ],
          fileNameOverrides: [image.fileName],
          text: image.text,
          sharePositionOrigin: image.origin,
        ),
      ),
);
