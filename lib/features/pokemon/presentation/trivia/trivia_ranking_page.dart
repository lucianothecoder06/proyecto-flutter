import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/trivia_providers.dart';
import '../../domain/entities/trivia.dart';
import 'achievement_badge.dart';
import 'trivia_game_controller.dart';
import 'trivia_strings.dart';

/// Mejores partidas guardadas en el teléfono (RF-TRV-03).
final triviaRankingProvider = StreamProvider.autoDispose<List<TriviaResult>>(
  (ref) => ref.watch(triviaRepositoryProvider).watchRanking(),
  retry: (_, _) => null,
);

/// Logros desbloqueados (RF-TRV-04).
final triviaAchievementsProvider =
    StreamProvider.autoDispose<Map<TriviaAchievement, DateTime>>(
      (ref) => ref.watch(triviaRepositoryProvider).watchAchievements(),
      retry: (_, _) => null,
    );

/// Ranking local y logros visuales con su umbral (RF-TRV-03 · RF-TRV-04).
/// Los logros bloqueados también se ven, con lo que hace falta para
/// ganarlos.
class TriviaRankingPage extends ConsumerWidget {
  const TriviaRankingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = TriviaStrings(ref.watch(triviaLanguageProvider));
    final ranking = ref.watch(triviaRankingProvider);
    final unlocked =
        ref.watch(triviaAchievementsProvider).value ??
        const <TriviaAchievement, DateTime>{};
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(strings.ranking)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _Header(strings.bestRounds),
          switch (ranking) {
            AsyncData(:final value) when value.isEmpty => Padding(
              padding: const EdgeInsets.all(16),
              child: Text(strings.noRounds),
            ),
            AsyncData(:final value) => Column(
              children: [
                for (final (i, r) in value.indexed)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: i == 0
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHighest,
                      foregroundColor: i == 0
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurface,
                      child: Text('${i + 1}'),
                    ),
                    title: Text(strings.points(r.score)),
                    subtitle: Text(
                      '${strings.correctOf(r.correctCount, r.questionCount)}'
                      ' · ${strings.date(r.playedAt)}',
                    ),
                    trailing: Chip(
                      label: Text(r.language.name.toUpperCase()),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
            AsyncError() => Padding(
              padding: const EdgeInsets.all(16),
              child: Text(strings.saveFailed),
            ),
            _ => const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          },
          const Divider(height: 32),
          _Header(
            strings.achievements,
            trailing: strings.unlockedCount(
              unlocked.length,
              TriviaAchievement.values.length,
            ),
          ),
          for (final a in TriviaAchievement.values)
            ListTile(
              leading: AchievementBadge(
                achievement: a,
                unlocked: unlocked.containsKey(a),
              ),
              title: Text(strings.achievementName(a)),
              subtitle: Text(
                '${strings.achievementRule(a)}\n'
                '${switch (unlocked[a]) {
                  final at? => strings.unlockedOn(at),
                  null => strings.locked,
                }}',
              ),
              isThreeLine: true,
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(child: Text(text, style: theme.textTheme.titleMedium)),
          if (trailing case final t?) Text(t, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
