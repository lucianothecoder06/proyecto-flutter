import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/trivia.dart';
import 'package:pokedex/features/pokemon/domain/trivia_round_builder.dart';
import 'package:pokedex/features/pokemon/domain/trivia_rules.dart';

Pokemon mon(int id, {bool isDefault = true}) => Pokemon(
  id: id,
  name: 'mon$id',
  dexNumber: id,
  generationId: 1,
  isDefault: isDefault,
  types: const [PokemonType(id: 1, name: 'normal')],
);

TriviaAnswer hit({int ms = 5000}) => TriviaAnswer(
  questionPokemonId: 1,
  chosenId: 1,
  timeTakenMilliseconds: ms,
  points: TriviaRules.scoreFor(
    correct: true,
    timeTakenMilliseconds: ms,
    timeLimitMilliseconds: TriviaRules.timeLimitMilliseconds,
  ),
);

const miss = TriviaAnswer(
  questionPokemonId: 1,
  chosenId: 2,
  timeTakenMilliseconds: 5000,
  points: 0,
);

TriviaRound round(List<TriviaAnswer> answers, {TriviaLanguage? language}) =>
    TriviaRound(
      language: language ?? TriviaLanguage.es,
      answers: answers,
      playedAt: DateTime(2026, 11, 28),
    );

void main() {
  group('buildTriviaRound (RF-TRV-01)', () {
    final catalog = [for (var i = 1; i <= 30; i++) mon(i)];

    test('10 preguntas de 4 opciones, sin repetir respuesta', () {
      final questions = buildTriviaRound(catalog, random: Random(1));

      expect(questions, hasLength(TriviaRules.questionsPerRound));
      expect(questions.map((q) => q.answer.id).toSet(), hasLength(10));
      for (final q in questions) {
        expect(q.options, hasLength(TriviaRules.optionsPerQuestion));
        expect(q.options, contains(q.answer));
        expect(q.options.map((p) => p.name).toSet(), hasLength(4));
      }
    });

    test('la misma semilla da la misma partida', () {
      List<int> ids(int seed) => buildTriviaRound(
        catalog,
        random: Random(seed),
      ).map((q) => q.answer.id).toList();

      expect(ids(7), ids(7));
    });

    test('no usa formas alternativas', () {
      final withForms = [
        ...catalog,
        for (var i = 100; i < 200; i++) mon(i, isDefault: false),
      ];
      final questions = buildTriviaRound(withForms, random: Random(3));

      expect(
        questions.expand((q) => q.options).every((p) => p.isDefault),
        isTrue,
      );
    });

    test('con menos Pokémon que opciones no se puede armar', () {
      expect(() => buildTriviaRound([mon(1), mon(2)]), throwsArgumentError);
    });
  });

  group('logros y sus umbrales (RF-TRV-04)', () {
    Set<TriviaAchievement> earned(
      TriviaRound r, {
      int rounds = 1,
      Set<TriviaLanguage> languages = const {TriviaLanguage.es},
    }) => TriviaAchievementRules.earnedBy(
      r,
      roundsPlayed: rounds,
      languagesPlayed: languages,
    );

    test('la primera partida da «Primera partida» aunque se falle todo', () {
      expect(earned(round(List.filled(10, miss))), {
        TriviaAchievement.firstRound,
      });
    });

    test('«Ojo de halcón» desde 7 aciertos, no con 6', () {
      final six = round([...List.filled(6, hit()), ...List.filled(4, miss)]);
      final seven = round([...List.filled(7, hit()), ...List.filled(3, miss)]);

      expect(earned(six), isNot(contains(TriviaAchievement.sharpEye)));
      expect(earned(seven), contains(TriviaAchievement.sharpEye));
    });

    test('«Ronda perfecta» solo con todo acertado', () {
      expect(
        earned(round(List.filled(10, hit()))),
        contains(TriviaAchievement.perfectRound),
      );
      expect(
        earned(round([...List.filled(9, hit()), miss])),
        isNot(contains(TriviaAchievement.perfectRound)),
      );
    });

    test('«Relámpago»: 5 aciertos de menos de 3 s', () {
      final four = round([
        ...List.filled(4, hit(ms: 2999)),
        hit(ms: 3000),
        ...List.filled(5, miss),
      ]);
      final five = round([
        ...List.filled(5, hit(ms: 2999)),
        ...List.filled(5, miss),
      ]);

      expect(earned(four), isNot(contains(TriviaAchievement.speedster)));
      expect(earned(five), contains(TriviaAchievement.speedster));
    });

    test('«Maestro Pokémon» desde 1200 puntos', () {
      // 10 aciertos a los 6 s: 100 + 30 = 130 cada uno → 1300.
      final high = round(List.filled(10, hit(ms: 6000)));
      // 10 aciertos a los 12 s: 100 + 10 = 110 cada uno → 1100.
      final low = round(List.filled(10, hit(ms: 12000)));

      expect(high.score, 1300);
      expect(earned(high), contains(TriviaAchievement.highScore));
      expect(low.score, 1100);
      expect(earned(low), isNot(contains(TriviaAchievement.highScore)));
    });

    test('«Veterano» a las 10 partidas y «Bilingüe» con los dos idiomas', () {
      final r = round([miss]);
      expect(earned(r, rounds: 9), isNot(contains(TriviaAchievement.veteran)));
      expect(earned(r, rounds: 10), contains(TriviaAchievement.veteran));
      expect(
        earned(r, languages: TriviaLanguage.values.toSet()),
        contains(TriviaAchievement.bilingual),
      );
    });

    test('los códigos guardados vuelven al mismo logro', () {
      for (final a in TriviaAchievement.values) {
        expect(TriviaAchievement.fromCode(a.code), a);
      }
      expect(TriviaAchievement.fromCode('no_existe'), isNull);
    });
  });
}
