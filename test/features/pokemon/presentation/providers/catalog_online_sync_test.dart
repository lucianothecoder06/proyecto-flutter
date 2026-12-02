import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/connectivity/connectivity_providers.dart';
import 'package:pokedex/core/connectivity/connectivity_status.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/presentation/providers/catalog_provider.dart';

import '../catalog_page_test.dart';

void main() {
  group('catalogSyncProvider decide por conexión (P-02 · OF-05)', () {
    late FakePokemonRepository repository;

    ProviderContainer containerWith(ConnectivityStatus status) {
      repository = FakePokemonRepository();
      return ProviderContainer(
        overrides: [
          pokemonRepositoryProvider.overrideWithValue(repository),
          connectivityStatusProvider.overrideWithValue(AsyncData(status)),
        ],
      );
    }

    /// Arranca el provider y deja correr su chequeo. El fake no termina la
    /// pasada, así que no se espera el resultado.
    Future<void> startup(ProviderContainer container) async {
      // Deja que llegue el estado de conexión antes de arrancar la sincronización.
      container.read(connectivityStatusProvider);
      for (
        var i = 0;
        i < 20 && !container.read(connectivityStatusProvider).hasValue;
        i++
      ) {
        await Future<void>.delayed(Duration.zero);
      }
      container.read(catalogSyncProvider);
      await Future<void>.delayed(Duration.zero);
    }

    test('con red consulta la API aunque la base esté al día', () async {
      final container = containerWith(ConnectivityStatus.online);
      addTearDown(container.dispose);
      addTearDown(repository.controller.close);
      await startup(container);
      expect(repository.syncCalls, 1);
    });

    test('sin red no hace peticiones y usa la base local', () async {
      final container = containerWith(ConnectivityStatus.offline);
      addTearDown(container.dispose);
      addTearDown(repository.controller.close);
      await startup(container);
      expect(repository.syncCalls, 0);
    });

    test('con la API caída no hace peticiones automáticas', () async {
      final container = containerWith(ConnectivityStatus.serviceUnavailable);
      addTearDown(container.dispose);
      addTearDown(repository.controller.close);
      await startup(container);
      expect(repository.syncCalls, 0);
    });
  });
}
