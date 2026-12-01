import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/app/app.dart';
import 'package:pokedex/app/bootstrap.dart';
import 'package:pokedex/core/settings/app_settings.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';
import 'package:pokedex/features/pokemon/presentation/providers/catalog_provider.dart';

import '../features/pokemon/presentation/catalog_page_test.dart';

void main() {
  late FakePokemonRepository repository;
  late ProviderContainer container;
  var disposed = false;

  setUp(() {
    disposed = false;
    repository = FakePokemonRepository();
    container = createAppContainer(
      overrides: [
        pokemonRepositoryProvider.overrideWithValue(repository),
        // El entorno de pruebas está en inglés; los textos que se buscan
        // aquí son los de español.
        appSettingsStoreProvider.overrideWithValue(
          InMemoryAppSettingsStore(
            const AppSettings(language: AppLanguage.es, onboardingSeen: true),
          ),
        ),
      ],
    );
  });

  tearDown(() {
    if (!disposed) container.dispose();
    repository.controller.close();
  });

  test('lanza la sincronización al crear el contenedor (OF-03)', () async {
    // La sincronización mira primero el estado guardado (PS-03), así que
    // arranca en el siguiente turno, no en la misma llamada.
    await Future<void>.delayed(Duration.zero);
    expect(repository.syncCalls, 1);
    expect(container.read(catalogSyncProvider).isLoading, isTrue);
  });

  testWidgets('la app abre sin esperar a la descarga (PA-01)', (tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PokedexApp(),
      ),
    );
    repository.controller.add([]);
    await tester.pump();

    // La sincronización sigue sin terminar y ya hay pantalla.
    expect(find.text('Descargando el catálogo…'), findsOneWidget);
    // El catálogo observa la misma descarga: no lanza otra.
    expect(repository.syncCalls, 1);

    // Cierra el contenedor antes de que la prueba revise los temporizadores
    // (el health check periódico del indicador).
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    disposed = true;
  });

  test('un fallo de red queda en el provider, no se escapa', () async {
    repository.failSync(const NetworkFailure('sin red'));
    await Future<void>.delayed(Duration.zero);

    expect(container.read(catalogSyncProvider).error, isA<NetworkFailure>());
  });
}
