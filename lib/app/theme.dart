import 'package:flutter/material.dart';

/// Temas claro y oscuro de la app (RF-COM-06), a partir del mismo rojo.
///
/// Material 3 genera los pares color/texto (`primary`/`onPrimary`,
/// `surface`/`onSurface`…) con contraste de al menos 4,5:1 (RNF-ACC); lo
/// que se pinta con colores propios (tipos, estrella) ajusta su contraste en
/// `type_style.dart` y `favoriteStarColor`.
abstract final class AppTheme {
  static const seed = Colors.red;

  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: brightness),
    // 48 dp de zona táctil aunque el control se vea más chico (RNF-ACC).
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
}
