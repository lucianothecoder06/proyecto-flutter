import '../entities/pokemon.dart';
import '../entities/trivia.dart';

/// Trivia de siluetas (RF-TRV). Todo sale de la base local, así que se juega
/// igual sin red (RF-TRV-05 · PA-11).
abstract interface class TriviaRepository {
  /// `true` si hay Pokémon guardados suficientes para jugar
  /// (`TriviaRules.minimumLocalPokemon`).
  Future<bool> hasEnoughLocalData();

  /// Pokémon guardados de los que salen las preguntas.
  Future<List<Pokemon>> loadPool();

  /// Guarda la partida y desbloquea los logros nuevos que gane.
  Future<SavedTriviaRound> saveRound(TriviaRound round);

  /// Ranking local: mejores partidas por puntos (RF-TRV-03).
  Stream<List<TriviaResult>> watchRanking({int limit = 10});

  /// Logros desbloqueados y cuándo (RF-TRV-04).
  Stream<Map<TriviaAchievement, DateTime>> watchAchievements();
}
