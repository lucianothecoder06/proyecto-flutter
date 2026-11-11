import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/pokemon_repository_impl.dart';
import 'package:pokedex/features/pokemon/data/sync/sync_coordinator.dart';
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
      remote: remote,
      sync: SyncCoordinator(database: db, remote: remote),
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
