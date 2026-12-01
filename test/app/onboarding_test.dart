import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/app/app.dart';
import 'package:pokedex/app/onboarding_page.dart';
import 'package:pokedex/app/router.dart';
import 'package:pokedex/app/theme.dart';
import 'package:pokedex/core/settings/ajustes_page.dart';
import 'package:pokedex/core/settings/app_settings.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/presentation/pages/catalog_page.dart';
import 'package:pokedex/l10n/l10n.dart';

import '../features/pokemon/presentation/catalog_page_test.dart';

/// RF-COM-08: introducción de la app.
void main() {
  late FakePokemonRepository repository;
  late InMemoryAppSettingsStore store;

  setUp(() {
    repository = FakePokemonRepository();
    store = InMemoryAppSettingsStore(
      const AppSettings(language: AppLanguage.es),
    );
  });
  tearDown(() => repository.controller.close());

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    appRouter.go(AppRoutes.catalog);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pokemonRepositoryProvider.overrideWithValue(repository),
          appSettingsStoreProvider.overrideWithValue(store),
        ],
        child: const PokedexApp(),
      ),
    );
    await tester.pump();
  }

  /// Unos cuadros: el catálogo deja un indicador girando, así que no hay
  /// `pumpAndSettle`.
  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.text('Siguiente'));
    await frames(tester);
  }

  testWidgets('la primera vez sale antes del catálogo y se recorre entera', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(CatalogPage), findsNothing);
    expect(find.text('Tu Pokédex, también sin conexión'), findsOneWidget);
    expect(find.bySemanticsLabel('Paso 1 de 4'), findsOneWidget);
    expect(find.text('Atrás'), findsNothing);

    await next(tester);
    // Los cuatro estados del indicador, con sus nombres de verdad.
    for (final state in [
      'En línea',
      'Sincronizando',
      'Sin conexión',
      'Servicio no disponible',
    ]) {
      expect(find.text(state), findsOneWidget, reason: state);
    }
    expect(find.bySemanticsLabel('Paso 2 de 4'), findsOneWidget);

    await tester.tap(find.text('Atrás'));
    await frames(tester);
    expect(find.text('Tu Pokédex, también sin conexión'), findsOneWidget);

    await next(tester);
    await next(tester);
    expect(find.text('Favoritos, Pokémon Card y trivia'), findsOneWidget);
    await next(tester);
    expect(find.text('Hazla tuya'), findsOneWidget);
    expect(find.text('Omitir'), findsNothing);
    expect(store.read().onboardingSeen, isFalse);

    await tester.tap(find.text('Empezar'));
    await frames(tester);
    expect(find.byType(CatalogPage), findsOneWidget);
    expect(store.read().onboardingSeen, isTrue);
  });

  testWidgets('«Omitir» va directo al catálogo y no vuelve a salir', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Omitir'));
    await frames(tester);
    expect(find.byType(CatalogPage), findsOneWidget);
    expect(store.read().onboardingSeen, isTrue);

    // Siguiente arranque, con lo guardado.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester);
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(CatalogPage), findsOneWidget);
  });

  testWidgets('se desliza entre pasos', (tester) async {
    await pumpApp(tester);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await frames(tester);
    expect(find.bySemanticsLabel('Paso 2 de 4'), findsOneWidget);
  });

  testWidgets('el idioma y el tema del último paso se aplican al momento', (
    tester,
  ) async {
    await pumpApp(tester);
    for (var i = 0; i < 3; i++) {
      await next(tester);
    }
    await tester.tap(find.text('English'));
    await frames(tester);
    expect(find.text('Make it yours'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await frames(tester);
    expect(
      Theme.of(tester.element(find.byType(OnboardingPage))).brightness,
      Brightness.dark,
    );
    expect(
      store.read(),
      const AppSettings(themeMode: ThemeMode.dark, language: AppLanguage.en),
    );
  });

  testWidgets('se vuelve a abrir desde Ajustes', (tester) async {
    store = InMemoryAppSettingsStore(
      const AppSettings(language: AppLanguage.es, onboardingSeen: true),
    );
    await pumpApp(tester);
    appRouter.go(ajustesRoute);
    await frames(tester);

    await tester.tap(find.text('Ver la introducción'));
    await frames(tester);
    expect(find.byType(OnboardingPage), findsOneWidget);

    await tester.tap(find.text('Omitir'));
    await frames(tester);
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(AjustesPage), findsOneWidget);
  });

  group('accesibilidad (RNF-ACC)', () {
    Future<void> pumpOnboarding(
      WidgetTester tester, {
      required ThemeMode themeMode,
      double textScale = 1,
      Size size = const Size(412, 915),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appSettingsStoreProvider.overrideWithValue(store)],
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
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
            home: OnboardingPage(onDone: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> nextStep(WidgetTester tester) async {
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('cada paso cumple contraste, 48 dp y etiquetas '
          '(${mode.name})', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpOnboarding(tester, themeMode: mode);
        for (var step = 0; step < OnboardingPage.steps; step++) {
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          if (step < OnboardingPage.steps - 1) await nextStep(tester);
        }
        handle.dispose();
      });
    }

    testWidgets('con el texto al 200 % ningún paso desborda', (tester) async {
      await pumpOnboarding(
        tester,
        themeMode: ThemeMode.light,
        textScale: 2,
        size: const Size(360, 740),
      );
      for (var step = 0; step < OnboardingPage.steps; step++) {
        expect(tester.takeException(), isNull, reason: 'paso ${step + 1}');
        if (step < OnboardingPage.steps - 1) await nextStep(tester);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('con «quitar animaciones» cambia de paso sin animar', (
      tester,
    ) async {
      await pumpOnboarding(tester, themeMode: ThemeMode.light);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pump();
      await tester.tap(find.text('Siguiente'));
      await tester.pump();
      // Sin ningún cuadro de animación ya está en el paso 2.
      expect(find.bySemanticsLabel('Paso 2 de 4'), findsOneWidget);
    });
  });
}
