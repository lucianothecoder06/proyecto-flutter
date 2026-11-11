import 'package:flutter/material.dart';

/// Contenedor común de todas las pantallas del [ShellRoute].
///
/// Pinta el indicador global (IND-01) encima del contenido de la ruta
/// activa, así no se reconstruye ni desaparece al navegar. El indicador se
/// recibe por parámetro para que `core/` no dependa de ninguna feature.
class AppShell extends StatelessWidget {
  const AppShell({required this.indicator, required this.child, super.key});

  final Widget indicator;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
