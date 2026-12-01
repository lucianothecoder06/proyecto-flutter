/// Reglas de la trivia que no dependen de Flutter ni de la base (RF-TRV).
abstract final class TriviaRules {
  /// Preguntas por partida (RF-TRV-01).
  static const questionsPerRound = 10;

  /// Opciones de cada pregunta: el correcto y tres más (RF-TRV-01).
  static const optionsPerQuestion = 4;

  /// Tiempo límite para responder cada silueta (RF-TRV-02). Al agotarse,
  /// la pregunta cuenta como fallada y suma 0 puntos.
  static const timeLimitMilliseconds = 15000;

  /// Puntos máximos de una partida: todo acertado al instante.
  static const maxScorePerRound = questionsPerRound * 150;

  /// Pokémon que tiene que haber guardados en la base para jugar sin red
  /// (RF-TRV-05). Supuesto: la primera generación completa (151), para que
  /// las siluetas tengan variedad sin esperar a sincronizar todo.
  static const minimumLocalPokemon = 151;

  /// `true` si la base local tiene datos suficientes para armar una partida.
  static bool hasEnoughLocalData(int localPokemonCount) =>
      localPokemonCount >= minimumLocalPokemon;

  /// Puntos de una partida: 100 por acierto, más un bono de hasta 50 que baja
  /// con el tiempo que tardó en responder (RF-TRV-03). Supuesto: el bono es
  /// lineal entre [timeLimitMilliseconds] y 0.
  static int scoreFor({
    required bool correct,
    required int timeTakenMilliseconds,
    required int timeLimitMilliseconds,
  }) {
    if (!correct) return 0;
    final left = (timeLimitMilliseconds - timeTakenMilliseconds).clamp(
      0,
      timeLimitMilliseconds,
    );
    final bonus = timeLimitMilliseconds == 0
        ? 0
        : (50 * left ~/ timeLimitMilliseconds);
    return 100 + bonus;
  }
}
