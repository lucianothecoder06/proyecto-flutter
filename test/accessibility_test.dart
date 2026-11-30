import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/app/theme.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/providers/core_providers.dart';
import 'package:pokedex/core/settings/ajustes_page.dart';
import 'package:pokedex/features/pokemon/data/favorites_providers.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/data/preferences/catalog_preferences_providers.dart';
import 'package:pokedex/features/pokemon/data/sync/sync_coordinator.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/presentation/pages/catalog_page.dart';
import 'package:pokedex/features/pokemon/presentation/pages/favorites_page.dart';
import 'package:pokedex/features/pokemon/presentation/pages/pokemon_detail_page.dart';
import 'package:pokedex/features/pokemon/presentation/trivia/trivia_home_page.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/pokemon_card.dart';
import 'package:pokedex/l10n/l10n.dart';

import 'features/pokemon/favorites_flow_test.dart'
    show offlineRemote, openDb, seedCatalog, settle;
import 'features/pokemon/presentation/catalog_page_test.dart'
    show FakeCatalogPreferences;
import 'features/pokemon/presentation/detail_and_favorites_pages_test.dart'
    show FakeDetailRepository, FakeFavorites, bulbasaur;
import 'features/pokemon/presentation/detail_sections_test.dart'
    show fullDetail, move;

/// RF-COM-04 · RNF-ACC: cada pantalla, en claro y en oscuro, pasa las guías
/// de accesibilidad de Flutter (contraste de texto de 4,5:1, zonas táctiles
/// de 48 dp y botones con etiqueta) y se ve sin desbordes con el texto al
/// 200 % en un teléfono chico.
void main() {
  late AppDatabase db;

  setUp(() => db = openDb(NativeDatabase.memory()));

  /// Catálogo de 5 Pokémon guardado, sin red, y la ficha de Bulbasaur.
  List<Override> overrides(FakeDetailRepository? detail) {
    final remote = offlineRemote();
    return [
      appDatabaseProvider.overrideWithValue(db),
      pokemonRemoteDataSourceProvider.overrideWithValue(remote),
      syncCoordinatorProvider.overrideWithValue(
        SyncCoordinator(database: db, remote: remote, delay: (_) async {}),
      ),
      catalogPreferencesRepositoryProvider.overrideWithValue(
        FakeCatalogPreferences(),
      ),
      if (detail != null) ...[
        pokemonRepositoryProvider.overrideWithValue(detail),
        favoritesRepositoryProvider.overrideWithValue(
          FakeFavorites([bulbasaur]),
        ),
      ],
    ];
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    required Brightness brightness,
    double textScale = 1,
    Size size = const Size(412, 915),
    FakeDetailRepository? detail,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(detail),
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await settleScreen(tester, usesDatabase: detail == null);
  }

  Future<FakeDetailRepository> detailRepository(WidgetTester tester) async {
    final repository = FakeDetailRepository();
    addTearDown(repository.close);
    return repository;
  }

  /// Termina la prueba sin dejar Drift ni temporizadores colgados.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  }

  Future<void> expectGuidelines(WidgetTester tester) async {
    final handle = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  }

  /// Pantallas sin datos de la ficha: salen del catálogo guardado.
  final screens = <String, Widget>{
    'catálogo': const CatalogPage(),
    'favoritos': const FavoritesPage(),
    'ajustes': const AjustesPage(),
    'trivia': const TriviaHomePage(),
  };

  for (final brightness in Brightness.values) {
    final theme = brightness == Brightness.dark ? 'oscuro' : 'claro';
    group('tema $theme', () {
      for (final MapEntry(key: name, value: screen) in screens.entries) {
        testWidgets('$name cumple contraste, 48 dp y etiquetas', (
          tester,
        ) async {
          await tester.runAsync(() => seedCatalog(db));
          await pumpScreen(tester, screen, brightness: brightness);
          await expectGuidelines(tester);
          await unmount(tester);
        });
      }

      testWidgets('ficha cumple contraste, 48 dp y etiquetas', (tester) async {
        final repository = await detailRepository(tester);
        await pumpScreen(
          tester,
          const PokemonDetailPage(pokemonId: 1),
          brightness: brightness,
          // Alta: así la lista perezosa construye todas las secciones.
          size: const Size(412, 3000),
          detail: repository,
        );
        repository.detail.add(a11yDetail([move('tackle', 'level-up', 1)]));
        await settleScreen(tester, usesDatabase: false);
        expect(find.text('Estadísticas base'), findsOneWidget);
        await expectGuidelines(tester);
        await unmount(tester);
      });

      testWidgets('Pokémon Card cumple contraste, 48 dp y etiquetas', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          Scaffold(body: PokemonCardSheet(detail: a11yDetail())),
          brightness: brightness,
          detail: await detailRepository(tester),
        );
        await expectGuidelines(tester);
        await unmount(tester);
      });
    });
  }

  group('texto al 200 % en un teléfono de 360 × 740', () {
    const small = Size(360, 740);

    for (final MapEntry(key: name, value: screen) in screens.entries) {
      testWidgets('$name no desborda', (tester) async {
        await tester.runAsync(() => seedCatalog(db));
        await pumpScreen(
          tester,
          screen,
          brightness: Brightness.light,
          textScale: 2,
          size: small,
        );
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }

    testWidgets('la ficha no desborda en ninguna sección', (tester) async {
      final repository = await detailRepository(tester);
      await pumpScreen(
        tester,
        const PokemonDetailPage(pokemonId: 1),
        brightness: Brightness.light,
        textScale: 2,
        size: small,
        detail: repository,
      );
      repository.detail.add(
        a11yDetail([
          move('tackle', 'level-up', 1),
          move('vine-whip', 'machine', 0),
        ]),
      );
      await settleScreen(tester, usesDatabase: false);
      // Se recorre toda la ficha para construir cada sección.
      for (var i = 0; i < 12; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'tramo $i');
      }
      expect(find.text('Movimientos'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('la hoja de la Pokémon Card no desborda', (tester) async {
      await pumpScreen(
        tester,
        Scaffold(body: PokemonCardSheet(detail: a11yDetail())),
        brightness: Brightness.light,
        textScale: 2,
        size: small,
        detail: await detailRepository(tester),
      );
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  });
}

/// Con la base de verdad hay que dejar correr su E/S; la ficha usa un
/// repositorio falso y basta con pintar unos cuadros (con E/S real, las
/// imágenes intentarían bajarse y fallarían sin plugins).
Future<void> settleScreen(
  WidgetTester tester, {
  required bool usesDatabase,
}) async {
  if (usesDatabase) return settle(tester);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// La ficha completa de las pruebas de la ficha, pero sin URLs de imagen:
/// en una prueba de widget `cached_network_image` no tiene dónde guardar.
PokemonDetail a11yDetail([List<PokemonMove> moves = const []]) {
  final d = fullDetail(moves: moves);
  return PokemonDetail(
    pokemon: bulbasaur,
    height: d.height,
    weight: d.weight,
    stats: d.stats,
    abilities: d.abilities,
    moves: d.moves,
    eggGroups: d.eggGroups,
    fetchedAt: d.fetchedAt,
  );
}
