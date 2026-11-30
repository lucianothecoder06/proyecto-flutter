import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/favorites_providers.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/presentation/pages/pokemon_detail_page.dart';
import 'package:pokedex/features/pokemon/presentation/providers/share_provider.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/detail_header.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/pokemon_card.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/stats_view.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/favorite_star.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/motion.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_tile.dart';
import 'package:pokedex/l10n/l10n.dart';

import '../../../accessibility_test.dart' show a11yDetail;
import 'detail_and_favorites_pages_test.dart'
    show FakeDetailRepository, FakeFavorites, bulbasaur;

void main() {
  group('RF-COM-01: Pokémon Card', () {
    late FakeDetailRepository repository;
    late List<SharedImage> shared;

    setUp(() {
      repository = FakeDetailRepository();
      shared = [];
    });
    tearDown(() => repository.close());

    Future<void> pumpDetail(WidgetTester tester, PokemonDetail detail) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pokemonRepositoryProvider.overrideWithValue(repository),
            favoritesRepositoryProvider.overrideWithValue(FakeFavorites()),
            shareImageProvider.overrideWithValue(
              (image) async => shared.add(image),
            ),
          ],
          child: const MaterialApp(home: PokemonDetailPage(pokemonId: 1)),
        ),
      );
      repository.detail.add(detail);
      await tester.pump();
    }

    Future<void> openCard(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Pokémon Card'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('la ficha abre la tarjeta con sus datos', (tester) async {
      await pumpDetail(tester, a11yDetail());
      await openCard(tester);

      final card = find.byType(PokemonCard);
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('Bulbasaur')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('PS')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Planta')),
        findsOneWidget,
      );
      // Para el lector de pantalla la tarjeta es una sola imagen.
      expect(
        find.bySemanticsLabel(RegExp(r'^Pokémon Card de Bulbasaur, #0001')),
        findsOneWidget,
      );
    });

    testWidgets('«Compartir imagen» manda un PNG de la tarjeta', (
      tester,
    ) async {
      await pumpDetail(tester, a11yDetail());
      await openCard(tester);

      await tester.tap(find.text('Compartir imagen'));
      // Pintar la imagen es trabajo real del motor, fuera del reloj falso.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();

      expect(shared, hasLength(1));
      final image = shared.single;
      expect(image.fileName, 'pokemon-card-0001.png');
      expect(image.text, 'Bulbasaur en mi Pokédex');
      // Firma PNG: 89 50 4E 47.
      expect(image.png.take(4), [0x89, 0x50, 0x4E, 0x47]);
      // 320 × 448 a 3×: el ancho va en los bytes 16 a 19 del PNG.
      final width = image.png.buffer.asByteData().getUint32(16);
      expect(width, (PokemonCard.width * PokemonCardSheet.pixelRatio).round());
    });

    testWidgets('en inglés', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: PokemonCard(detail: a11yDetail())),
        ),
      );
      expect(find.text('HP'), findsOneWidget);
      expect(find.text('Grass'), findsOneWidget);
      expect(find.text('Pokédex · data from PokeAPI'), findsOneWidget);
    });
  });

  group('RF-COM-02: Hero entre catálogo y ficha', () {
    testWidgets('la fila y la cabecera comparten la etiqueta del Hero', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: PokemonTile(pokemon: bulbasaur)),
        ),
      );
      final tileHero = tester.widget<Hero>(find.byType(Hero));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DetailHeader(
              detail: const PokemonDetail(pokemon: bulbasaur),
              accent: Colors.green,
              shiny: false,
              onShinyChanged: (_) {},
            ),
          ),
        ),
      );
      final headerHero = tester.widget<Hero>(find.byType(Hero));

      expect(tileHero.tag, pokemonHeroTag(1));
      expect(headerHero.tag, tileHero.tag);
    });

    testWidgets('al abrir la ficha la imagen vuela de la fila a la cabecera', (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          home: const Scaffold(body: PokemonTile(pokemon: bulbasaur)),
        ),
      );
      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              body: DetailHeader(
                detail: const PokemonDetail(pokemon: bulbasaur),
                accent: Colors.green,
                shiny: false,
                onShinyChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // A mitad del vuelo la imagen está en la capa del Navigator, fuera de
      // las dos pantallas, con un tamaño entre el de la fila y el de la
      // cabecera.
      final flying = find.descendant(
        of: find.byType(Overlay),
        matching: find.byWidgetPredicate(
          (w) => w is Hero && w.tag == pokemonHeroTag(1),
        ),
      );
      expect(flying, findsWidgets);
      final sizes = tester
          .renderObjectList<RenderBox>(
            find.byWidgetPredicate(
              (w) => w is SizedBox && w.width != null && w.width == w.height,
            ),
          )
          .map((b) => b.size.width);
      expect(sizes.any((w) => w > 56 && w < 200), isTrue, reason: '$sizes');

      await tester.pumpAndSettle();
      expect(find.byType(DetailHeader), findsOneWidget);
    });
  });

  group('RF-COM-03: microinteracciones', () {
    Future<void> pumpStar(
      WidgetTester tester, {
      required bool isFavorite,
      bool disableAnimations = false,
    }) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: Center(child: FavoriteStarIcon(isFavorite: isFavorite)),
        ),
      ),
    );

    double scale(WidgetTester tester) => tester
        .widget<ScaleTransition>(find.byType(ScaleTransition))
        .scale
        .value;

    testWidgets('la estrella da un salto al marcarse', (tester) async {
      await pumpStar(tester, isFavorite: false);
      await pumpStar(tester, isFavorite: true);
      await tester.pump(const Duration(milliseconds: 140));
      expect(scale(tester), greaterThan(1.2));
      await tester.pumpAndSettle();
      expect(scale(tester), 1);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    });

    testWidgets('al quitarse no salta', (tester) async {
      await pumpStar(tester, isFavorite: true);
      await pumpStar(tester, isFavorite: false);
      await tester.pump(const Duration(milliseconds: 140));
      expect(scale(tester), 1);
    });

    testWidgets('con «quitar animaciones» del sistema no salta', (
      tester,
    ) async {
      await pumpStar(tester, isFavorite: false, disableAnimations: true);
      await pumpStar(tester, isFavorite: true, disableAnimations: true);
      await tester.pump(const Duration(milliseconds: 140));
      expect(scale(tester), 1);
    });

    testWidgets('las barras de estadísticas se llenan al aparecer', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: StatsView(stats: a11yDetail().stats)),
        ),
      );
      double firstBar() => tester
          .widgetList<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          )
          .first
          .value!;

      expect(firstBar(), 0);
      await tester.pump(const Duration(milliseconds: 300));
      expect(firstBar(), inExclusiveRange(0, 45 / StatsView.maxStat));
      await tester.pumpAndSettle();
      expect(firstBar(), closeTo(45 / StatsView.maxStat, 0.001));
    });
  });
}
