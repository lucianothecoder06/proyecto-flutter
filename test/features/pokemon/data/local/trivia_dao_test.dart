import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/local/trivia_dao.dart';
import 'package:pokedex/features/pokemon/domain/trivia_rules.dart';

void main() {
  late AppDatabase db;
  late TriviaDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = db.triviaDao;
  });

  tearDown(() => db.close());

  TriviaResultEntriesCompanion result({
    required DateTime playedAt,
    int correct = 3,
    int score = 250,
  }) => TriviaResultEntriesCompanion.insert(
    correctCount: correct,
    questionCount: 5,
    score: score,
    language: 'es',
    playedAt: playedAt,
  );

  TriviaAnswerEntriesCompanion answer(int index, {int? chosen}) =>
      TriviaAnswerEntriesCompanion.insert(
        resultId: 0, // lo pone saveResult
        questionIndex: index,
        questionPokemonId: 25 + index,
        chosenPokemonId: Value(chosen),
        correct: chosen == 25 + index,
        timeTakenMilliseconds: 4000,
      );

  Future<void> addPokemon(int id) => db
      .into(db.pokemonEntries)
      .insert(
        PokemonEntriesCompanion.insert(
          id: Value(id),
          name: 'p$id',
          dexNumber: id,
          generationId: 1,
        ),
      );

  group('partidas', () {
    test('guarda la partida con sus respuestas en orden', () async {
      final id = await dao.saveResult(result(playedAt: DateTime(2026, 1, 1)), [
        answer(1, chosen: 26),
        answer(0, chosen: 25),
      ]);

      final answers = await dao.answersOf(id);
      expect(answers.map((a) => a.questionIndex), [0, 1]);
      expect(answers.every((a) => a.resultId == id), isTrue);
      expect(answers.first.correct, isTrue);
      expect(answers.last.correct, isTrue);
    });

    test('una respuesta sin elegir (tiempo agotado) queda nula', () async {
      final id = await dao.saveResult(result(playedAt: DateTime(2026, 1, 1)), [
        answer(0),
      ]);

      final answers = await dao.answersOf(id);
      expect(answers.single.chosenPokemonId, isNull);
      expect(answers.single.correct, isFalse);
    });

    test('si una respuesta falla, no queda ni la partida', () async {
      // Dos respuestas con el mismo índice rompen la clave única del orden
      // de la partida: nada debe quedar guardado.
      final badAnswers = [answer(0, chosen: 25), answer(0, chosen: 25)];
      await expectLater(
        dao.saveResult(result(playedAt: DateTime(2026, 1, 1)), badAnswers),
        throwsA(anything),
      );
      expect(await dao.watchResults().first, isEmpty);
    });

    test(
      'watchResults da las partidas de la más reciente a la más antigua',
      () async {
        await dao.saveResult(result(playedAt: DateTime(2026, 1, 1)), []);
        await dao.saveResult(result(playedAt: DateTime(2026, 3, 1)), []);
        await dao.saveResult(result(playedAt: DateTime(2026, 2, 1)), []);

        final results = await dao.watchResults().first;
        expect(results.map((r) => r.playedAt.month), [3, 2, 1]);
      },
    );

    test('borrar una partida borra sus respuestas', () async {
      final id = await dao.saveResult(result(playedAt: DateTime(2026, 1, 1)), [
        answer(0, chosen: 25),
      ]);

      await (db.delete(
        db.triviaResultEntries,
      )..where((t) => t.id.equals(id))).go();

      expect(await dao.answersOf(id), isEmpty);
    });
  });

  group('logros', () {
    test('desbloquear un logro dos veces avisa solo la primera', () async {
      final at = DateTime(2026, 1, 1);
      expect(await dao.unlockAchievement('perfect_round', at: at), isTrue);
      expect(await dao.unlockAchievement('perfect_round', at: at), isFalse);

      final achievements = await dao.watchAchievements().first;
      expect(achievements.map((a) => a.code), ['perfect_round']);
    });

    test('el logro guarda la partida en la que se ganó', () async {
      final id = await dao.saveResult(
        result(playedAt: DateTime(2026, 1, 1)),
        [],
      );
      await dao.unlockAchievement(
        'perfect_round',
        at: DateTime(2026, 1, 1),
        resultId: id,
      );

      final achievement = (await dao.watchAchievements().first).single;
      expect(achievement.resultId, id);
    });

    test('borrar la partida deja el logro sin partida, no lo borra', () async {
      final id = await dao.saveResult(
        result(playedAt: DateTime(2026, 1, 1)),
        [],
      );
      await dao.unlockAchievement(
        'perfect_round',
        at: DateTime(2026, 1, 1),
        resultId: id,
      );

      await (db.delete(
        db.triviaResultEntries,
      )..where((t) => t.id.equals(id))).go();

      final achievement = (await dao.watchAchievements().first).single;
      expect(achievement.code, 'perfect_round');
      expect(achievement.resultId, isNull);
    });
  });

  group('datos locales (RF-TRV-05)', () {
    test('cuenta los Pokémon del catálogo local', () async {
      expect(await dao.countLocalPokemon(), 0);
      await addPokemon(1);
      await addPokemon(2);
      expect(await dao.countLocalPokemon(), 2);
    });

    test('con el umbral, la trivia se puede jugar sin red', () async {
      for (var id = 1; id <= TriviaRules.minimumLocalPokemon; id++) {
        await addPokemon(id);
      }
      final count = await dao.countLocalPokemon();
      expect(TriviaRules.hasEnoughLocalData(count), isTrue);
      expect(TriviaRules.hasEnoughLocalData(count - 1), isFalse);
    });
  });
}
