import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'core/connectivity/connectivity_providers.dart';
import 'core/performance/image_cache_config.dart';
import 'features/pokemon/data/pokemon_providers.dart';

void main() {
  // La base local resuelve su ruta con un plugin, que necesita el binding
  // antes de que la sincronización la abra.
  WidgetsFlutterBinding.ensureInitialized();
  ImageCacheConfig.apply();
  runApp(
    UncontrolledProviderScope(
      container: createAppContainer(
        overrides: [
          // IND-02: el monitor de `core/` usa el health check del repositorio.
          serviceHealthCheckProvider.overrideWith(
            (ref) => ref.watch(pokemonRepositoryProvider).isServiceAvailable,
          ),
        ],
      ),
      child: const PokedexApp(),
    ),
  );
}
