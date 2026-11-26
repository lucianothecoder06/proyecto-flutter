import 'package:drift/drift.dart';

// Tablas de la trivia (RF-TRV-03 · RF-TRV-05), desde el esquema v3. Son solo
// locales: ninguna sincronización las toca, así que los resultados y los
// logros sobreviven a una resincronización del catálogo.

/// Una partida terminada: marcador y tiempo total.
@DataClassName('TriviaResultRow')
class TriviaResultEntries extends Table {
  @override
  String get tableName => 'trivia_result';

  IntColumn get id => integer().autoIncrement()();

  /// Preguntas acertadas de [questionCount] (RF-TRV-03).
  IntColumn get correctCount => integer()();
  IntColumn get questionCount => integer()();

  /// Puntos según la regla de [TriviaRules.scoreFor].
  IntColumn get score => integer()();

  /// Idioma de la partida, `es` o `en` (RF-TRV-06).
  TextColumn get language => text()();
  DateTimeColumn get playedAt => dateTime()();
}

/// Respuesta a una pregunta de una partida. Si se acabó el tiempo,
/// [chosenPokemonId] queda nulo.
@DataClassName('TriviaAnswerRow')
@TableIndex(name: 'idx_trivia_answer_result_id', columns: {#resultId})
class TriviaAnswerEntries extends Table {
  @override
  String get tableName => 'trivia_answer';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get resultId => integer().references(
    TriviaResultEntries,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// Posición de la pregunta dentro de la partida, desde 0.
  IntColumn get questionIndex => integer()();

  /// Pokémon de la silueta y el que se eligió (nulo si se acabó el tiempo).
  IntColumn get questionPokemonId => integer()();
  IntColumn get chosenPokemonId => integer().nullable()();
  BoolColumn get correct => boolean()();
  IntColumn get timeTakenMilliseconds => integer()();

  /// Una sola respuesta por pregunta y partida.
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {resultId, questionIndex},
  ];
}

/// Logros visuales desbloqueados (RF-TRV-03). Cada logro se guarda una sola
/// vez, con el código como clave; [resultId] dice en qué partida se ganó.
@DataClassName('AchievementRow')
class AchievementEntries extends Table {
  @override
  String get tableName => 'achievement';

  /// Código estable del logro, p. ej. `perfect_round`. No cambia con el texto
  /// que se muestra, así la traducción no rompe los logros guardados.
  TextColumn get code => text()();
  IntColumn get resultId => integer().nullable().references(
    TriviaResultEntries,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get unlockedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {code};
}
