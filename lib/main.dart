import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';

void main() {
  // La base local resuelve su ruta con un plugin, que necesita el binding
  // antes de que la sincronización la abra.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    UncontrolledProviderScope(
      container: createAppContainer(),
      child: const PokedexApp(),
    ),
  );
}
