import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, QueryExecutor;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/app/router.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/providers/core_providers.dart';
import 'package:pokedex/features/pokemon/data/local/favorites_dao.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/data/preferences/catalog_preferences_providers.dart';
import 'package:pokedex/features/pokemon/data/sync/sync_coordinator.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';

import 'data/sync/sync_coordinator_test.dart' show FakeRemote;
import 'presentation/catalog_page_test.dart' show FakeCatalogPreferences;

/// PokeAPI sin red: toda petición termina en [NetworkFailure].
FakeRemote offlineRemote() => FakeRemote(0)
  ..failAt = ((_) => const NetworkFailure('sin red'))
  ..detailFor = ((_) => throw const NetworkFailure('sin red'));

/// Base para pruebas de widget. `closeStreamsSynchronously`: sin esto,
/// cerrarla espera temporizadores de Drift que el reloj falso de la prueba
/// nunca dispara, y la prueba se queda colgada.
AppDatabase openDb(QueryExecutor executor) =>
    AppDatabase(DatabaseConnection(executor, closeStreamsSynchronously: true));

/// Catálogo de [count] Pokémon guardado en [db], como tras una sesión
/// anterior con red.
Future<void> seedCatalog(AppDatabase db, {int count = 5}) =>
    SyncCoordinator(database: db, remote: FakeRemote(count)).syncCatalog();

void main() {
  /// La app completa (rutas incluidas) sobre [db], sin red.
  Future<void> pumpApp(WidgetTester tester, AppDatabase db) async {
    final remote = offlineRemote();
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    appRouter.go(AppRoutes.catalog);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          pokemonRemoteDataSourceProvider.overrideWithValue(remote),
          // Sin esperas reales entre reintentos: sin red fallan todos.
          syncCoordinatorProvider.overrideWithValue(
            SyncCoordinator(database: db, remote: remote, delay: (_) async {}),
          ),
          catalogPreferencesRepositoryProvider.overrideWithValue(
            FakeCatalogPreferences(),
          ),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    await settle(tester);
  }

  testWidgets(
    'RF-FAV-02 · RF-FAV-04: marcar o quitar en una pantalla se ve en las '
    'demás sin recargar',
    (tester) async {
      final db = openDb(NativeDatabase.memory());
      await tester.runAsync(() => seedCatalog(db));
      await pumpApp(tester, db);

      // Catálogo: se marcan dos, en este orden.
      await tester.tap(find.byTooltip('Agregar Pokemon-3 a favoritos'));
      await settle(tester);
      await tester.tap(find.byTooltip('Agregar Pokemon-1 a favoritos'));
      await settle(tester);
      expect(find.byTooltip('Quitar Pokemon-3 de favoritos'), findsOneWidget);

      // Favoritos: los dos, en orden de agregado.
      await tester.tap(find.byTooltip('Favoritos'));
      await settle(tester);
      final names = tester
          .widgetList<Text>(find.textContaining('Pokemon-'))
          .map((t) => t.data)
          .toList();
      expect(names, ['Pokemon-3', 'Pokemon-1']);

      // Ficha desde favoritos: la estrella ya está llena. Se quita ahí.
      await tester.tap(find.text('Pokemon-3'));
      await settle(tester);
      expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);
      await tester.tap(find.byTooltip('Quitar de favoritos'));
      await settle(tester);
      expect(find.byTooltip('Agregar a favoritos'), findsOneWidget);

      // Volver: favoritos ya no lo tiene y el catálogo tampoco.
      appRouter.pop();
      await settle(tester);
      expect(find.text('Pokemon-3'), findsNothing);
      expect(find.text('Pokemon-1'), findsOneWidget);

      appRouter.pop();
      await settle(tester);
      expect(find.byTooltip('Agregar Pokemon-3 a favoritos'), findsOneWidget);
      expect(find.byTooltip('Quitar Pokemon-1 de favoritos'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);
    },
  );

  group('PA-06 · RF-FAV-03: favoritos sin red', () {
    late Directory dir;
    late File file;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('favoritos_sin_red');
      file = File('${dir.path}/pokedex.sqlite');
    });

    tearDown(() => dir.delete(recursive: true));

    testWidgets('se marcan sin red y siguen tras reiniciar la app', (
      tester,
    ) async {
      // Sesión 1, con red: se descarga el catálogo.
      var db = openDb(NativeDatabase(file));
      await tester.runAsync(() => seedCatalog(db));
      await tester.runAsync(db.close);

      // Sesión 2, sin red: se marcan desde el catálogo y se cierra la app.
      db = openDb(NativeDatabase(file));
      await pumpApp(tester, db);
      expect(find.text('Pokemon-2'), findsOneWidget);
      await tester.tap(find.byTooltip('Agregar Pokemon-4 a favoritos'));
      await settle(tester);
      await tester.tap(find.byTooltip('Agregar Pokemon-2 a favoritos'));
      await settle(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);

      // Sesión 3, sin red: base nueva sobre el mismo archivo.
      db = openDb(NativeDatabase(file));
      await pumpApp(tester, db);
      expect(find.byTooltip('Quitar Pokemon-4 de favoritos'), findsOneWidget);
      expect(find.byTooltip('Quitar Pokemon-2 de favoritos'), findsOneWidget);

      await tester.tap(find.byTooltip('Favoritos'));
      await settle(tester);
      final names = tester
          .widgetList<Text>(find.textContaining('Pokemon-'))
          .map((t) => t.data)
          .toList();
      expect(names, ['Pokemon-4', 'Pokemon-2'], reason: 'orden de agregado');

      // Quitar uno sin red también persiste.
      await tester.tap(find.byTooltip('Quitar Pokemon-4 de favoritos'));
      await settle(tester);
      expect(find.text('Pokemon-4'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);

      db = openDb(NativeDatabase(file));
      final ids = await tester.runAsync(
        () => FavoritesDao(db).watchFavoriteIds().first,
      );
      expect(ids, {2});
      await tester.runAsync(db.close);
    });

    testWidgets('la ficha sin descargar sigue dejando marcar favorito', (
      tester,
    ) async {
      final db = openDb(NativeDatabase(file));
      await tester.runAsync(() => seedCatalog(db));
      await pumpApp(tester, db);

      await tester.tap(find.text('Pokemon-5'));
      await settle(tester);

      // La ficha completa no se pudo bajar, pero los datos del catálogo y la
      // estrella siguen ahí; no se queda «descargando» para siempre.
      expect(find.text('Descargando la ficha completa…'), findsNothing);
      expect(find.textContaining('sin conexión'), findsOneWidget);
      await tester.tap(find.byTooltip('Agregar a favoritos'));
      await settle(tester);
      expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);
    });
  });
}

/// Deja que Drift (E/S real) y la UI terminen: unos ciclos de `runAsync`
/// para las consultas y `pump` para pintar lo que emitieron.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }
}
