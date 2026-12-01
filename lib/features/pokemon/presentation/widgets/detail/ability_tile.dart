import 'package:flutter/material.dart';

import '../../../../../l10n/l10n.dart';
import '../../../domain/entities/pokemon_detail.dart';
import 'detail_labels.dart';
import 'effect_summary.dart';

/// Una habilidad (RF-DET-03): nombre, la etiqueta «Oculta» si lo es y su
/// efecto resumido a 160 caracteres como mucho.
///
/// En inglés el nombre sale del nombre interno de PokeAPI (`run-away` →
/// `Run Away`). El efecto se guarda en español y, si PokeAPI no lo tiene,
/// en inglés: cuando no coincide con el idioma de la app se avisa debajo.
class AbilityTile extends StatelessWidget {
  const AbilityTile({required this.ability, super.key});

  final PokemonAbility ability;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final name = l10n.isEnglish
        ? titleCaseApiName(ability.name)
        : prettyApiName(ability.displayName);
    final effectLanguage = ability.shortEffectLanguage;
    final appLanguage = l10n.isEnglish ? 'en' : 'es';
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
              Flexible(child: Text(name, style: theme.textTheme.titleSmall)),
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
                      l10n.abilityHidden,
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
              effect ?? l10n.abilityNoDescription,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: effect == null ? FontStyle.italic : null,
              ),
            ),
          ),
          // PokeAPI no tiene todas las descripciones en español.
          if (effect != null &&
              effectLanguage != null &&
              effectLanguage != appLanguage)
            Text(
              effectLanguage == 'en'
                  ? l10n.descriptionInEnglish
                  : l10n.descriptionInSpanish,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
