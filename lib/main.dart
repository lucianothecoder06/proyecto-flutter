import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'core/connectivity/connectivity_providers.dart';
import 'core/performance/image_cache_config.dart';
import 'core/settings/app_settings.dart';
import 'features/pokemon/data/pokemon_providers.dart';
import 'features/pokemon/presentation/providers/catalog_integrity_watcher.dart';

Future<void> main() async {
  // La base local resuelve su ruta con un plugin, que necesita el binding
  // antes de que la sincronización la abra.
  WidgetsFlutterBinding.ensureInitialized();
  ImageCacheConfig.apply();
  // Tema e idioma (RF-COM-05 · RF-COM-06) se leen antes del primer cuadro:
  // así la app no arranca en claro para pasar a oscuro un instante después.
  final preferences = await SharedPreferences.getInstance();
  final container = createAppContainer(
    overrides: [
      // IND-02: el monitor de `core/` usa el health check del repositorio.
      serviceHealthCheckProvider.overrideWith(
        (ref) => ref.watch(pokemonRepositoryProvider).isServiceAvailable,
      ),
      appSettingsStoreProvider.overrideWithValue(
        SharedPreferencesAppSettingsStore(preferences),
      ),
    ],
  );
  // OF-19 · OF-20: revisa el catálogo al iniciar, al reconectar y cada 15 min.
  // Va aquí y no en `createAppContainer` para que las pruebas no abran
  // temporizadores.
  container.read(catalogIntegrityWatcherProvider);
  runApp(
    UncontrolledProviderScope(container: container, child: const PokedexApp()),
  );
}
