import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_providers.dart';
import '../../../../core/connectivity/connectivity_status.dart';
import '../../data/pokemon_providers.dart';
import '../../data/trivia_providers.dart';
import '../../domain/entities/trivia.dart';
import '../../domain/trivia_round_builder.dart';
import '../../domain/trivia_rules.dart';

/// Idioma elegido para la trivia (RF-TRV-06). Vive mientras la app está
/// abierta; cada partida guarda el suyo.
final triviaLanguageProvider =
    NotifierProvider<TriviaLanguageNotifier, TriviaLanguage>(
      TriviaLanguageNotifier.new,
    );

class TriviaLanguageNotifier extends Notifier<TriviaLanguage> {
  /// `true` en cuanto el usuario elige un idioma en la trivia; desde ahí
  /// el idioma de la app ya no lo cambia.
  var _chosen = false;

  @override
  TriviaLanguage build() => TriviaLanguage.es;

  void set(TriviaLanguage language) {
    _chosen = true;
    state = language;
  }

  /// La trivia empieza en el idioma de la app (RF-COM-05) mientras el
  /// usuario no elija otro para jugar (RF-TRV-06).
  void followApp(TriviaLanguage appLanguage) {
    if (!_chosen) state = appLanguage;
  }
}

/// Si hay datos locales suficientes para jugar (RF-TRV-05).
final triviaReadyProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(triviaRepositoryProvider).hasEnoughLocalData(),
  retry: (_, _) => null,
);

/// Azar de las preguntas. Las pruebas lo cambian por uno con semilla.
final triviaRandomProvider = Provider<Random>((ref) => Random());

/// Una partida en curso (RF-TRV-01 · RF-TRV-02). Se crea al abrir la
/// pantalla de juego y se descarta al salir, con su temporizador.
final triviaGameProvider =
    NotifierProvider.autoDispose<TriviaGameController, TriviaGameState>(
      TriviaGameController.new,
    );

enum TriviaPhase {
  /// Leyendo el catálogo local y armando las preguntas.
  loading,

  /// La base no tiene Pokémon suficientes (RF-TRV-05).
  notEnoughData,

  /// Corre el tiempo de la pregunta actual.
  question,

  /// Ya se respondió (o se acabó el tiempo): se ve la solución.
  feedback,

  saving,

  /// No se pudo guardar; se puede reintentar.
  saveFailed,

  finished,
}

class TriviaGameState {
  const TriviaGameState({
    required this.phase,
    required this.language,
    this.questions = const [],
    this.index = 0,
    this.elapsedMilliseconds = 0,
    this.answers = const [],
    this.saved,
  });

  final TriviaPhase phase;
  final TriviaLanguage language;
  final List<TriviaQuestion> questions;
  final int index;
  final int elapsedMilliseconds;
  final List<TriviaAnswer> answers;

  /// Con [TriviaPhase.finished], la partida guardada y sus logros nuevos.
  final SavedTriviaRound? saved;

  TriviaQuestion get question => questions[index];

  /// Respuesta de la pregunta actual, una vez dada.
  TriviaAnswer? get lastAnswer =>
      answers.length > index ? answers[index] : null;

  bool get isLastQuestion => index == questions.length - 1;
  int get score => answers.fold(0, (sum, a) => sum + a.points);
  int get correctCount => answers.where((a) => a.correct).length;

  int get remainingMilliseconds =>
      max(0, TriviaRules.timeLimitMilliseconds - elapsedMilliseconds);

  TriviaGameState copyWith({
    TriviaPhase? phase,
    List<TriviaQuestion>? questions,
    int? index,
    int? elapsedMilliseconds,
    List<TriviaAnswer>? answers,
    SavedTriviaRound? saved,
  }) => TriviaGameState(
    phase: phase ?? this.phase,
    language: language,
    questions: questions ?? this.questions,
    index: index ?? this.index,
    elapsedMilliseconds: elapsedMilliseconds ?? this.elapsedMilliseconds,
    answers: answers ?? this.answers,
    saved: saved ?? this.saved,
  );
}

/// Lleva la partida: arma las preguntas, cuenta el tiempo de cada una,
/// puntúa con `TriviaRules.scoreFor` y al final la guarda.
///
/// El tiempo avanza a saltos de [tick] con un `Timer.periodic`, no con el
/// reloj del sistema: así la barra se mueve suave y las pruebas lo controlan
/// con `tester.pump`.
class TriviaGameController extends Notifier<TriviaGameState> {
  static const tick = Duration(milliseconds: 100);

  Timer? _ticker;

  @override
  TriviaGameState build() {
    ref.onDispose(() => _ticker?.cancel());
    final language = ref.read(triviaLanguageProvider);
    unawaited(_load());
    return TriviaGameState(phase: TriviaPhase.loading, language: language);
  }

  /// Con red, la trivia no se rinde si faltan Pokémon guardados: espera la
  /// sincronización del catálogo (online-preferred). Sin red, o si la
  /// sincronización falla, se queda el mensaje de datos insuficientes.
  Future<void> _load() async {
    final repository = ref.read(triviaRepositoryProvider);
    var ready = await repository.hasEnoughLocalData();
    if (!ready && _isOnline()) {
      try {
        await ref.read(pokemonRepositoryProvider).syncCatalog();
      } on Object {
        // Sin efecto: se vuelve a contar lo que quedó guardado.
      }
      if (!ref.mounted) return;
      ready = await repository.hasEnoughLocalData();
    }
    if (!ref.mounted) return;
    if (!ready) {
      state = state.copyWith(phase: TriviaPhase.notEnoughData);
      return;
    }
    final pool = await repository.loadPool();
    if (!ref.mounted) return;
    final questions = buildTriviaRound(
      pool,
      random: ref.read(triviaRandomProvider),
    );
    state = state.copyWith(
      phase: TriviaPhase.question,
      questions: questions,
      index: 0,
      elapsedMilliseconds: 0,
    );
    _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(tick, (_) {
      if (state.phase != TriviaPhase.question) return;
      final elapsed = state.elapsedMilliseconds + tick.inMilliseconds;
      if (elapsed >= TriviaRules.timeLimitMilliseconds) {
        state = state.copyWith(
          elapsedMilliseconds: TriviaRules.timeLimitMilliseconds,
        );
        _record(null);
      } else {
        state = state.copyWith(elapsedMilliseconds: elapsed);
      }
    });
  }

  /// El jugador eligió [pokemonId]. Se ignora fuera de tiempo o si ya
  /// respondió.
  void answer(int pokemonId) {
    if (state.phase != TriviaPhase.question) return;
    _record(pokemonId);
  }

  void _record(int? chosenId) {
    _ticker?.cancel();
    final question = state.question;
    final elapsed = state.elapsedMilliseconds;
    final answer = TriviaAnswer(
      questionPokemonId: question.answer.id,
      chosenId: chosenId,
      timeTakenMilliseconds: elapsed,
      points: TriviaRules.scoreFor(
        correct: chosenId == question.answer.id,
        timeTakenMilliseconds: elapsed,
        timeLimitMilliseconds: TriviaRules.timeLimitMilliseconds,
      ),
    );
    state = state.copyWith(
      phase: TriviaPhase.feedback,
      answers: [...state.answers, answer],
    );
  }

  /// Pasa a la siguiente pregunta o, tras la última, guarda la partida.
  Future<void> next() async {
    if (state.phase != TriviaPhase.feedback) return;
    if (!state.isLastQuestion) {
      state = state.copyWith(
        phase: TriviaPhase.question,
        index: state.index + 1,
        elapsedMilliseconds: 0,
      );
      _startTicker();
      return;
    }
    await _save();
  }

  /// Vuelve a intentar guardar tras [TriviaPhase.saveFailed].
  Future<void> retrySave() async {
    if (state.phase == TriviaPhase.saveFailed) await _save();
  }

  Future<void> _save() async {
    state = state.copyWith(phase: TriviaPhase.saving);
    final round = TriviaRound(
      language: state.language,
      answers: state.answers,
      playedAt: DateTime.now(),
    );
    try {
      final saved = await ref.read(triviaRepositoryProvider).saveRound(round);
      if (!ref.mounted) return;
      state = state.copyWith(phase: TriviaPhase.finished, saved: saved);
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(phase: TriviaPhase.saveFailed);
    }
  }

  /// Empieza otra partida con preguntas nuevas.
  void restart() => ref.invalidateSelf();

  bool _isOnline() =>
      ref.read(connectivityStatusProvider).value == ConnectivityStatus.online;
}
