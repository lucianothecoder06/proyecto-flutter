import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/app/app.dart';
import 'package:pokedex/core/settings/ajustes_page.dart';
import 'package:pokedex/core/settings/app_settings.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/pokemon/presentation/catalog_page_test.dart';

void main() {
  group('ajustes guardados (RF-COM-05 · RF-COM-06)', () {
    test('se guardan y se vuelven a leer', () async {
      SharedPreferences.setMockInitialValues({});
      final store = SharedPreferencesAppSettingsStore(
        await SharedPreferences.getInstance(),
      );
      expect(store.read(), const AppSettings());

      await store.write(
        const AppSettings(themeMode: ThemeMode.dark, language: AppLanguage.en),
      );
      final again = SharedPreferencesAppSettingsStore(
        await SharedPreferences.getInstance(),
      );
      expect(
        again.read(),
        const AppSettings(themeMode: ThemeMode.dark, language: AppLanguage.en),
      );
    });

    test('un valor desconocido vuelve a «Sistema»', () async {
      SharedPreferences.setMockInitialValues({
        'app.themeMode': 'sepia',
        'app.language': 'fr',
      });
      final store = SharedPreferencesAppSettingsStore(
        await SharedPreferences.getInstance(),
      );
      expect(store.read(), const AppSettings());
    });

    test('«Sistema» elige inglés solo si el teléfono está en inglés', () {
      expect(resolveAppLocale(const Locale('en', 'US')), const Locale('en'));
      expect(resolveAppLocale(const Locale('es', 'MX')), const Locale('es'));
      expect(resolveAppLocale(const Locale('fr')), const Locale('es'));
      expect(resolveAppLocale(null), const Locale('es'));
    });
  });

  group('la app sigue los ajustes', () {
    late FakePokemonRepository repository;

    setUp(() => repository = FakePokemonRepository());
    tearDown(() => repository.controller.close());

    Future<ProviderContainer> pumpApp(
      WidgetTester tester,
      AppSettings settings,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pokemonRepositoryProvider.overrideWithValue(repository),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(settings.copyWith(onboardingSeen: true)),
            ),
          ],
          child: const PokedexApp(),
        ),
      );
      await tester.pump();
      return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
    }

    Brightness brightness(WidgetTester tester) =>
        Theme.of(tester.element(find.byType(Scaffold))).brightness;

    testWidgets('tema oscuro e inglés', (tester) async {
      await pumpApp(
        tester,
        const AppSettings(themeMode: ThemeMode.dark, language: AppLanguage.en),
      );
      expect(brightness(tester), Brightness.dark);
      expect(find.byTooltip('Favorites'), findsOneWidget);
      expect(find.byTooltip('Settings'), findsOneWidget);
    });

    testWidgets('tema claro y español', (tester) async {
      await pumpApp(
        tester,
        const AppSettings(themeMode: ThemeMode.light, language: AppLanguage.es),
      );
      expect(brightness(tester), Brightness.light);
      expect(find.byTooltip('Favoritos'), findsOneWidget);
    });

    testWidgets('cambiar el ajuste cambia la app al momento', (tester) async {
      final container = await pumpApp(
        tester,
        const AppSettings(themeMode: ThemeMode.light, language: AppLanguage.es),
      );
      await container
          .read(appSettingsProvider.notifier)
          .setThemeMode(ThemeMode.dark);
      await container
          .read(appSettingsProvider.notifier)
          .setLanguage(AppLanguage.en);
      // El catálogo sigue cargando (indicador girando): sin pumpAndSettle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(brightness(tester), Brightness.dark);
      expect(find.byTooltip('Favorites'), findsOneWidget);
    });
  });

  testWidgets('Ajustes: elegir tema e idioma', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = InMemoryAppSettingsStore(
      const AppSettings(language: AppLanguage.es),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appSettingsStoreProvider.overrideWithValue(store)],
        child: Consumer(
          builder: (context, ref, _) {
            final settings = ref.watch(appSettingsProvider);
            return MaterialApp(
              themeMode: settings.themeMode,
              darkTheme: ThemeData(brightness: Brightness.dark),
              locale: settings.language.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const AjustesPage(),
            );
          },
        ),
      ),
    );

    expect(find.text('Ajustes'), findsOneWidget);
    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();
    expect(store.read().themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byType(AjustesPage))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(store.read().language, AppLanguage.en);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
  });
}
