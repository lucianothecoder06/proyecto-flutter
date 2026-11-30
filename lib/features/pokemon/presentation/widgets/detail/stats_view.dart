import 'package:flutter/material.dart';

import '../../../../../l10n/l10n.dart';
import '../../../domain/entities/pokemon_detail.dart';
import '../motion.dart';
import 'detail_labels.dart';
import 'detail_layout.dart';

/// Estadísticas base en barras (RF-DET-02): cada una con su valor, el
/// porcentaje sobre el máximo posible y, al final, el total.
///
/// Las barras se llenan desde cero al aparecer (RF-COM-03), salvo que el
/// teléfono pida no animar.
class StatsView extends StatelessWidget {
  const StatsView({required this.stats, super.key});

  /// 255 es el máximo posible de una estadística base (Blissey en PS).
  static const maxStat = 255;

  final List<PokemonStat> stats;

  /// Porcentaje entero de [value] sobre [maxStat].
  static int percentOf(int value) => (value * 100 / maxStat).round();

  /// Nombre corto de la estadística (`special-attack` → `At. Esp.`).
  static String label(String apiName, [AppLocalizations? l10n]) {
    final l = l10n ?? spanishStrings;
    return switch (apiName) {
      'hp' => l.statHp,
      'attack' => l.statAttack,
      'defense' => l.statDefense,
      'special-attack' => l.statSpAttack,
      'special-defense' => l.statSpDefense,
      'speed' => l.statSpeed,
      _ => prettyApiName(apiName),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final total = stats.fold<int>(0, (sum, s) => sum + s.baseStat);
    return Column(
      children: [
        for (final s in stats) _StatBar(stat: s),
        const Divider(height: 20),
        Semantics(
          label: l10n.statTotalSemantics(total),
          excludeSemantics: true,
          child: Row(
            children: [
              Expanded(
                child: Text(l10n.statTotal, style: theme.textTheme.titleSmall),
              ),
              Text(
                '$total',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({required this.stat});

  final PokemonStat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final scaler = MediaQuery.textScalerOf(context);
    final value = stat.baseStat;
    final percent = StatsView.percentOf(value);
    final label = StatsView.label(stat.name, l10n);
    final figures = theme.textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final color = value < 50
        ? const Color(0xFFE5533D)
        : value < 80
        ? const Color(0xFFF2A51E)
        : value < 110
        ? const Color(0xFF6CB33E)
        : const Color(0xFF2E9E6B);
    // Un solo nodo para el lector de pantalla: «Ataque 49, 19 % del máximo».
    return Semantics(
      label: l10n.statSemantics(label, value, percent),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            // Los anchos crecen con la letra: fijos, con letra grande partían
            // «Defensa» en dos y apilaban las cifras del valor.
            SizedBox(
              width: scaledWidth(scaler, 84),
              child: Text(label, style: theme.textTheme.bodyMedium),
            ),
            SizedBox(
              width: scaledWidth(scaler, 36),
              child: Text(
                '$value',
                textAlign: TextAlign.right,
                style: figures?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(
                    begin: 0,
                    end: (value / StatsView.maxStat).clamp(0, 1),
                  ),
                  duration: Motion.of(context, Motion.medium),
                  curve: Curves.easeOutCubic,
                  builder: (context, fill, _) => LinearProgressIndicator(
                    value: fill,
                    minHeight: 8,
                    color: color,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: scaledWidth(scaler, 48),
              child: Text(
                l10n.percent(percent),
                textAlign: TextAlign.right,
                style: figures?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
