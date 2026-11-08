import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/preferences/catalog_preferences_providers.dart';
import 'package:pokedex/features/pokemon/data/preferences/catalog_preferences_repository_impl.dart';
import 'package:pokedex/features/pokemon/data/preferences/catalog_query_codec.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';
import 'package:pokedex/features/pokemon/domain/repositories/catalog_preferences_repository.dart';
import 'package:pokedex/features/pokemon/presentation/providers/catalog_query_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = CatalogPreferencesRepositoryImpl.key;

/// Repositorio que no puede guardar.
class _FailingSave implements CatalogPreferencesRepository {
  @override
  Future<CatalogQuery> loadCatalogQuery() async => CatalogQuery.initial;

  @override
  Future<void> saveCatalogQuery(CatalogQuery query) async =>
      throw const StorageFailure('sin disco');
}

void main() {
  late ProviderContainer container;

  ProviderContainer newSession() {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    return c;
  }

  Future<String?> stored() async =>
      (await SharedPreferences.getInstance()).getString(_key);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    container = newSession();
  });

  test('sin nada guardado arranca con la consulta inicial', () async {
    expect(
      await container.read(catalogQueryProvider.future),
      CatalogQuery.initial,
    );
  });

  test('al iniciar carga lo que quedó guardado', () async {
    const saved = CatalogQuery(searchText: 'mew', generationId: 4);
    SharedPreferences.setMockInitialValues({
      _key: CatalogQueryCodec.encode(saved),
    });

    expect(await newSession().read(catalogQueryProvider.future), saved);
  });

  test('cada cambio se aplica y se guarda para la sesión siguiente', () async {
    final notifier = container.read(catalogQueryProvider.notifier);

    await notifier.setSearchText('char');
    await notifier.toggleType(10);
    await notifier.setGeneration(1);
    await notifier.setSort(
      CatalogSortField.baseStatTotal,
      direction: SortDirection.descending,
    );

    const expected = CatalogQuery(
      searchText: 'char',
      typeIds: {10},
      generationId: 1,
      sortField: CatalogSortField.baseStatTotal,
      sortDirection: SortDirection.descending,
    );
    expect(container.read(catalogQueryProvider).value, expected);

    // Otra sesión con lo que quedó en disco.
    SharedPreferences.setMockInitialValues({_key: (await stored())!});
    expect(await newSession().read(catalogQueryProvider.future), expected);
  });

  test('cambios seguidos mientras carga no se pisan', () async {
    final notifier = container.read(catalogQueryProvider.notifier);

    await Future.wait([
      notifier.toggleType(1),
      notifier.toggleType(2),
      notifier.setSearchText('a'),
    ]);

    final query = container.read(catalogQueryProvider).value!;
    expect(query.typeIds, {1, 2});
    expect(query.searchText, 'a');
    expect(CatalogQueryCodec.decode(await stored()), query);
  });

  test('clearFilters conserva el orden y reset vuelve al inicial', () async {
    final notifier = container.read(catalogQueryProvider.notifier);
    await notifier.setSort(CatalogSortField.name);
    await notifier.toggleSortDirection();
    await notifier.setTypes({3, 4});
    await notifier.setSearchText('x');

    await notifier.clearFilters();
    final cleared = container.read(catalogQueryProvider).value!;
    expect(cleared.hasFilters, isFalse);
    expect(cleared.sortField, CatalogSortField.name);
    expect(cleared.sortDirection, SortDirection.descending);

    await notifier.reset();
    expect(container.read(catalogQueryProvider).value, CatalogQuery.initial);
    expect(CatalogQueryCodec.decode(await stored()), CatalogQuery.initial);
  });

  test('si no se puede guardar, el cambio igual queda en memoria', () async {
    final c = ProviderContainer(
      overrides: [
        catalogPreferencesRepositoryProvider.overrideWithValue(_FailingSave()),
      ],
    );
    addTearDown(c.dispose);

    await c.read(catalogQueryProvider.notifier).setGeneration(2);

    expect(c.read(catalogQueryProvider).value?.generationId, 2);
  });
}
