import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_completeness.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/sync_status.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';
import 'package:pokedex/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex/features/pokemon/presentation/pages/catalog_page.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/catalog_states.dart';

/// Repositorio falso: la prueba controla el stream del catálogo y cuándo
/// termina (o falla) cada sincronización.
class FakePokemonRepository implements PokemonRepository {
  final controller = StreamController<List<Pokemon>>.broadcast();
  final syncStatus = StreamController<SyncStatus>.broadcast();

  /// Respuesta del health check (IND-02).
  var available = true;
  var healthChecks = 0;
  var watchCalls = 0;
  var syncCalls = 0;
  var _sync = Completer<void>();

  @override
  Stream<List<Pokemon>> watchCatalog() {
    watchCalls++;
    return controller.stream;
  }

  @override
  Stream<List<Pokemon>> watchFilteredCatalog(CatalogQuery query) =>
      throw UnimplementedError();

  @override
  Stream<CatalogCompleteness> watchCatalogCompleteness() =>
      throw UnimplementedError();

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

  @override
  Stream<SyncStatus> watchSyncStatus() => syncStatus.stream;

  @override
  Future<bool> isServiceAvailable() async {
    healthChecks++;
    return available;
  }

  @override
  Stream<PokemonDetail?> watchPokemonDetail(int id) =>
      throw UnimplementedError();

  @override
  Future<void> refreshPokemonDetail(int id, {bool force = false}) =>
      throw UnimplementedError();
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

  setUp(() => repository = FakePokemonRepository());
  tearDown(() => repository.controller.close());

  Future<void> pumpPage(WidgetTester tester) => tester.pumpWidget(
    ProviderScope(
      overrides: [pokemonRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(home: CatalogPage()),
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
}
