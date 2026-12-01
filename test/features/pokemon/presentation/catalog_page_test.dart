import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/favorites_providers.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/data/preferences/catalog_preferences_providers.dart';
import 'package:pokedex/features/pokemon/domain/repositories/catalog_preferences_repository.dart';
import 'package:pokedex/features/pokemon/domain/repositories/favorites_repository.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_completeness.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/sync_status.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';
import 'package:pokedex/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex/features/pokemon/presentation/pages/catalog_page.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/catalog_filters_bar.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_tile.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/catalog_states.dart';

/// Repositorio falso: la prueba controla el stream del catálogo y cuándo
/// termina (o falla) cada sincronización.
class FakePokemonRepository implements PokemonRepository {
  final controller = StreamController<List<Pokemon>>.broadcast();
  final syncStatus = StreamController<SyncStatus>.broadcast();
  var watchCalls = 0;
  var syncCalls = 0;
  var _sync = Completer<void>();

  @override
  Stream<List<Pokemon>> watchCatalog() {
    watchCalls++;
    return controller.stream;
  }

  final filtered = StreamController<List<Pokemon>>.broadcast();
  final queries = <CatalogQuery>[];
  var completeness = const CatalogCompleteness(
    storedCount: 2,
    totalCount: 2,
    isComplete: true,
  );

  @override
  Stream<List<Pokemon>> watchFilteredCatalog(CatalogQuery query) {
    queries.add(query);
    return filtered.stream;
  }

  @override
  Stream<CatalogCompleteness> watchCatalogCompleteness() =>
      Stream.value(completeness);

  @override
  Future<void> syncCatalog() {
    syncCalls++;
    _sync = Completer<void>();
    return _sync.future;
  }

  void completeSync() => _sync.complete();
  void failSync(Failure failure) => _sync.completeError(failure);

  @override
  Future<Pokemon> getPokemon(int id) => throw UnimplementedError();

  /// Como Drift: emite el estado guardado al escuchar y luego los cambios.
  SyncStatus currentStatus = SyncStatus.never;

  @override
  Stream<SyncStatus> watchSyncStatus() async* {
    yield currentStatus;
    yield* syncStatus.stream;
  }

  @override
  Future<bool> isServiceAvailable() async => true;

  @override
  Stream<PokemonDetail?> watchPokemonDetail(int id) =>
      throw UnimplementedError();

  @override
  Future<void> refreshPokemonDetail(int id, {bool force = false}) =>
      throw UnimplementedError();
}

/// Favoritos en memoria: la página pinta las estrellas sin abrir Drift.
class FakeFavoritesRepository implements FavoritesRepository {
  final ids = <int>{};

  @override
  Stream<Set<int>> watchFavoriteIds() => Stream.value(ids);

  @override
  Stream<List<Pokemon>> watchFavorites() => Stream.value(const []);

  @override
  Stream<bool> watchIsFavorite(int pokemonId) =>
      Stream.value(ids.contains(pokemonId));

  @override
  Future<bool> toggleFavorite(int pokemonId) async =>
      ids.remove(pokemonId) ? false : ids.add(pokemonId);

  @override
  Future<void> addFavorite(int pokemonId) async => ids.add(pokemonId);

  @override
  Future<void> removeFavorite(int pokemonId) async => ids.remove(pokemonId);
}

/// Sin consulta guardada: la página arranca con [CatalogQuery.initial].
class FakeCatalogPreferences implements CatalogPreferencesRepository {
  @override
  Future<CatalogQuery> loadCatalogQuery() async => CatalogQuery.initial;

  @override
  Future<void> saveCatalogQuery(CatalogQuery query) async {}
}

Pokemon pokemon(int dex, String name) => Pokemon(
  id: dex,
  name: name,
  dexNumber: dex,
  generationId: 1,
  types: const [PokemonType(id: 12, name: 'grass')],
);

void main() {
  late FakePokemonRepository repository;

  late FakeFavoritesRepository favorites;

  setUp(() {
    repository = FakePokemonRepository();
    favorites = FakeFavoritesRepository();
  });
  tearDown(() => repository.controller.close());

  Future<void> pumpPage(WidgetTester tester, {double textScale = 1}) =>
      tester.pumpWidget(
        ProviderScope(
          overrides: [
            pokemonRepositoryProvider.overrideWithValue(repository),
            favoritesRepositoryProvider.overrideWithValue(favorites),
            catalogPreferencesRepositoryProvider.overrideWithValue(
              FakeCatalogPreferences(),
            ),
          ],
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: const CatalogPage(),
          ),
        ),
      );

  group('carga', () {
    testWidgets('muestra un indicador mientras lee la base', (tester) async {
      await pumpPage(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('con la base vacía, indica que está descargando', (
      tester,
    ) async {
      await pumpPage(tester);
      repository.controller.add([]);
      await tester.pump();

      expect(find.text('Descargando el catálogo…'), findsOneWidget);
      expect(repository.syncCalls, 1);
    });
  });

  group('vacío', () {
    testWidgets('si la descarga termina sin Pokémon', (tester) async {
      await pumpPage(tester);
      repository.controller.add([]);
      repository.completeSync();
      await tester.pump();

      expect(find.text('Aún no hay Pokémon'), findsOneWidget);
    });
  });

  group('lista', () {
    testWidgets('pinta el catálogo con ListView.builder', (tester) async {
      await pumpPage(tester);
      repository.controller.add([
        pokemon(1, 'bulbasaur'),
        pokemon(2, 'ivysaur'),
      ]);
      await tester.pump();

      expect(find.byType(ListView), findsOneWidget);
      expect(find.text('Bulbasaur'), findsOneWidget);
      expect(find.text('#0002'), findsOneWidget);
    });

    testWidgets('solo construye las filas visibles (RNF-REN-01)', (
      tester,
    ) async {
      await pumpPage(tester);
      repository.controller.add([
        for (var i = 1; i <= 1000; i++) pokemon(i, 'pokemon$i'),
      ]);
      await tester.pump();

      expect(find.text('Pokemon1'), findsOneWidget);
      expect(find.text('Pokemon1000'), findsNothing);
    });

    testWidgets('las páginas aparecen mientras sigue la descarga', (
      tester,
    ) async {
      await pumpPage(tester);
      repository.controller.add([]);
      await tester.pump();
      repository.controller.add([pokemon(1, 'bulbasaur')]);
      await tester.pump();

      expect(find.text('Bulbasaur'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('error', () {
    testWidgets('falla la descarga con la base vacía: pantalla de error', (
      tester,
    ) async {
      await pumpPage(tester);
      repository.controller.add([]);
      repository.failSync(const NetworkFailure('timeout'));
      await tester.pump();

      expect(find.text('No se pudo cargar el catálogo'), findsOneWidget);
      expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);

      await tester.tap(find.text('Reintentar'));
      await tester.pump();

      expect(repository.syncCalls, 2);
      expect(find.text('Descargando el catálogo…'), findsOneWidget);
    });

    testWidgets('falla la descarga con datos guardados: aviso sobre la lista', (
      tester,
    ) async {
      await pumpPage(tester);
      repository.controller.add([pokemon(1, 'bulbasaur')]);
      repository.failSync(const ServerFailure('500', statusCode: 500));
      await tester.pump();

      expect(find.byType(CatalogSyncErrorBanner), findsOneWidget);
      expect(find.text('Bulbasaur'), findsOneWidget);

      await tester.tap(find.text('Reintentar'));
      await tester.pump();

      expect(repository.syncCalls, 2);
      expect(find.byType(CatalogSyncErrorBanner), findsNothing);
    });

    testWidgets('si ya hubo una pasada completa, avisa que no se actualizó', (
      tester,
    ) async {
      await pumpPage(tester);
      repository.controller.add([pokemon(1, 'bulbasaur')]);
      repository.syncStatus.add(
        SyncStatus(lastCompletedAt: DateTime(2026, 11, 10), savedCount: 1),
      );
      repository.failSync(const NetworkFailure('sin red'));
      await tester.pump();
      await tester.pump();

      expect(
        find.textContaining('No se pudo actualizar el catálogo.'),
        findsOneWidget,
      );
      expect(find.textContaining('Catálogo incompleto'), findsNothing);
    });

    testWidgets('falla la lectura de la base: «Reintentar» vuelve a leer', (
      tester,
    ) async {
      await pumpPage(tester);
      repository.controller.addError(const StorageFailure('disk I/O'));
      await tester.pump();

      expect(
        find.text('No se pudo acceder a la base de datos del teléfono.'),
        findsOneWidget,
      );
      expect(repository.watchCalls, 1);

      await tester.tap(find.text('Reintentar'));
      await tester.pump();
      repository.controller.add([pokemon(1, 'bulbasaur')]);
      await tester.pump();

      expect(repository.watchCalls, 2);
      expect(find.text('Bulbasaur'), findsOneWidget);
    });
  });

  group('favoritos', () {
    testWidgets('la estrella marca el favorito y lo avisa (RF-FAV-01)', (
      tester,
    ) async {
      await pumpPage(tester);
      repository.controller.add([pokemon(1, 'bulbasaur')]);
      await tester.pump();

      await tester.tap(find.byTooltip('Agregar Bulbasaur a favoritos'));
      await tester.pump();

      expect(favorites.ids, {1});
      expect(find.text('Bulbasaur agregado a favoritos'), findsOneWidget);
    });
  });

  group('búsqueda con debounce (RF-CAT-03)', () {
    Future<void> pumpList(WidgetTester tester) async {
      await pumpPage(tester);
      repository.controller.add([pokemon(25, 'pikachu')]);
      await tester.pump();
    }

    test('la espera está entre 300 y 500 ms', () {
      expect(
        CatalogFiltersBar.searchDebounce.inMilliseconds,
        inInclusiveRange(300, 500),
      );
    });

    testWidgets('no consulta hasta que se deja de escribir', (tester) async {
      await pumpList(tester);

      for (final text in ['p', 'pi', 'pik', 'pika']) {
        await tester.enterText(find.byType(TextField), text);
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(repository.queries, isEmpty, reason: 'aún escribiendo');

      await tester.pump(CatalogFiltersBar.searchDebounce);
      await tester.pump();
      expect(repository.queries.map((q) => q.searchText), ['pika']);
    });

    testWidgets('antes de 300 ms no consulta', (tester) async {
      await pumpList(tester);

      await tester.enterText(find.byType(TextField), 'pika');
      await tester.pump(const Duration(milliseconds: 299));
      expect(repository.queries, isEmpty);

      await tester.pump(const Duration(milliseconds: 201));
      await tester.pump();
      expect(repository.queries.single.searchText, 'pika');
    });

    testWidgets('«Buscar» en el teclado consulta sin esperar', (tester) async {
      await pumpList(tester);

      await tester.enterText(find.byType(TextField), 'pika');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(repository.queries.single.searchText, 'pika');

      // El temporizador pendiente se canceló: no repite la consulta.
      await tester.pump(CatalogFiltersBar.searchDebounce * 2);
      expect(repository.queries, hasLength(1));
    });
  });

  group('controles de filtro y orden (RF-FIL-05)', () {
    // Sin `pumpAndSettle`: la lista filtrada muestra un indicador que gira
    // hasta que su stream emite, y nunca se asentaría.
    Future<void> settleSheet(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> pumpList(WidgetTester tester) async {
      await pumpPage(tester);
      repository.controller.add([
        pokemon(1, 'bulbasaur'),
        pokemon(4, 'charmander'),
      ]);
      await tester.pump();
    }

    testWidgets('el orden se elige en su hoja', (tester) async {
      await pumpList(tester);

      await tester.tap(find.text('Número'));
      await settleSheet(tester);
      await tester.tap(find.text('Nombre'));
      await tester.pump();
      await tester.tap(find.text('Descendente'));
      await tester.pump();
      await tester.tap(find.text('Listo'));
      await settleSheet(tester);

      expect(repository.queries.last.sortField, CatalogSortField.name);
      expect(repository.queries.last.sortDirection, SortDirection.descending);
      expect(find.text('Nombre'), findsOneWidget, reason: 'chip actualizado');
    });

    testWidgets('la generación se elige en su hoja y «Limpiar» la quita', (
      tester,
    ) async {
      await pumpList(tester);

      await tester.tap(find.text('Generación'));
      await settleSheet(tester);
      await tester.tap(find.text('Gen I'));
      await settleSheet(tester);

      expect(repository.queries.last.generationId, 1);
      expect(find.text('Gen I'), findsOneWidget);

      await tester.tap(find.text('Limpiar'));
      await settleSheet(tester);
      expect(find.text('Generación'), findsOneWidget);
    });

    testWidgets('con el catálogo a medias, ordenar también avisa (PA-05)', (
      tester,
    ) async {
      repository.completeness = const CatalogCompleteness(
        storedCount: 100,
        totalCount: 1302,
        isComplete: false,
      );
      await pumpList(tester);
      expect(find.textContaining('por descargar'), findsNothing);

      await tester.tap(find.text('Número'));
      await settleSheet(tester);
      await tester.tap(find.text('Total de estadísticas base'));
      await tester.tap(find.text('Listo'));
      await settleSheet(tester);

      expect(
        find.text(
          'Faltan 1202 Pokémon por descargar: el orden solo incluye los ya '
          'guardados.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('con el catálogo completo no hay aviso', (tester) async {
      await pumpList(tester);

      await tester.enterText(find.byType(TextField), 'bulb');
      await tester.pump(CatalogFiltersBar.searchDebounce);
      repository.filtered.add([pokemon(1, 'bulbasaur')]);
      await tester.pump();

      expect(find.textContaining('por descargar'), findsNothing);
      expect(find.textContaining('descargando'), findsNothing);
    });

    testWidgets('si la descarga falló, solo queda el aviso de error', (
      tester,
    ) async {
      repository.completeness = const CatalogCompleteness(
        storedCount: 100,
        totalCount: 1302,
        isComplete: false,
      );
      await pumpPage(tester);
      repository.controller.add([pokemon(1, 'bulbasaur')]);
      repository.failSync(const NetworkFailure('sin red'));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'bulb');
      await tester.pump(CatalogFiltersBar.searchDebounce);
      repository.filtered.add([pokemon(1, 'bulbasaur')]);
      await tester.pump();

      expect(find.byType(CatalogSyncErrorBanner), findsOneWidget);
      expect(find.textContaining('por descargar'), findsNothing);
    });
  });

  group('búsqueda y filtros', () {
    testWidgets('al escribir pasa al catálogo filtrado en SQL (RF-FIL-01)', (
      tester,
    ) async {
      await pumpPage(tester);
      repository.controller.add([
        pokemon(1, 'bulbasaur'),
        pokemon(4, 'charmander'),
      ]);
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'char');
      await tester.pump(CatalogFiltersBar.searchDebounce);
      repository.filtered.add([pokemon(4, 'charmander')]);
      await tester.pump();

      expect(repository.queries.last.searchText, 'char');
      expect(find.text('Charmander'), findsOneWidget);
      expect(find.text('Bulbasaur'), findsNothing);
    });

    testWidgets('sin resultados ofrece limpiar los filtros', (tester) async {
      await pumpPage(tester);
      repository.controller.add([pokemon(1, 'bulbasaur')]);
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump(CatalogFiltersBar.searchDebounce);
      repository.filtered.add([]);
      await tester.pump();

      expect(find.text('Sin resultados'), findsOneWidget);
      expect(find.text('Limpiar filtros'), findsOneWidget);

      // El campo se vacía junto con la consulta, no solo la lista.
      await tester.tap(find.text('Limpiar filtros'));
      await tester.pump();
      await tester.pump();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, isEmpty);
      expect(find.text('Bulbasaur'), findsOneWidget);
    });

    testWidgets('con letra grande las filas no se pisan', (tester) async {
      await pumpPage(tester, textScale: 2);
      repository.controller.add([
        pokemon(1, 'bulbasaur'),
        pokemon(4, 'charmander'),
      ]);
      await tester.pump();

      final first = tester.getRect(find.byType(PokemonTile).at(0));
      final second = tester.getRect(find.byType(PokemonTile).at(1));
      expect(first.height, greaterThan(PokemonTile.height));
      expect(second.top, greaterThanOrEqualTo(first.bottom));
    });

    testWidgets(
      'con el catálogo a medias avisa que pueden faltar (RF-FIL-05)',
      (tester) async {
        repository.completeness = const CatalogCompleteness(
          storedCount: 300,
          totalCount: 1302,
          isComplete: false,
        );
        await pumpPage(tester);
        repository.controller.add([pokemon(1, 'bulbasaur')]);
        await tester.pump();

        await tester.enterText(find.byType(TextField), 'bulb');
        await tester.pump(CatalogFiltersBar.searchDebounce);
        repository.filtered.add([pokemon(1, 'bulbasaur')]);
        await tester.pump();

        expect(
          find.text(
            'Faltan 1002 Pokémon por descargar: puede que falten resultados.',
          ),
          findsOneWidget,
        );
      },
    );
  });
}
