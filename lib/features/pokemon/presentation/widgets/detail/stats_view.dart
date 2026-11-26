import 'package:flutter/material.dart';

import '../../../domain/entities/pokemon_detail.dart';
import 'detail_labels.dart';
import 'detail_layout.dart';

/// Estadísticas base en barras (RF-DET-02): cada una con su valor, el
/// porcentaje sobre el máximo posible y, al final, el total.
class StatsView extends StatelessWidget {
  const StatsView({required this.stats, super.key});

  /// 255 es el máximo posible de una estadística base (Blissey en PS).
  static const maxStat = 255;

  final List<PokemonStat> stats;

  /// Porcentaje entero de [value] sobre [maxStat].
  static int percentOf(int value) => (value * 100 / maxStat).round();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = stats.fold<int>(0, (sum, s) => sum + s.baseStat);
    return Column(
      children: [
        for (final s in stats) _StatBar(stat: s),
        const Divider(height: 20),
        Semantics(
          label: 'Total base $total',
          excludeSemantics: true,
          child: Row(
            children: [
              Expanded(child: Text('Total', style: theme.textTheme.titleSmall)),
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

  static const _labels = {
    'hp': 'PS',
    'attack': 'Ataque',
    'defense': 'Defensa',
    'special-attack': 'At. Esp.',
    'special-defense': 'Def. Esp.',
    'speed': 'Velocidad',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final value = stat.baseStat;
    final percent = StatsView.percentOf(value);
    final label = _labels[stat.name] ?? prettyApiName(stat.name);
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
    // Un solo nodo para el lector de pantalla: «Ataque 49, 19 %».
    return Semantics(
      label: '$label $value, $percent %',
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
                child: LinearProgressIndicator(
                  value: (value / StatsView.maxStat).clamp(0, 1),
                  minHeight: 8,
                  color: color,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ),
            SizedBox(
              width: scaledWidth(scaler, 48),
              child: Text(
                '$percent %',
                textAlign: TextAlign.right,
                style: figures?.copyWith(color: theme.colorScheme.outline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
