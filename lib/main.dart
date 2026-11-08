import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/connectivity/connectivity_providers.dart';
import 'core/performance/image_cache_config.dart';
import 'features/pokemon/data/pokemon_providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ImageCacheConfig.apply();
  runApp(
    ProviderScope(
      overrides: [
        // IND-02: el monitor de `core/` usa el health check del repositorio.
        serviceHealthCheckProvider.overrideWith(
          (ref) => ref.watch(pokemonRepositoryProvider).isServiceAvailable,
        ),
      ],
      child: const PokedexApp(),
    ),
  );
}
