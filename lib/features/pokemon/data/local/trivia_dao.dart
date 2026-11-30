import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import 'tables.dart';
import 'trivia_tables.dart';

part 'trivia_dao.g.dart';

/// Acceso a las tablas de la trivia (RF-TRV-03 · RF-TRV-05).
///
/// Escribe partidas completas de una vez: una partida sin sus respuestas, o
/// con respuestas de otra partida, no debe quedar guardada.
@DriftAccessor(
  tables: [
    TriviaResultEntries,
    TriviaAnswerEntries,
    AchievementEntries,
    PokemonEntries,
  ],
)
class TriviaDao extends DatabaseAccessor<AppDatabase> with _$TriviaDaoMixin {
  TriviaDao(super.attachedDatabase);

  /// Guarda una partida y sus respuestas en una sola transacción. Devuelve el
  /// id de la partida nueva.
  Future<int> saveResult(
    TriviaResultEntriesCompanion result,
    List<TriviaAnswerEntriesCompanion> answers,
  ) => transaction(() async {
    final id = await into(triviaResultEntries).insert(result);
    for (final answer in answers) {
      await into(triviaAnswerEntries)
          .insert(answer.copyWith(resultId: Value(id)));
    }
    return id;
  });

  /// Partidas, de la más reciente a la más antigua.
  Stream<List<TriviaResultRow>> watchResults() =>
      (select(triviaResultEntries)..orderBy([
            (t) => OrderingTerm.desc(t.playedAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .watch();

  /// Ranking local (RF-TRV-03): las [limit] mejores partidas por puntos; a
  /// igualdad, más aciertos y luego la más antigua (la que llegó primero).
  Stream<List<TriviaResultRow>> watchRanking({int limit = 10}) =>
      (select(triviaResultEntries)
            ..orderBy([
              (t) => OrderingTerm.desc(t.score),
              (t) => OrderingTerm.desc(t.correctCount),
              (t) => OrderingTerm.asc(t.playedAt),
              (t) => OrderingTerm.asc(t.id),
            ])
            ..limit(limit))
          .watch();

  /// Partidas jugadas y en qué idiomas, para los logros acumulados
  /// (RF-TRV-04).
  Future<({int rounds, Set<String> languages})> playStats() async {
    final count = triviaResultEntries.id.count();
    final rounds = await (selectOnly(
      triviaResultEntries,
    )..addColumns([count])).getSingle();
    final languages =
        await (selectOnly(triviaResultEntries, distinct: true)
              ..addColumns([triviaResultEntries.language]))
            .map((row) => row.read(triviaResultEntries.language)!)
            .get();
    return (rounds: rounds.read(count) ?? 0, languages: languages.toSet());
  }

  /// Respuestas de una partida, en el orden en que se hicieron.
  Future<List<TriviaAnswerRow>> answersOf(int resultId) =>
      (select(triviaAnswerEntries)
            ..where((t) => t.resultId.equals(resultId))
            ..orderBy([(t) => OrderingTerm.asc(t.questionIndex)]))
          .get();

  /// Logros desbloqueados, del primero al último.
  Stream<List<AchievementRow>> watchAchievements() =>
      (select(achievementEntries)..orderBy([
            (t) => OrderingTerm.asc(t.unlockedAt),
            (t) => OrderingTerm.asc(t.code),
          ]))
          .watch();

  /// Desbloquea [code] si no lo estaba. Devuelve `true` solo la primera vez,
  /// para que la UI muestre el aviso una única vez.
  Future<bool> unlockAchievement(
    String code, {
    required DateTime at,
    int? resultId,
  }) => transaction(() async {
    final existing = await (select(
      achievementEntries,
    )..where((t) => t.code.equals(code))).getSingleOrNull();
    if (existing != null) return false;
    await into(achievementEntries).insert(
      AchievementEntriesCompanion.insert(
        code: code,
        unlockedAt: at,
        resultId: Value(resultId),
      ),
    );
    return true;
  });

  /// Cuántos Pokémon hay en el catálogo local (RF-TRV-05). Lo compara
  /// [TriviaRules.hasEnoughLocalData] para decidir si se puede jugar.
  Future<int> countLocalPokemon() async {
    final count = pokemonEntries.id.count();
    final row = await (selectOnly(
      pokemonEntries,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }
}
