import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/domain/trivia_rules.dart';

void main() {
  group('TriviaRules.scoreFor', () {
    test('un fallo no da puntos, responda cuando responda', () {
      expect(
        TriviaRules.scoreFor(
          correct: false,
          timeTakenMilliseconds: 100,
          timeLimitMilliseconds: 10000,
        ),
        0,
      );
    });

    test('un acierto al instante da 150 puntos', () {
      expect(
        TriviaRules.scoreFor(
          correct: true,
          timeTakenMilliseconds: 0,
          timeLimitMilliseconds: 10000,
        ),
        150,
      );
    });

    test('un acierto sobre el límite da 100 puntos sin bono', () {
      expect(
        TriviaRules.scoreFor(
          correct: true,
          timeTakenMilliseconds: 10000,
          timeLimitMilliseconds: 10000,
        ),
        100,
      );
    });

    test('el bono baja de forma lineal con el tiempo', () {
      expect(
        TriviaRules.scoreFor(
          correct: true,
          timeTakenMilliseconds: 5000,
          timeLimitMilliseconds: 10000,
        ),
        125,
      );
    });

    test('un tiempo pasado del límite no da bono negativo', () {
      expect(
        TriviaRules.scoreFor(
          correct: true,
          timeTakenMilliseconds: 99999,
          timeLimitMilliseconds: 10000,
        ),
        100,
      );
    });

    test('con límite cero no divide entre cero', () {
      expect(
        TriviaRules.scoreFor(
          correct: true,
          timeTakenMilliseconds: 0,
          timeLimitMilliseconds: 0,
        ),
        100,
      );
    });
  });

  test('el umbral de datos locales es 151 (primera generación)', () {
    expect(TriviaRules.minimumLocalPokemon, 151);
    expect(TriviaRules.hasEnoughLocalData(150), isFalse);
    expect(TriviaRules.hasEnoughLocalData(151), isTrue);
  });
}
