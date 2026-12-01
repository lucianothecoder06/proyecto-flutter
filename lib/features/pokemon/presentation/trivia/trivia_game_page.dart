import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/pokemon.dart';
import '../../domain/entities/trivia.dart';
import '../../domain/trivia_rules.dart';
import '../pokemon_routes.dart';
import '../widgets/pokemon_sprite.dart';
import '../widgets/type_style.dart';
import 'achievement_badge.dart';
import 'trivia_game_controller.dart';
import 'trivia_strings.dart';

/// Partida de «¿Quién es ese Pokémon?» (RF-TRV-01 · RF-TRV-02): silueta,
/// cuatro opciones, tiempo límite por pregunta y marcador. Al terminar
/// muestra el resultado y los logros nuevos (RF-TRV-04).
class TriviaGamePage extends ConsumerWidget {
  const TriviaGamePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(triviaGameProvider);
    final strings = TriviaStrings(game.language);
    final controller = ref.read(triviaGameProvider.notifier);

    final Widget body = switch (game.phase) {
      TriviaPhase.loading => _Centered(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(strings.loading),
          ],
        ),
      ),
      TriviaPhase.notEnoughData => _Centered(
        child: Text(strings.notEnoughData, textAlign: TextAlign.center),
      ),
      TriviaPhase.question || TriviaPhase.feedback => _QuestionView(
        game: game,
        strings: strings,
        onAnswer: controller.answer,
        onNext: () => unawaited(controller.next()),
      ),
      TriviaPhase.saving => _Centered(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(strings.saving),
          ],
        ),
      ),
      TriviaPhase.saveFailed => _Centered(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(strings.saveFailed),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => unawaited(controller.retrySave()),
              child: Text(strings.retry),
            ),
          ],
        ),
      ),
      TriviaPhase.finished => _ResultView(
        game: game,
        strings: strings,
        onPlayAgain: controller.restart,
      ),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.title),
        actions: [
          if (game.phase == TriviaPhase.question ||
              game.phase == TriviaPhase.feedback)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  strings.points(game.score),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(padding: const EdgeInsets.all(24), child: child),
  );
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.game,
    required this.strings,
    required this.onAnswer,
    required this.onNext,
  });

  final TriviaGameState game;
  final TriviaStrings strings;
  final ValueChanged<int> onAnswer;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final question = game.question;
    final answer = game.lastAnswer;
    final revealed = answer != null;
    final remaining = game.remainingMilliseconds;
    final seconds = (remaining / 1000).ceil();
    final name = displayPokemonName(question.answer.name);

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Text(
          strings.questionOf(game.index + 1, game.questions.length),
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        // Tiempo límite (RF-TRV-02): barra y segundos que quedan.
        Semantics(
          label: strings.timeLeftSemantics(seconds),
          excludeSemantics: true,
          child: Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: remaining / TriviaRules.timeLimitMilliseconds,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  color: seconds <= 5 ? theme.colorScheme.error : null,
                ),
              ),
              const SizedBox(width: 12),
              Text(strings.secondsLeft(seconds)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: _Silhouette(
            pokemon: question.answer,
            revealed: revealed,
            label: revealed ? name : strings.silhouette,
          ),
        ),
        const SizedBox(height: 8),
        // Pista: ayuda y deja jugar aunque la imagen no esté en caché sin red.
        Text(
          strings.hint(question.answer.types, question.answer.generationId),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        for (final option in question.options) ...[
          _OptionButton(
            label: displayPokemonName(option.name),
            state: !revealed
                ? _OptionState.open
                : option.id == question.answer.id
                ? _OptionState.right
                : option.id == answer.chosenId
                ? _OptionState.wrong
                : _OptionState.closed,
            onPressed: () => onAnswer(option.id),
          ),
          const SizedBox(height: 8),
        ],
        if (answer != null) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              answer.correct
                  ? strings.correct(answer.points)
                  : answer.timedOut
                  ? strings.timeUp(name)
                  : strings.wrong(name),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: answer.correct
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onNext,
            child: Text(game.isLastQuestion ? strings.seeResult : strings.next),
          ),
        ],
      ],
    );
  }
}

/// La imagen del Pokémon pintada de un solo color hasta que se responde
/// (RF-TRV-01). El color sale del tema para verse en claro y en oscuro.
class _Silhouette extends StatelessWidget {
  const _Silhouette({
    required this.pokemon,
    required this.revealed,
    required this.label,
  });

  static const size = 200.0;

  final Pokemon pokemon;
  final bool revealed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final sprite = PokemonSprite(
      url: pokemon.artworkUrl,
      fallbackUrl: pokemon.spriteUrl,
      size: size,
    );
    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: revealed
            ? KeyedSubtree(key: const ValueKey('revealed'), child: sprite)
            : ColorFiltered(
                key: const ValueKey('silhouette'),
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.onSurface,
                  BlendMode.srcIn,
                ),
                child: sprite,
              ),
      ),
    );
  }
}

enum _OptionState { open, right, wrong, closed }

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.state,
    required this.onPressed,
  });

  final String label;
  final _OptionState state;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground, icon) = switch (state) {
      _OptionState.right => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
        Icons.check_circle,
      ),
      _OptionState.wrong => (
        colors.errorContainer,
        colors.onErrorContainer,
        Icons.cancel,
      ),
      _ => (null, null, null),
    };
    return FilledButton.tonal(
      onPressed: state == _OptionState.open ? onPressed : null,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        disabledBackgroundColor: background,
        disabledForegroundColor: foreground,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.game,
    required this.strings,
    required this.onPlayAgain,
  });

  final TriviaGameState game;
  final TriviaStrings strings;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unlocked = game.saved?.unlocked ?? const <TriviaAchievement>[];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          strings.resultTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Text(
          strings.points(game.score),
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        Text(
          strings.correctOf(game.correctCount, game.questions.length),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        if (unlocked.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(strings.newAchievements, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final a in unlocked)
            ListTile(
              leading: AchievementBadge(achievement: a, unlocked: true),
              title: Text(strings.achievementName(a)),
              subtitle: Text(strings.achievementRule(a)),
            ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onPlayAgain,
          icon: const Icon(Icons.replay),
          label: Text(strings.playAgain),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => context.pushReplacement(PokemonRoutes.triviaRanking),
          icon: const Icon(Icons.emoji_events_outlined),
          label: Text(strings.ranking),
        ),
        TextButton(onPressed: () => context.pop(), child: Text(strings.exit)),
      ],
    );
  }
}
