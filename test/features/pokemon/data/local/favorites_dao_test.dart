import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/local/favorites_dao.dart';
import 'package:pokedex/features/pokemon/data/sync/sync_coordinator.dart';

import '../sync/sync_coordinator_test.dart' show FakeRemote;

void main() {
  late AppDatabase db;
  late FavoritesDao dao;
  final t0 = DateTime(2026, 1, 1, 12);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dao = FavoritesDao(db);
    await SyncCoordinator(database: db, remote: FakeRemote(10)).syncCatalog();
  });

  tearDown(() => db.close());

  test('watchFavorites ordena por fecha de agregado (RF-FAV-04)', () async {
    await dao.addFavorite(7, at: t0.add(const Duration(minutes: 2)));
    await dao.addFavorite(3, at: t0);
    await dao.addFavorite(5, at: t0.add(const Duration(minutes: 1)));

    final favorites = await dao.watchFavorites().first;

    expect([for (final f in favorites) f.pokemon.id], [3, 5, 7]);
    expect(favorites.first.types.single.name, 'normal');
  });

  test('a igual fecha respeta el orden de agregado, no el id', () async {
    await dao.addFavorite(9, at: t0);
    await dao.addFavorite(2, at: t0);

    final favorites = await dao.watchFavorites().first;

    expect([for (final f in favorites) f.pokemon.id], [9, 2]);
  });

  test('quitar y volver a agregar lo manda al final', () async {
    await dao.addFavorite(2, at: t0);
    await dao.addFavorite(9, at: t0);
    await dao.removeFavorite(2);
    await dao.addFavorite(2, at: t0);

    final favorites = await dao.watchFavorites().first;

    expect([for (final f in favorites) f.pokemon.id], [9, 2]);
  });

  test('agregar dos veces conserva la fecha original', () async {
    await dao.addFavorite(4, at: t0);
    await dao.addFavorite(1, at: t0.add(const Duration(minutes: 1)));
    await dao.addFavorite(4, at: t0.add(const Duration(minutes: 5)));

    final favorites = await dao.watchFavorites().first;

    expect([for (final f in favorites) f.pokemon.id], [4, 1]);
  });

  test('watchFavoriteIds devuelve el conjunto en una sola consulta', () async {
    expect(await dao.watchFavoriteIds().first, isEmpty);

    await dao.addFavorite(1, at: t0);
    await dao.addFavorite(6, at: t0);

    expect(await dao.watchFavoriteIds().first, {1, 6});
  });

  test('toggleFavorite alterna y devuelve el estado nuevo', () async {
    expect(await dao.toggleFavorite(8, at: t0), isTrue);
    expect(await dao.isFavorite(8), isTrue);

    expect(await dao.toggleFavorite(8, at: t0), isFalse);
    expect(await dao.isFavorite(8), isFalse);
  });

  test('watchIsFavorite emite al cambiar', () async {
    final states = dao.watchIsFavorite(2);
    final expectation = expectLater(states, emitsInOrder([false, true, false]));

    await pumpEventQueue();
    await dao.addFavorite(2, at: t0);
    await pumpEventQueue();
    await dao.removeFavorite(2);

    await expectation;
  });

  test('agregar un Pokémon que no existe falla por la clave foránea', () {
    expect(dao.addFavorite(9999, at: t0), throwsA(isA<Exception>()));
  });
}
