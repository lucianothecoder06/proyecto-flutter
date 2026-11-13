import 'package:flutter/material.dart';

/// Contenedor común de todas las pantallas del [ShellRoute].
///
/// Si se pasa [indicator] (el banner global IND-01), lo pinta encima del
/// contenido de la ruta activa, así no se reconstruye ni desaparece al
/// navegar. Se recibe por parámetro para que `core/` no dependa de ninguna
/// feature. Sin él, la pantalla ocupa todo el alto y el indicador va como
/// icono en la AppBar de cada pantalla.
class AppShell extends StatelessWidget {
  const AppShell({required this.child, this.indicator, super.key});

  final Widget? indicator;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final indicator = this.indicator;
    if (indicator == null) return child;
    return Column(
      children: [
        indicator,
        // El indicador ya ocupa la barra de estado; sin esto la AppBar de
        // la pantalla volvería a dejar ese hueco arriba.
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}
