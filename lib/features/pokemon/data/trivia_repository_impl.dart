import 'package:drift/drift.dart' show Value;

import '../../../core/database/app_database.dart';
import '../domain/entities/pokemon.dart';
import '../domain/entities/trivia.dart';
import '../domain/repositories/pokemon_repository.dart';
import '../domain/repositories/trivia_repository.dart';
import '../domain/trivia_rules.dart';
import 'local/trivia_dao.dart';

/// [TriviaRepository] sobre [TriviaDao] y el catálogo local. No toca la red.
class TriviaRepositoryImpl implements TriviaRepository {
  TriviaRepositoryImpl({
    required this._dao,
    required this._pokemon,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final TriviaDao _dao;
  final PokemonRepository _pokemon;
  final DateTime Function() _now;

  @override
  Future<bool> hasEnoughLocalData() async =>
      TriviaRules.hasEnoughLocalData(await _dao.countLocalPokemon());

  @override
  Future<List<Pokemon>> loadPool() => _pokemon.watchCatalog().first;

  @override
  Future<SavedTriviaRound> saveRound(TriviaRound round) async {
    final id = await _dao.saveResult(
      TriviaResultEntriesCompanion.insert(
        correctCount: round.correctCount,
        questionCount: round.questionCount,
        score: round.score,
        language: round.language.name,
        playedAt: round.playedAt,
      ),
      [
        for (final (i, a) in round.answers.indexed)
          TriviaAnswerEntriesCompanion.insert(
            resultId: 0, // lo pone saveResult
            questionIndex: i,
            questionPokemonId: a.questionPokemonId,
            chosenPokemonId: Value(a.chosenId),
            correct: a.correct,
            timeTakenMilliseconds: a.timeTakenMilliseconds,
          ),
      ],
    );

    final stats = await _dao.playStats();
    final earned = TriviaAchievementRules.earnedBy(
      round,
      roundsPlayed: stats.rounds,
      languagesPlayed: stats.languages.map(TriviaLanguage.fromCode).toSet(),
    );
    final unlocked = <TriviaAchievement>[];
    final at = _now();
    // En el orden del enum, que es el de la pantalla de logros.
    for (final achievement in TriviaAchievement.values) {
      if (!earned.contains(achievement)) continue;
      if (await _dao.unlockAchievement(
        achievement.code,
        at: at,
        resultId: id,
      )) {
        unlocked.add(achievement);
      }
    }
    return SavedTriviaRound(resultId: id, unlocked: unlocked);
  }

  @override
  Stream<List<TriviaResult>> watchRanking({int limit = 10}) => _dao
      .watchRanking(limit: limit)
      .map(
        (rows) => [
          for (final r in rows)
            TriviaResult(
              id: r.id,
              correctCount: r.correctCount,
              questionCount: r.questionCount,
              score: r.score,
              language: TriviaLanguage.fromCode(r.language),
              playedAt: r.playedAt,
            ),
        ],
      );

  @override
  Stream<Map<TriviaAchievement, DateTime>> watchAchievements() =>
      _dao.watchAchievements().map(
        (rows) => {
          for (final r in rows)
            ?TriviaAchievement.fromCode(r.code): r.unlockedAt,
        },
      );
}
