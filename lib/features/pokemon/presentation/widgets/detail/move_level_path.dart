import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../l10n/l10n.dart';
import '../../../domain/entities/pokemon_detail.dart';
import '../motion.dart';
import 'moves_section.dart';

/// Deslizador «Nivel de tu Pokémon» (RF-DET-05): al subirlo se van
/// desbloqueando los movimientos que se aprenden por nivel, con un toque
/// háptico por cada uno, y debajo se ve cuál es el próximo y cuántos niveles
/// faltan.
class MoveLevelPath extends StatelessWidget {
  const MoveLevelPath({
    required this.moves,
    required this.level,
    required this.onChanged,
    super.key,
  });

  /// Movimientos del juego elegido; solo cuentan los de nivel.
  final List<PokemonMove> moves;
  final int level;
  final ValueChanged<int> onChanged;

  static const minLevel = 1;
  static const maxLevel = 100;

  List<PokemonMove> get _byLevel => [
    for (final m in moves)
      if (m.learnMethod == 'level-up') m,
  ]..sort((a, b) => a.level.compareTo(b.level));

  int _unlockedAt(int lvl) =>
      _byLevel.where((m) => !isMoveLocked(m, lvl)).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final byLevel = _byLevel;
    final unlocked = _unlockedAt(level);
    final next = byLevel.where((m) => m.level > level).firstOrNull;
    final progress = byLevel.isEmpty ? 1.0 : unlocked / byLevel.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Con letra grande el contador baja a la siguiente línea.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              l10n.moveLevelSlider(level),
              style: theme.textTheme.titleSmall,
            ),
            Text(
              l10n.moveUnlockedCount(unlocked, byLevel.length),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Slider(
          value: level.toDouble(),
          min: minLevel.toDouble(),
          max: maxLevel.toDouble(),
          divisions: maxLevel - minLevel,
          label: '$level',
          semanticFormatterCallback: (v) => l10n.moveLevelSlider(v.round()),
          onChanged: (v) {
            final newLevel = v.round();
            if (newLevel == level) return;
            if (_unlockedAt(newLevel) != unlocked) {
              HapticFeedback.selectionClick();
            }
            onChanged(newLevel);
          },
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: progress),
            duration: Motion.of(context, Motion.short),
            builder: (context, value, _) =>
                LinearProgressIndicator(value: value, minHeight: 6),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          next == null
              ? l10n.moveAllUnlocked
              : l10n.moveNextUnlock(
                  moveDisplayName(next, l10n),
                  next.level - level,
                ),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: next == null
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
