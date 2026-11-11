import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/pokemon_repository_impl.dart';
import 'package:pokedex/features/pokemon/data/sync/retry_policy.dart';
import 'package:pokedex/features/pokemon/data/sync/sync_coordinator.dart';

import 'dart:async';

import 'package:pokedex/features/pokemon/domain/entities/catalog_completeness.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/sync_status.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';

import 'sync/sync_coordinator_test.dart' show FakeRemote;

void main() {
  late AppDatabase db;
  late FakeRemote remote;
  late PokemonRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    remote = FakeRemote(150);
    repository = PokemonRepositoryImpl(
      dao: db.pokemonDao,
      detailDao: db.pokemonDetailDao,
      remote: remote,
      // Sin backoff: aquí solo importa que el error llegue tal cual.
      sync: SyncCoordinator(
        database: db,
        remote: remote,
        retryPolicy: RetryPolicy.none,
      ),
    );
  });

  tearDown(() => db.close());

  test('el catálogo empieza vacío y se llena al sincronizar', () async {
    expect(await repository.watchCatalog().first, isEmpty);

    await repository.syncCatalog();

    final catalog = await repository.watchCatalog().first;
    expect(catalog, hasLength(150));
    expect(catalog.first.name, 'pokemon-1');
    expect(catalog.first.types, const [PokemonType(id: 1, name: 'normal')]);
  });

  test('watchFilteredCatalog aplica búsqueda y orden y da entidades', () async {
    await repository.syncCatalog();

    final catalog = await repository
        .watchFilteredCatalog(
          const CatalogQuery(
            searchText: 'pokemon-14',
            sortField: CatalogSortField.baseStatTotal,
            sortDirection: SortDirection.descending,
          ),
        )
        .first;

    // pokemon-14 y pokemon-140…149; el total base es 300 + id.
    expect(catalog.map((p) => p.id), [
      149,
      148,
      147,
      146,
      145,
      144,
      143,
      142,
      141,
      140,
      14,
    ]);
    expect(catalog.first.types, const [PokemonType(id: 1, name: 'normal')]);
  });

  test(
    'watchFilteredCatalog con la consulta inicial equivale a watchCatalog',
    () async {
      await repository.syncCatalog();

      expect(
        await repository.watchFilteredCatalog(CatalogQuery.initial).first,
        await repository.watchCatalog().first,
      );
    },
  );

  test('watchFilteredCatalog emite StorageFailure si falla la base', () async {
    // Sin la tabla de tipos la consulta falla dentro de Drift.
    await db.customStatement('DROP TABLE pokemon_type');

    expect(
      repository.watchFilteredCatalog(CatalogQuery.initial),
      emitsError(isA<StorageFailure>()),
    );
  });

  group('watchCatalogCompleteness (RF-FIL-05)', () {
    test('sin sincronizar: vacío, sin total y no completo', () async {
      expect(
        await repository.watchCatalogCompleteness().first,
        const CatalogCompleteness(
          storedCount: 0,
          totalCount: null,
          isComplete: false,
        ),
      );
    });

    test('tras una sincronización completa', () async {
      await repository.syncCatalog();

      final completeness = await repository.watchCatalogCompleteness().first;

      expect(
        completeness,
        const CatalogCompleteness(
          storedCount: 150,
          totalCount: 150,
          isComplete: true,
        ),
      );
      expect(completeness.missingCount, 0);
    });

    test('una sincronización cortada deja el catálogo parcial', () async {
      remote.failAt = (offset) =>
          offset == 100 ? const NetworkFailure('sin red') : null;
      await expectLater(repository.syncCatalog(), throwsA(isA<Failure>()));

      final completeness = await repository.watchCatalogCompleteness().first;

      expect(completeness.isComplete, isFalse);
      expect(completeness.storedCount, 100);
      expect(completeness.totalCount, 150);
      expect(completeness.missingCount, 50);
    });

    test('emite con cada página guardada', () async {
      final emissions = <CatalogCompleteness>[];
      final sub = repository.watchCatalogCompleteness().listen(emissions.add);

      await repository.syncCatalog();
      await pumpEventQueue();
      await sub.cancel();

      expect(emissions.first.isComplete, isFalse);
      expect(emissions.map((c) => c.storedCount), contains(100));
      expect(emissions.last.isComplete, isTrue);
    });

    test('resincronizar un catálogo completo no lo vuelve parcial', () async {
      await repository.syncCatalog();
      remote.gate = Completer<void>();

      final again = repository.syncCatalog();
      await pumpEventQueue();
      // La nueva pasada espera la primera página; completedAt conserva la
      // fecha de la pasada anterior (vigencia de IND-05).
      final meta = await db.select(db.syncMetadataEntries).getSingle();
      expect(meta.completedAt, isNotNull);
      expect(
        (await repository.watchCatalogCompleteness().first).isComplete,
        isTrue,
      );

      remote.gate!.complete();
      await again;
    });

    test('emite StorageFailure si falla la base', () async {
      await db.customStatement('DROP TABLE sync_metadata');

      expect(
        repository.watchCatalogCompleteness(),
        emitsError(isA<StorageFailure>()),
      );
    });
  });

  test('getPokemon devuelve la entidad con sus tipos', () async {
    await repository.syncCatalog();

    final pokemon = await repository.getPokemon(25);

    expect(pokemon.id, 25);
    expect(pokemon.primaryType.name, 'normal');
  });

  test('getPokemon termina con NotFoundFailure si no está guardado', () {
    expect(repository.getPokemon(9999), throwsA(isA<NotFoundFailure>()));
  });

  test('un fallo de la descarga llega como Failure del dominio', () {
    remote.failAt = (_) => const NetworkFailure('sin red');

    expect(repository.syncCatalog(), throwsA(isA<NetworkFailure>()));
  });

  test('isServiceAvailable consulta la fuente remota', () async {
    expect(await repository.isServiceAvailable(), isTrue);
  });

  group('watchSyncStatus (IND-05)', () {
    test('sin sincronizar nunca', () async {
      expect(await repository.watchSyncStatus().first, SyncStatus.never);
    });

    test('tras una pasada completa trae la fecha y el total', () async {
      await repository.syncCatalog();

      final status = await repository.watchSyncStatus().first;
      expect(status.lastCompletedAt, isNotNull);
      expect(status.savedCount, 150);
      expect(status.totalCount, 150);
      expect(status.isIncomplete, isFalse);
    });

    test('una descarga cortada queda como incompleta', () async {
      remote.failAt = (offset) =>
          offset == 100 ? const NetworkFailure('corte') : null;
      await expectLater(repository.syncCatalog(), throwsA(isA<Failure>()));

      final status = await repository.watchSyncStatus().first;
      expect(status.lastCompletedAt, isNull);
      expect(status.savedCount, 100);
      expect(status.isIncomplete, isTrue);
    });

    test(
      'una actualización cortada tras una pasada completa no es incompleta',
      () async {
        await repository.syncCatalog();
        remote.failAt = (_) => const NetworkFailure('sin red');
        await expectLater(repository.syncCatalog(), throwsA(isA<Failure>()));

        final status = await repository.watchSyncStatus().first;
        expect(status.lastCompletedAt, isNotNull);
        expect(status.isIncomplete, isFalse);
      },
    );
  });
}
