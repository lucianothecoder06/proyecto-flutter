import 'package:flutter/material.dart';

import '../../domain/entities/trivia.dart';

/// Icono de cada logro (RF-TRV-04).
IconData achievementIcon(TriviaAchievement a) => switch (a) {
  TriviaAchievement.firstRound => Icons.flag,
  TriviaAchievement.sharpEye => Icons.visibility,
  TriviaAchievement.perfectRound => Icons.star,
  TriviaAchievement.speedster => Icons.bolt,
  TriviaAchievement.highScore => Icons.emoji_events,
  TriviaAchievement.veteran => Icons.military_tech,
  TriviaAchievement.bilingual => Icons.translate,
};

/// Medalla circular: a color si está desbloqueado, gris con candado si no.
class AchievementBadge extends StatelessWidget {
  const AchievementBadge({
    required this.achievement,
    required this.unlocked,
    this.size = 48,
    super.key,
  });

  final TriviaAchievement achievement;
  final bool unlocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: unlocked
            ? colors.primaryContainer
            : colors.surfaceContainerHighest,
      ),
      child: Icon(
        unlocked ? achievementIcon(achievement) : Icons.lock_outline,
        size: size * 0.5,
        color: unlocked ? colors.onPrimaryContainer : colors.outline,
      ),
    );
  }
}
