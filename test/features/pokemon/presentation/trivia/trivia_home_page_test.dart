import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/connectivity/connectivity_providers.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/data/trivia_providers.dart';
import 'package:pokedex/features/pokemon/presentation/trivia/trivia_home_page.dart';

import '../catalog_page_test.dart' show FakePokemonRepository;
import '../data_status_indicator_test.dart' show FakeMonitor;
import 'trivia_pages_test.dart' show FakeTriviaRepository;

void main() {
  late FakeTriviaRepository trivia;

  setUp(() => trivia = FakeTriviaRepository());

  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          triviaRepositoryProvider.overrideWithValue(trivia),
          pokemonRepositoryProvider.overrideWithValue(FakePokemonRepository()),
          connectivityMonitorProvider.overrideWithValue(FakeMonitor()),
        ],
        child: const MaterialApp(home: TriviaHomePage()),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  FilledButton playButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.ancestor(of: find.text('Jugar'), matching: find.byType(FilledButton)),
  );

  testWidgets('con datos suficientes se puede jugar', (tester) async {
    await pumpHome(tester);

    expect(playButton(tester).onPressed, isNotNull);
    expect(find.textContaining('al menos 151'), findsNothing);
  });

  testWidgets('sin datos suficientes avisa y no deja jugar (RF-TRV-05)', (
    tester,
  ) async {
    trivia.enough = false;
    await pumpHome(tester);

    expect(playButton(tester).onPressed, isNull);
    expect(find.textContaining('al menos 151'), findsOneWidget);
  });

  testWidgets('elegir English cambia los textos (RF-TRV-06)', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('English'));
    await tester.pump();

    expect(find.text("Who's that Pokémon?"), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Ranking and achievements'), findsOneWidget);
    expect(find.textContaining('15 seconds each'), findsOneWidget);
  });
}
