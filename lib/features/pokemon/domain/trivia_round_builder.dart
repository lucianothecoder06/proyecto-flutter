import 'dart:math';

import 'entities/pokemon.dart';
import 'entities/trivia.dart';
import 'trivia_rules.dart';

/// Arma las preguntas de una partida a partir del catálogo local
/// (RF-TRV-01 · RF-TRV-05). Dart puro; [random] se inyecta para que las
/// pruebas sean repetibles.
///
/// - Solo usa formas por defecto: «Pikachu» y «Pikachu-gmax» tienen casi la
///   misma silueta y no se distinguirían.
/// - Ningún Pokémon sale dos veces como respuesta en la misma partida.
/// - Las opciones no repiten nombre y van barajadas.
List<TriviaQuestion> buildTriviaRound(
  List<Pokemon> catalog, {
  Random? random,
  int questionCount = TriviaRules.questionsPerRound,
  int optionCount = TriviaRules.optionsPerQuestion,
}) {
  final rng = random ?? Random();
  final pool = catalog.where((p) => p.isDefault).toList();
  if (pool.length < optionCount) {
    throw ArgumentError.value(
      pool.length,
      'catalog',
      'hacen falta al menos $optionCount Pokémon',
    );
  }

  final answers = [...pool]..shuffle(rng);
  final count = min(questionCount, answers.length);
  return [
    for (final answer in answers.take(count))
      TriviaQuestion(
        answer: answer,
        options: _optionsFor(answer, pool, optionCount, rng),
      ),
  ];
}

List<Pokemon> _optionsFor(
  Pokemon answer,
  List<Pokemon> pool,
  int optionCount,
  Random rng,
) {
  final options = <Pokemon>[answer];
  final names = {answer.name};
  while (options.length < optionCount) {
    final candidate = pool[rng.nextInt(pool.length)];
    if (names.add(candidate.name)) options.add(candidate);
  }
  return options..shuffle(rng);
}
