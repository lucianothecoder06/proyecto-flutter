import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../connectivity/connectivity_providers.dart';
import '../network/simulated_outage.dart';

/// Ruta de la pantalla de ajustes.
const ajustesRoute = '/ajustes';

/// Ajustes de la app. Hoy solo tiene la sección de depuración, que sirve para
/// probar los estados del indicador (PA-08) sin cortar la red del equipo.
class AjustesPage extends ConsumerWidget {
  const AjustesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outage = ref.watch(simulatedApiOutageProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Depuración',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          SwitchListTile(
            title: const Text('Simular API caída'),
            subtitle: const Text(
              'Hace que toda petición a PokeAPI falle, sin tocar la red. '
              'El indicador pasa a «Servicio no disponible».',
            ),
            value: outage,
            onChanged: (down) {
              ref.read(simulatedApiOutageProvider.notifier).setDown(down: down);
              // Sin esto el indicador tardaría hasta 30 s en enterarse.
              unawaited(ref.read(connectivityMonitorProvider).refresh());
            },
          ),
        ],
      ),
    );
  }
}
