// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trivia_dao.dart';

// ignore_for_file: type=lint
mixin _$TriviaDaoMixin on DatabaseAccessor<AppDatabase> {
  $TriviaResultEntriesTable get triviaResultEntries =>
      attachedDatabase.triviaResultEntries;
  $TriviaAnswerEntriesTable get triviaAnswerEntries =>
      attachedDatabase.triviaAnswerEntries;
  $AchievementEntriesTable get achievementEntries =>
      attachedDatabase.achievementEntries;
  $PokemonEntriesTable get pokemonEntries => attachedDatabase.pokemonEntries;
  TriviaDaoManager get managers => TriviaDaoManager(this);
}

class TriviaDaoManager {
  final _$TriviaDaoMixin _db;
  TriviaDaoManager(this._db);
  $$TriviaResultEntriesTableTableManager get triviaResultEntries =>
      $$TriviaResultEntriesTableTableManager(
        _db.attachedDatabase,
        _db.triviaResultEntries,
      );
  $$TriviaAnswerEntriesTableTableManager get triviaAnswerEntries =>
      $$TriviaAnswerEntriesTableTableManager(
        _db.attachedDatabase,
        _db.triviaAnswerEntries,
      );
  $$AchievementEntriesTableTableManager get achievementEntries =>
      $$AchievementEntriesTableTableManager(
        _db.attachedDatabase,
        _db.achievementEntries,
      );
  $$PokemonEntriesTableTableManager get pokemonEntries =>
      $$PokemonEntriesTableTableManager(
        _db.attachedDatabase,
        _db.pokemonEntries,
      );
}
