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
