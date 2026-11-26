import 'package:flutter/material.dart';

import '../../../domain/entities/pokemon_detail.dart';
import 'detail_labels.dart';
import 'effect_summary.dart';

/// Una habilidad (RF-DET-03): nombre, la etiqueta «Oculta» si lo es y su
/// efecto resumido a 160 caracteres como mucho.
class AbilityTile extends StatelessWidget {
  const AbilityTile({required this.ability, super.key});

  final PokemonAbility ability;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effect = switch (ability.shortEffect) {
      final e? when e.trim().isNotEmpty => summarizeEffect(e),
      _ => null,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  prettyApiName(ability.displayName),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (ability.isHidden) ...[
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    child: Text(
                      'Oculta',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              effect ?? 'Sin descripción disponible.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: effect == null ? FontStyle.italic : null,
              ),
            ),
          ),
          // PokeAPI no tiene todas las descripciones en español.
          if (effect != null && ability.shortEffectLanguage == 'en')
            Text(
              'Descripción en inglés',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
        ],
      ),
    );
  }
}
