import 'package:flutter/material.dart';

/// Contenedor común de todas las pantallas del [ShellRoute].
///
/// Aquí vivirá el indicador IND-01: se coloca encima del contenido de la ruta
/// activa para que no se reconstruya ni desaparezca al navegar.
class AppShell extends StatelessWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // TODO(IND-01): sustituir por el widget del indicador.
        const SizedBox.shrink(),
        Expanded(child: child),
      ],
    );
  }
}
