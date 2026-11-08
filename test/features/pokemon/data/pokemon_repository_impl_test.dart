import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/pokemon_repository_impl.dart';
import 'package:pokedex/features/pokemon/data/sync/retry_policy.dart';
import 'package:pokedex/features/pokemon/data/sync/sync_coordinator.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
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
}
