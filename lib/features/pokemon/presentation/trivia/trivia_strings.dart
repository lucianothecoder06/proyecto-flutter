import '../../domain/entities/pokemon_type.dart';
import '../../domain/entities/trivia.dart';
import '../../domain/trivia_rules.dart';
import '../widgets/type_style.dart';

/// Textos de la trivia en español e inglés (RF-TRV-06). Toda la trivia
/// (inicio, partida, resultado, ranking y logros) sale de aquí, en el idioma
/// elegido al empezar.
///
/// Los nombres de los Pokémon no se traducen: PokeAPI los da en inglés y en
/// español son los mismos.
class TriviaStrings {
  const TriviaStrings(this.language);

  final TriviaLanguage language;

  bool get _es => language == TriviaLanguage.es;

  String get title => _es ? '¿Quién es ese Pokémon?' : "Who's that Pokémon?";
  String get menuTitle => 'Trivia';
  String get intro => _es
      ? 'Adivina el Pokémon por su silueta. '
            '${TriviaRules.questionsPerRound} preguntas, '
            '${TriviaRules.timeLimitMilliseconds ~/ 1000} segundos cada una. '
            'Cuanto antes respondas, más puntos.'
      : 'Guess the Pokémon from its silhouette. '
            '${TriviaRules.questionsPerRound} questions, '
            '${TriviaRules.timeLimitMilliseconds ~/ 1000} seconds each. '
            'The faster you answer, the more points you get.';
  String get languageLabel => _es ? 'Idioma' : 'Language';
  String get play => _es ? 'Jugar' : 'Play';
  String get ranking => _es ? 'Ranking y logros' : 'Ranking and achievements';
  String get checking =>
      _es ? 'Revisando los datos guardados…' : 'Checking saved data…';
  String get notEnoughData => _es
      ? 'Hacen falta al menos ${TriviaRules.minimumLocalPokemon} Pokémon '
            'guardados para jugar sin red. Espera a que se descargue más del '
            'catálogo.'
      : 'At least ${TriviaRules.minimumLocalPokemon} saved Pokémon are needed '
            'to play offline. Wait for more of the catalog to download.';
  String get loading => _es ? 'Preparando la partida…' : 'Getting ready…';

  String questionOf(int n, int total) =>
      _es ? 'Pregunta $n de $total' : 'Question $n of $total';
  String points(int score) => _es ? '$score puntos' : '$score points';
  String secondsLeft(int s) => _es ? '$s s' : '${s}s';
  String timeLeftSemantics(int s) =>
      _es ? 'Quedan $s segundos' : '$s seconds left';
  String get silhouette =>
      _es ? 'Silueta de un Pokémon' : 'Silhouette of a Pokémon';
  String hint(List<PokemonType> types, int generationId) {
    final names = types.map(typeName).join(' / ');
    final gen = generationLabels[generationId] ?? '$generationId';
    return _es ? 'Pista: $names · Gen $gen' : 'Hint: $names · Gen $gen';
  }

  String typeName(PokemonType type) {
    if (_es) return TypeStyle.spanishName(type);
    final name = TypeStyle.all[type.id]?.$1 ?? type.name;
    return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
  }

  String correct(int gained) =>
      _es ? '¡Correcto! +$gained' : 'Correct! +$gained';
  String wrong(String name) => _es ? 'Era $name' : 'It was $name';
  String timeUp(String name) =>
      _es ? 'Se acabó el tiempo. Era $name' : "Time's up. It was $name";
  String get next => _es ? 'Siguiente' : 'Next';
  String get seeResult => _es ? 'Ver resultado' : 'See results';
  String get saving => _es ? 'Guardando la partida…' : 'Saving the game…';
  String get saveFailed =>
      _es ? 'No se pudo guardar la partida.' : "Couldn't save the game.";
  String get retry => _es ? 'Reintentar' : 'Retry';

  String get resultTitle => _es ? 'Fin de la partida' : 'Game over';
  String correctOf(int correct, int total) =>
      _es ? '$correct de $total aciertos' : '$correct of $total correct';
  String get newAchievements => _es ? '¡Logros nuevos!' : 'New achievements!';
  String get playAgain => _es ? 'Jugar otra vez' : 'Play again';
  String get exit => _es ? 'Salir' : 'Exit';

  String get bestRounds => _es ? 'Mejores partidas' : 'Best games';
  String get noRounds =>
      _es ? 'Aún no hay partidas. ¡Juega una!' : 'No games yet. Play one!';
  String get achievements => _es ? 'Logros' : 'Achievements';
  String unlockedCount(int n, int total) =>
      _es ? '$n de $total desbloqueados' : '$n of $total unlocked';
  String unlockedOn(DateTime at) =>
      _es ? 'Desbloqueado el ${date(at)}' : 'Unlocked on ${date(at)}';
  String get locked => _es ? 'Bloqueado' : 'Locked';

  /// 28/11/2026 en español, 11/28/2026 en inglés.
  String date(DateTime at) {
    String two(int n) => n.toString().padLeft(2, '0');
    return _es
        ? '${two(at.day)}/${two(at.month)}/${at.year}'
        : '${two(at.month)}/${two(at.day)}/${at.year}';
  }

  String languageName(TriviaLanguage l) => switch (l) {
    TriviaLanguage.es => 'Español',
    TriviaLanguage.en => 'English',
  };

  /// Nombre de cada logro.
  String achievementName(TriviaAchievement a) => switch (a) {
    TriviaAchievement.firstRound => _es ? 'Primera partida' : 'First game',
    TriviaAchievement.sharpEye => _es ? 'Ojo de halcón' : 'Sharp eye',
    TriviaAchievement.perfectRound => _es ? 'Ronda perfecta' : 'Perfect round',
    TriviaAchievement.speedster => _es ? 'Relámpago' : 'Lightning fast',
    TriviaAchievement.highScore => _es ? 'Maestro Pokémon' : 'Pokémon master',
    TriviaAchievement.veteran => _es ? 'Veterano' : 'Veteran',
    TriviaAchievement.bilingual => _es ? 'Bilingüe' : 'Bilingual',
  };

  /// Qué hay que hacer para ganarlo, con el umbral exacto (RF-TRV-04).
  String achievementRule(TriviaAchievement a) {
    const fastSeconds = TriviaAchievementRules.speedsterMaxMilliseconds ~/ 1000;
    return switch (a) {
      TriviaAchievement.firstRound =>
        _es ? 'Termina tu primera partida.' : 'Finish your first game.',
      TriviaAchievement.sharpEye =>
        _es
            ? 'Acierta ${TriviaAchievementRules.sharpEyeMinCorrect} o más en una partida.'
            : 'Get ${TriviaAchievementRules.sharpEyeMinCorrect} or more right in one game.',
      TriviaAchievement.perfectRound =>
        _es
            ? 'Acierta las ${TriviaRules.questionsPerRound} de una partida.'
            : 'Get all ${TriviaRules.questionsPerRound} right in one game.',
      TriviaAchievement.speedster =>
        _es
            ? 'Acierta ${TriviaAchievementRules.speedsterFastAnswers} en menos de $fastSeconds s '
                  'cada una, en una partida.'
            : 'Get ${TriviaAchievementRules.speedsterFastAnswers} right in under $fastSeconds s '
                  'each, in one game.',
      TriviaAchievement.highScore =>
        _es
            ? 'Consigue ${TriviaAchievementRules.highScoreMinPoints} puntos o más en una partida.'
            : 'Score ${TriviaAchievementRules.highScoreMinPoints} points or more in one game.',
      TriviaAchievement.veteran =>
        _es
            ? 'Termina ${TriviaAchievementRules.veteranRounds} partidas.'
            : 'Finish ${TriviaAchievementRules.veteranRounds} games.',
      TriviaAchievement.bilingual =>
        _es
            ? 'Juega al menos una partida en español y otra en inglés.'
            : 'Play at least one game in Spanish and one in English.',
    };
  }
}
