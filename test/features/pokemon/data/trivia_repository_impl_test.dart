import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/trivia_repository_impl.dart';
import 'package:pokedex/features/pokemon/domain/entities/trivia.dart';

import '../domain/trivia_test.dart' show hit, miss, round;
import '../presentation/catalog_page_test.dart' show FakePokemonRepository;

void main() {
  late AppDatabase db;
  late TriviaRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = TriviaRepositoryImpl(
      dao: db.triviaDao,
      pokemon: FakePokemonRepository(),
      now: () => DateTime(2026, 11, 28, 12),
    );
  });
  tearDown(() => db.close());

  test('guarda la partida con sus respuestas', () async {
    final saved = await repository.saveRound(
      round([hit(), miss, hit(ms: 1000)]),
    );

    final answers = await db.triviaDao.answersOf(saved.resultId);
    expect(answers.map((a) => a.correct), [true, false, true]);
    expect(answers.map((a) => a.questionIndex), [0, 1, 2]);
  });

  test('un logro se anuncia solo la primera vez', () async {
    final first = await repository.saveRound(round([miss]));
    final second = await repository.saveRound(round([miss]));

    expect(first.unlocked, [TriviaAchievement.firstRound]);
    expect(second.unlocked, isEmpty);
    expect((await repository.watchAchievements().first).keys, [
      TriviaAchievement.firstRound,
    ]);
  });

  test('«Bilingüe» al jugar en el segundo idioma', () async {
    await repository.saveRound(round([miss]));
    final english = await repository.saveRound(
      round([miss], language: TriviaLanguage.en),
    );

    expect(english.unlocked, [TriviaAchievement.bilingual]);
  });

  test('«Veterano» al terminar la décima partida', () async {
    for (var i = 0; i < 9; i++) {
      await repository.saveRound(round([miss]));
    }
    final tenth = await repository.saveRound(round([miss]));

    expect(tenth.unlocked, [TriviaAchievement.veteran]);
  });

  test(
    'ranking por puntos; a igualdad, la partida más antigua primero',
    () async {
      TriviaRound at(int day, List<TriviaAnswer> answers) => TriviaRound(
        language: TriviaLanguage.es,
        answers: answers,
        playedAt: DateTime(2026, 11, day),
      );
      await repository.saveRound(at(1, [hit(ms: 15000)])); // 100
      await repository.saveRound(at(2, [hit(ms: 0)])); // 150
      await repository.saveRound(at(3, [hit(ms: 15000)])); // 100
      await repository.saveRound(at(4, [miss])); // 0

      final ranking = await repository.watchRanking(limit: 3).first;

      expect(ranking.map((r) => r.score), [150, 100, 100]);
      expect(ranking.map((r) => r.playedAt.day), [2, 1, 3]);
    },
  );
}
