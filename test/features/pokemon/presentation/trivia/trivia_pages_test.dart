import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/trivia_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/trivia.dart';
import 'package:pokedex/features/pokemon/domain/repositories/trivia_repository.dart';
import 'package:pokedex/features/pokemon/domain/trivia_rules.dart';
import 'package:pokedex/features/pokemon/presentation/trivia/trivia_game_controller.dart';
import 'package:pokedex/features/pokemon/presentation/trivia/trivia_game_page.dart';
import 'package:pokedex/features/pokemon/presentation/trivia/trivia_ranking_page.dart';

/// Trivia en memoria: la prueba decide si hay datos y ve lo que se guarda.
class FakeTriviaRepository implements TriviaRepository {
  var enough = true;
  final saved = <TriviaRound>[];
  var unlockOnSave = <TriviaAchievement>[TriviaAchievement.firstRound];
  final ranking = StreamController<List<TriviaResult>>.broadcast();
  final achievements =
      StreamController<Map<TriviaAchievement, DateTime>>.broadcast();

  @override
  Future<bool> hasEnoughLocalData() async => enough;

  @override
  Future<List<Pokemon>> loadPool() async => [
    for (var i = 1; i <= 20; i++)
      Pokemon(
        id: i,
        name: 'mon$i',
        dexNumber: i,
        generationId: 1,
        types: const [PokemonType(id: 13, name: 'electric')],
      ),
  ];

  @override
  Future<SavedTriviaRound> saveRound(TriviaRound round) async {
    saved.add(round);
    return SavedTriviaRound(resultId: saved.length, unlocked: unlockOnSave);
  }

  @override
  Stream<List<TriviaResult>> watchRanking({int limit = 10}) => ranking.stream;

  @override
  Stream<Map<TriviaAchievement, DateTime>> watchAchievements() =>
      achievements.stream;
}

class FixedLanguage extends TriviaLanguageNotifier {
  FixedLanguage(this.language);

  final TriviaLanguage language;

  @override
  TriviaLanguage build() => language;
}

void main() {
  late FakeTriviaRepository repository;

  setUp(() => repository = FakeTriviaRepository());

  Future<ProviderContainer> pumpGame(
    WidgetTester tester, {
    TriviaLanguage language = TriviaLanguage.es,
  }) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // ProviderScope y no un contenedor suelto: al desmontar el árbol se
    // cierra con él, como en la app, y el temporizador de la partida
    // también.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          triviaRepositoryProvider.overrideWithValue(repository),
          triviaRandomProvider.overrideWithValue(Random(42)),
          triviaLanguageProvider.overrideWith(() => FixedLanguage(language)),
        ],
        child: const MaterialApp(home: TriviaGamePage()),
      ),
    );
    await tester.pump();
    await tester.pump();
    return ProviderScope.containerOf(
      tester.element(find.byType(TriviaGamePage)),
    );
  }

  TriviaGameState game(ProviderContainer c) => c.read(triviaGameProvider);

  String answerName(ProviderContainer c) {
    final name = game(c).question.answer.name;
    return name[0].toUpperCase() + name.substring(1);
  }

  Finder option(String name) => find.widgetWithText(FilledButton, name).first;

  testWidgets('RF-TRV-01: silueta, pregunta y cuatro opciones', (tester) async {
    final c = await pumpGame(tester);

    expect(find.text('¿Quién es ese Pokémon?'), findsOneWidget);
    expect(find.text('Pregunta 1 de 10'), findsOneWidget);
    expect(find.byType(ColorFiltered), findsOneWidget, reason: 'silueta');
    expect(find.text('Pista: Eléctrico · Gen I'), findsOneWidget);
    for (final p in game(c).question.options) {
      expect(
        find.text(p.name[0].toUpperCase() + p.name.substring(1)),
        findsOneWidget,
      );
    }
    expect(find.bySemanticsLabel('Silueta de un Pokémon'), findsOneWidget);
  });

  testWidgets('RF-TRV-02: acertar rápido suma puntos y revela', (tester) async {
    final c = await pumpGame(tester);

    await tester.pump(const Duration(seconds: 3));
    await tester.tap(option(answerName(c)));
    await tester.pump();

    // 3 s de 15: 100 + 50 × 12/15 = 140.
    expect(game(c).score, 140);
    expect(find.text('¡Correcto! +140'), findsOneWidget);
    expect(find.text('140 puntos'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ColorFiltered), findsNothing, reason: 'revelado');
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('RF-TRV-02: equivocarse marca la correcta y no suma', (
    tester,
  ) async {
    final c = await pumpGame(tester);
    final wrong = game(c).question.options
        .firstWhere((p) => p.id != game(c).question.answer.id);

    await tester.tap(
      option(wrong.name[0].toUpperCase() + wrong.name.substring(1)),
    );
    await tester.pump();

    expect(game(c).score, 0);
    expect(find.text('Era ${answerName(c)}'), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('RF-TRV-02: al acabarse el tiempo cuenta como fallo', (
    tester,
  ) async {
    final c = await pumpGame(tester);
    expect(find.text('15 s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
    expect(find.text('5 s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(game(c).phase, TriviaPhase.feedback);
    expect(game(c).lastAnswer!.timedOut, isTrue);
    expect(
      find.text('Se acabó el tiempo. Era ${answerName(c)}'),
      findsOneWidget,
    );

    // Ya no se puede responder tarde.
    await tester.tap(option(answerName(c)), warnIfMissed: false);
    await tester.pump();
    expect(game(c).score, 0);
  });

  testWidgets('partida completa: guarda las 10 y muestra resultado y logros', (
    tester,
  ) async {
    final c = await pumpGame(tester);

    for (var i = 0; i < TriviaRules.questionsPerRound; i++) {
      await tester.tap(option(answerName(c)));
      await tester.pump();
      await tester.tap(
        find.text(
          i == TriviaRules.questionsPerRound - 1
              ? 'Ver resultado'
              : 'Siguiente',
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    expect(repository.saved.single.answers, hasLength(10));
    expect(repository.saved.single.language, TriviaLanguage.es);
    expect(find.text('Fin de la partida'), findsOneWidget);
    expect(find.text('10 de 10 aciertos'), findsOneWidget);
    expect(find.text('1500 puntos'), findsOneWidget);
    expect(find.text('¡Logros nuevos!'), findsOneWidget);
    expect(find.text('Primera partida'), findsOneWidget);

    await tester.tap(find.text('Jugar otra vez'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Pregunta 1 de 10'), findsOneWidget);
    expect(game(c).score, 0);
  });

  testWidgets('RF-TRV-06: en inglés toda la partida cambia de idioma', (
    tester,
  ) async {
    final c = await pumpGame(tester, language: TriviaLanguage.en);

    expect(find.text("Who's that Pokémon?"), findsOneWidget);
    expect(find.text('Question 1 of 10'), findsOneWidget);
    expect(find.text('Hint: Electric · Gen I'), findsOneWidget);

    await tester.pump(const Duration(seconds: 15));
    await tester.pump();
    expect(find.text("Time's up. It was ${answerName(c)}"), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('0 points'), findsOneWidget);
  });

  testWidgets('RF-TRV-05: sin datos locales suficientes no arranca', (
    tester,
  ) async {
    repository.enough = false;
    await pumpGame(tester);

    expect(find.textContaining('al menos 151 Pokémon'), findsOneWidget);
    expect(find.text('Pregunta 1 de 10'), findsNothing);
  });

  testWidgets('salir a mitad de pregunta detiene el tiempo', (tester) async {
    await pumpGame(tester);
    await tester.pump(const Duration(seconds: 2));

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    // Si el temporizador siguiera vivo, la prueba fallaría por timers
    // pendientes.
  });

  group('ranking y logros (RF-TRV-03 · RF-TRV-04)', () {
    Future<void> pumpRanking(
      WidgetTester tester, {
      TriviaLanguage language = TriviaLanguage.es,
    }) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: [triviaRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      container.read(triviaLanguageProvider.notifier).set(language);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: TriviaRankingPage()),
        ),
      );
      await tester.pump();
      repository.ranking.add([
        TriviaResult(
          id: 2,
          correctCount: 9,
          questionCount: 10,
          score: 1320,
          language: TriviaLanguage.en,
          playedAt: DateTime(2026, 11, 27),
        ),
        TriviaResult(
          id: 1,
          correctCount: 6,
          questionCount: 10,
          score: 800,
          language: TriviaLanguage.es,
          playedAt: DateTime(2026, 11, 26),
        ),
      ]);
      repository.achievements.add({
        TriviaAchievement.firstRound: DateTime(2026, 11, 26),
        TriviaAchievement.sharpEye: DateTime(2026, 11, 27),
      });
      await tester.pump();
    }

    testWidgets('mejores partidas en orden, con aciertos, fecha e idioma', (
      tester,
    ) async {
      await pumpRanking(tester);

      expect(find.text('1320 puntos'), findsOneWidget);
      expect(find.text('9 de 10 aciertos · 27/11/2026'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('1320 puntos')).dy,
        lessThan(tester.getTopLeft(find.text('800 puntos')).dy),
      );
    });

    testWidgets('todos los logros con su umbral; bloqueados con candado', (
      tester,
    ) async {
      await pumpRanking(tester);

      expect(find.text('2 de 7 desbloqueados'), findsOneWidget);
      expect(
        find.text(
          'Acierta 7 o más en una partida.\nDesbloqueado el 27/11/2026',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Consigue 1200 puntos o más en una partida.\nBloqueado'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.lock_outline), findsNWidgets(5));
    });

    testWidgets('en inglés (RF-TRV-06)', (tester) async {
      await pumpRanking(tester, language: TriviaLanguage.en);

      expect(find.text('Best games'), findsOneWidget);
      expect(find.text('1320 points'), findsOneWidget);
      expect(find.text('Lightning fast'), findsOneWidget);
      expect(
        find.text('Get 5 right in under 3 s each, in one game.\nLocked'),
        findsOneWidget,
      );
    });

    testWidgets('sin partidas lo dice', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [triviaRepositoryProvider.overrideWithValue(repository)],
          child: const MaterialApp(home: TriviaRankingPage()),
        ),
      );
      await tester.pump();
      repository.ranking.add([]);
      await tester.pump();

      expect(find.text('Aún no hay partidas. ¡Juega una!'), findsOneWidget);
    });
  });
}
