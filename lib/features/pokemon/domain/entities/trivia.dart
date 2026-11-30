import 'pokemon.dart';

/// Idioma de una partida de trivia (RF-TRV-06). El código es el que se
/// guarda en la base (`trivia_result.language`).
enum TriviaLanguage {
  es,
  en;

  /// Idioma guardado, o español si el código no se conoce.
  static TriviaLanguage fromCode(String code) =>
      values.firstWhere((l) => l.name == code, orElse: () => es);
}

/// Una silueta y sus opciones (RF-TRV-01). [options] ya viene barajada e
/// incluye a [answer].
class TriviaQuestion {
  const TriviaQuestion({required this.answer, required this.options});

  final Pokemon answer;
  final List<Pokemon> options;
}

/// Respuesta a una pregunta. [chosenId] es `null` si se acabó el tiempo.
class TriviaAnswer {
  const TriviaAnswer({
    required this.questionPokemonId,
    required this.chosenId,
    required this.timeTakenMilliseconds,
    required this.points,
  });

  final int questionPokemonId;
  final int? chosenId;
  final int timeTakenMilliseconds;

  /// Puntos de esta respuesta según `TriviaRules.scoreFor`.
  final int points;

  bool get correct => chosenId == questionPokemonId;
  bool get timedOut => chosenId == null;
}

/// Partida terminada, lista para guardar.
class TriviaRound {
  const TriviaRound({
    required this.language,
    required this.answers,
    required this.playedAt,
  });

  final TriviaLanguage language;
  final List<TriviaAnswer> answers;
  final DateTime playedAt;

  int get questionCount => answers.length;
  int get correctCount => answers.where((a) => a.correct).length;
  int get score => answers.fold(0, (sum, a) => sum + a.points);
}

/// Partida guardada, como la muestra el ranking local (RF-TRV-03).
class TriviaResult {
  const TriviaResult({
    required this.id,
    required this.correctCount,
    required this.questionCount,
    required this.score,
    required this.language,
    required this.playedAt,
  });

  final int id;
  final int correctCount;
  final int questionCount;
  final int score;
  final TriviaLanguage language;
  final DateTime playedAt;
}

/// Resultado de guardar una partida: su id y los logros que se ganaron por
/// primera vez con ella.
class SavedTriviaRound {
  const SavedTriviaRound({required this.resultId, required this.unlocked});

  final int resultId;
  final List<TriviaAchievement> unlocked;
}

/// Logros visuales (RF-TRV-04). Los umbrales están en
/// [TriviaAchievementRules]; [code] es lo que se guarda en la base y no
/// cambia aunque cambie el texto.
enum TriviaAchievement {
  firstRound('first_round'),
  sharpEye('sharp_eye'),
  perfectRound('perfect_round'),
  speedster('speedster'),
  highScore('high_score'),
  veteran('veteran'),
  bilingual('bilingual');

  const TriviaAchievement(this.code);

  final String code;

  static TriviaAchievement? fromCode(String code) {
    for (final a in values) {
      if (a.code == code) return a;
    }
    return null;
  }
}

/// Umbrales de los logros (RF-TRV-04). Son la única fuente: la pantalla de
/// logros y el README los citan de aquí.
///
/// | Logro | Umbral |
/// |---|---|
/// | Primera partida | terminar 1 partida |
/// | Ojo de halcón | [sharpEyeMinCorrect] aciertos o más en una partida |
/// | Ronda perfecta | acertar todas las preguntas de una partida |
/// | Relámpago | [speedsterFastAnswers] aciertos en menos de [speedsterMaxMilliseconds] ms en una partida |
/// | Maestro Pokémon | [highScoreMinPoints] puntos o más en una partida |
/// | Veterano | [veteranRounds] partidas terminadas |
/// | Bilingüe | al menos una partida en cada idioma |
abstract final class TriviaAchievementRules {
  static const sharpEyeMinCorrect = 7;
  static const speedsterFastAnswers = 5;
  static const speedsterMaxMilliseconds = 3000;
  static const highScoreMinPoints = 1200;
  static const veteranRounds = 10;

  /// Logros que cumple [round]. [roundsPlayed] y [languagesPlayed] incluyen
  /// ya a [round].
  static Set<TriviaAchievement> earnedBy(
    TriviaRound round, {
    required int roundsPlayed,
    required Set<TriviaLanguage> languagesPlayed,
  }) {
    final fast = round.answers
        .where(
          (a) =>
              a.correct && a.timeTakenMilliseconds < speedsterMaxMilliseconds,
        )
        .length;
    return {
      if (roundsPlayed >= 1) TriviaAchievement.firstRound,
      if (round.correctCount >= sharpEyeMinCorrect) TriviaAchievement.sharpEye,
      if (round.questionCount > 0 && round.correctCount == round.questionCount)
        TriviaAchievement.perfectRound,
      if (fast >= speedsterFastAnswers) TriviaAchievement.speedster,
      if (round.score >= highScoreMinPoints) TriviaAchievement.highScore,
      if (roundsPlayed >= veteranRounds) TriviaAchievement.veteran,
      if (languagesPlayed.containsAll(TriviaLanguage.values))
        TriviaAchievement.bilingual,
    };
  }
}
