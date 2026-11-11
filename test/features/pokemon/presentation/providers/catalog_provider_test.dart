import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/data/preferences/catalog_preferences_repository_impl.dart';
import 'package:pokedex/features/pokemon/data/preferences/catalog_query_codec.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_completeness.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/sync_status.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';
import 'package:pokedex/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex/features/pokemon/presentation/providers/catalog_provider.dart';
import 'package:pokedex/features/pokemon/presentation/providers/catalog_query_provider.dart';
import 'package:pokedex/features/pokemon/presentation/providers/pokemon_detail_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Pokemon pokemon(int id, String name) => Pokemon(
  id: id,
  name: name,
  dexNumber: id,
  generationId: 1,
  types: const [PokemonType(id: 1, name: 'normal')],
);

/// Repositorio falso que anota con qué consulta y qué id se le pidió cada
/// stream, y devuelve un Pokémon con el texto buscado como nombre.
class _FakeRepository implements PokemonRepository {
  final queries = <CatalogQuery>[];
  final detailIds = <int>[];
  var completenessCalls = 0;
  Failure? catalogError;

  final completeness = StreamController<CatalogCompleteness>.broadcast();

  @override
  Stream<List<Pokemon>> watchFilteredCatalog(CatalogQuery query) {
    queries.add(query);
    final error = catalogError;
    if (error != null) return Stream.error(error);
    return Stream.value([pokemon(1, query.searchText)]);
  }

  @override
  Stream<CatalogCompleteness> watchCatalogCompleteness() {
    completenessCalls++;
    return completeness.stream;
  }

  @override
  Stream<PokemonDetail?> watchPokemonDetail(int id) {
    detailIds.add(id);
    return Stream.value(PokemonDetail(pokemon: pokemon(id, 'p$id')));
  }

  @override
  Stream<List<Pokemon>> watchCatalog() => throw UnimplementedError();

  @override
  Future<Pokemon> getPokemon(int id) => throw UnimplementedError();

  @override
  Future<void> syncCatalog() => throw UnimplementedError();

  @override
  Stream<SyncStatus> watchSyncStatus() => throw UnimplementedError();

  @override
  Future<void> refreshPokemonDetail(int id, {bool force = false}) =>
      throw UnimplementedError();

  @override
  Future<bool> isServiceAvailable() async => true;
}

void main() {
  late _FakeRepository repository;
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = _FakeRepository();
    container = ProviderContainer(
      overrides: [pokemonRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    // Sin esperar: con el provider ya sin oyentes, Riverpod pausa la
    // suscripción y el Future de close() no terminaría.
    addTearDown(() => unawaited(repository.completeness.close()));
  });

  group('filteredCatalogProvider', () {
    test('espera la consulta guardada antes de consultar la base', () async {
      const saved = CatalogQuery(
        searchText: 'mew',
        sortField: CatalogSortField.name,
      );
      SharedPreferences.setMockInitialValues({
        CatalogPreferencesRepositoryImpl.key: CatalogQueryCodec.encode(saved),
      });

      // Riverpod 3 pausa los providers sin oyentes; aquí se escucha como lo
      // haría la pantalla.
      final sub = container.listen(filteredCatalogProvider, (_, _) {});
      addTearDown(sub.close);

      final catalog = await container.read(filteredCatalogProvider.future);

      expect(catalog.single.name, 'mew');
      // Nunca se consultó con la inicial.
      expect(repository.queries, [saved]);
    });

    test('cada cambio de la consulta abre una consulta nueva', () async {
      final sub = container.listen(filteredCatalogProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(filteredCatalogProvider.future);

      await container.read(catalogQueryProvider.notifier).setSearchText('pika');
      final catalog = await container.read(filteredCatalogProvider.future);

      expect(catalog.single.name, 'pika');
      expect(repository.queries, [
        CatalogQuery.initial,
        const CatalogQuery(searchText: 'pika'),
      ]);
    });

    test('un error queda en AsyncError sin reintento automático', () async {
      repository.catalogError = const StorageFailure('disco');
      final sub = container.listen(filteredCatalogProvider, (_, _) {});
      addTearDown(sub.close);

      await expectLater(
        container.read(filteredCatalogProvider.future),
        throwsA(isA<StorageFailure>()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));

      expect(container.read(filteredCatalogProvider).hasError, isTrue);
      expect(repository.queries, hasLength(1));
    });
  });

  test(
    'catalogCompletenessProvider reenvía el estado del repositorio',
    () async {
      final sub = container.listen(catalogCompletenessProvider, (_, _) {});
      addTearDown(sub.close);
      await pumpEventQueue();

      const partial = CatalogCompleteness(
        storedCount: 100,
        totalCount: 150,
        isComplete: false,
      );
      repository.completeness.add(partial);
      await pumpEventQueue();

      expect(container.read(catalogCompletenessProvider).value, partial);
      expect(repository.completenessCalls, 1);
    },
  );

  group('pokemonDetailProvider', () {
    test('pide la ficha del id indicado', () async {
      final sub = container.listen(pokemonDetailProvider(25), (_, _) {});
      addTearDown(sub.close);

      final detail = await container.read(pokemonDetailProvider(25).future);

      expect(detail?.pokemon.id, 25);
      expect(repository.detailIds, [25]);
    });

    test('se libera al dejar de escucharlo', () async {
      final sub = container.listen(pokemonDetailProvider(7), (_, _) {});
      await container.read(pokemonDetailProvider(7).future);
      sub.close();
      await pumpEventQueue();

      expect(container.exists(pokemonDetailProvider(7)), isFalse);
    });
  });
}
