import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/favorites_repository_impl.dart';
import 'package:pokedex/features/pokemon/data/local/favorites_dao.dart';
import 'package:pokedex/features/pokemon/data/mappers/pokemon_mapper.dart';
import 'package:pokedex/features/pokemon/data/remote/dtos/catalog_page_dto.dart';
import 'package:pokedex/features/pokemon/data/sync/sync_coordinator.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';

import 'sync/sync_coordinator_test.dart' show FakeRemote;

void main() {
  late AppDatabase db;
  late FakeRemote remote;
  late SyncCoordinator sync;
  late FavoritesRepositoryImpl repository;
  late DateTime now;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    remote = FakeRemote(150);
    sync = SyncCoordinator(database: db, remote: remote);
    now = DateTime(2026, 1, 1, 12);
    // Cada escritura avanza un minuto para que el orden no dependa de la
    // resolución de segundos con que Drift guarda las fechas.
    repository = FavoritesRepositoryImpl(
      dao: FavoritesDao(db),
      clock: () => now = now.add(const Duration(minutes: 1)),
    );
    await sync.syncCatalog();
  });

  tearDown(() => db.close());

  test('watchFavorites devuelve entidades en orden de agregado', () async {
    await repository.addFavorite(25);
    await repository.addFavorite(1);
    await repository.addFavorite(150);

    final favorites = await repository.watchFavorites().first;

    expect([for (final p in favorites) p.id], [25, 1, 150]);
    expect(favorites.first.name, 'pokemon-25');
    expect(favorites.first.primaryType.name, 'normal');
  });

  test(
    'toggle, add y remove se reflejan en ids y en watchIsFavorite',
    () async {
      expect(await repository.toggleFavorite(4), isTrue);
      await repository.addFavorite(7);
      expect(await repository.watchFavoriteIds().first, {4, 7});
      expect(await repository.watchIsFavorite(4).first, isTrue);

      expect(await repository.toggleFavorite(4), isFalse);
      await repository.removeFavorite(7);
      await repository.removeFavorite(7);

      expect(await repository.watchFavoriteIds().first, isEmpty);
      expect(await repository.watchIsFavorite(4).first, isFalse);
    },
  );

  test('marcar un Pokémon que no existe termina con NotFoundFailure', () {
    expect(repository.addFavorite(9999), throwsA(isA<NotFoundFailure>()));
    expect(repository.toggleFavorite(9999), throwsA(isA<NotFoundFailure>()));
  });

  test('un fallo de la base llega como StorageFailure', () async {
    await db.close();

    expect(repository.addFavorite(1), throwsA(isA<StorageFailure>()));
    expect(repository.watchFavoriteIds().first, throwsA(isA<StorageFailure>()));
  });

  test('cada escritura termina en menos de 150 ms (RF-FAV-01)', () async {
    // Calienta la conexión: abrir la base no es parte de la escritura.
    await repository.watchFavoriteIds().first;

    final elapsed = <Duration>[];
    Future<void> measure(Future<void> Function() write) async {
      final stopwatch = Stopwatch()..start();
      await write();
      elapsed.add(stopwatch.elapsed);
    }

    for (var id = 1; id <= 20; id++) {
      await measure(() => repository.toggleFavorite(id));
      await measure(() => repository.addFavorite(id + 50));
      await measure(() => repository.removeFavorite(id + 50));
      await measure(() => repository.toggleFavorite(id));
    }

    final slowest = elapsed.reduce((a, b) => a > b ? a : b);
    expect(slowest, lessThan(const Duration(milliseconds: 150)));
  });

  group('la sincronización nunca toca favoritos', () {
    test('una sincronización completa nueva los conserva', () async {
      await repository.addFavorite(10);
      await repository.addFavorite(120);
      final before = await repository.watchFavorites().first;

      // Cambia el catálogo remoto: más Pokémon y otro tipo para el 10.
      remote.total = 200;
      remote.typesFor = (id) => id == 10
          ? const [PokemonTypeSlotDto(slot: 1, typeId: 10, typeName: 'fire')]
          : const [PokemonTypeSlotDto(slot: 1, typeId: 1, typeName: 'normal')];
      await sync.syncCatalog();

      final after = await repository.watchFavorites().first;
      expect([for (final p in after) p.id], [for (final p in before) p.id]);
      expect(after.first.primaryType.name, 'fire');
    });

    test('un upsert directo del catálogo no los borra en cascada', () async {
      await repository.addFavorite(3);

      await db.batch(
        (b) => b.insertAllOnConflictUpdate(db.pokemonEntries, [
          PokemonMapper.toPokemonRow(
            const PokemonDto(
              id: 3,
              name: 'renombrado',
              speciesId: 3,
              isDefault: true,
              generationId: 1,
              types: [],
            ),
          ),
        ]),
      );

      final favorites = await repository.watchFavorites().first;
      expect(favorites.single.name, 'renombrado');
    });
  });
}
