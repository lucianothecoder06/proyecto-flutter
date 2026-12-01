import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/sync_status.dart';
import 'package:pokedex/features/pokemon/presentation/providers/catalog_provider.dart';

import '../catalog_page_test.dart';

void main() {
  group('isCatalogStale (PS-03)', () {
    final now = DateTime(2026, 12, 1, 12);

    test('nunca sincronizado está vencido', () {
      expect(isCatalogStale(SyncStatus.never, now), isTrue);
    });

    test('una pasada de hace 23 horas sigue vigente', () {
      final status = SyncStatus(
        lastCompletedAt: now.subtract(const Duration(hours: 23)),
      );
      expect(isCatalogStale(status, now), isFalse);
    });

    test('una pasada de hace 25 horas está vencida', () {
      final status = SyncStatus(
        lastCompletedAt: now.subtract(const Duration(hours: 25)),
      );
      expect(isCatalogStale(status, now), isTrue);
    });

    test('una sincronización incompleta está vencida aunque tenga fecha', () {
      final status = SyncStatus(lastCompletedAt: now, isIncomplete: true);
      expect(isCatalogStale(status, now), isTrue);
    });
  });

  group('catalogSyncProvider (PS-03 · PS-04)', () {
    late FakePokemonRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = FakePokemonRepository();
      container = ProviderContainer(
        overrides: [pokemonRepositoryProvider.overrideWithValue(repository)],
      );
    });

    tearDown(() {
      container.dispose();
      repository.controller.close();
    });

    /// Arranca el provider y deja que corra su chequeo de vigencia. No se
    /// espera la pasada: el fake no termina hasta que la prueba lo decida.
    Future<void> startup() async {
      container.read(catalogSyncProvider);
      await Future<void>.delayed(Duration.zero);
    }

    test('con datos vigentes no sincroniza al abrir la app', () async {
      repository.currentStatus = SyncStatus(
        lastCompletedAt: DateTime.now(),
        savedCount: 1351,
        totalCount: 1351,
      );
      await startup();
      expect(repository.syncCalls, 0);
    });

    test('con datos vencidos sincroniza al abrir la app', () async {
      repository.currentStatus = SyncStatus(
        lastCompletedAt: DateTime.now().subtract(const Duration(days: 2)),
        savedCount: 1351,
        totalCount: 1351,
      );
      await startup();
      expect(repository.syncCalls, 1);
    });

    test(
      '«jalar para actualizar» fuerza la pasada aunque esté vigente',
      () async {
        repository.currentStatus = SyncStatus(
          lastCompletedAt: DateTime.now(),
          savedCount: 1351,
          totalCount: 1351,
        );
        await startup();
        expect(repository.syncCalls, 0);

        container.read(catalogForceRefreshProvider.notifier).request();
        container.invalidate(catalogSyncProvider);
        container.read(catalogSyncProvider);
        await Future<void>.delayed(Duration.zero);

        expect(repository.syncCalls, 1);
      },
    );
  });
}
