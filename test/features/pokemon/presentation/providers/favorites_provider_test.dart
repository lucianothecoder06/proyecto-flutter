import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/providers/core_providers.dart';
import 'package:pokedex/features/pokemon/data/favorites_providers.dart';
import 'package:pokedex/features/pokemon/data/sync/sync_coordinator.dart';
import 'package:pokedex/features/pokemon/presentation/providers/favorites_provider.dart';

import '../../data/sync/sync_coordinator_test.dart' show FakeRemote;

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await SyncCoordinator(database: db, remote: FakeRemote(10)).syncCatalog();
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('el DAO de favoritos usa la base compartida', () {
    expect(container.read(favoritesDaoProvider).attachedDatabase, same(db));
  });

  test('los providers se actualizan al marcar un favorito', () async {
    final ids = container.listen(favoriteIdsProvider, (_, _) {});
    final isFavorite = container.listen(isFavoriteProvider(5), (_, _) {});
    final list = container.listen(favoritesProvider, (_, _) {});
    expect(await container.read(favoriteIdsProvider.future), isEmpty);
    expect(await container.read(isFavoriteProvider(5).future), isFalse);

    await container.read(favoritesRepositoryProvider).toggleFavorite(5);
    await pumpEventQueue();

    expect(ids.read().value, {5});
    expect(isFavorite.read().value, isTrue);
    expect([for (final p in list.read().value!) p.id], [5]);
  });
}
