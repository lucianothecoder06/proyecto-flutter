import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../connectivity/connectivity_providers.dart';
import '../network/simulated_outage.dart';
import 'app_settings.dart';

/// Ruta de la pantalla de ajustes.
const ajustesRoute = '/ajustes';

/// Ajustes de la app: tema (RF-COM-06), idioma (RF-COM-05) y la sección de
/// depuración, que sirve para probar los estados del indicador (PA-08) sin
/// cortar la red del equipo.
class AjustesPage extends ConsumerWidget {
  const AjustesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final outage = ref.watch(simulatedApiOutageProvider);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          _SectionTitle(l10n.settingsAppearance),
          _ChoiceRow<ThemeMode>(
            label: l10n.settingsTheme,
            selected: settings.themeMode,
            onChanged: (mode) => unawaited(notifier.setThemeMode(mode)),
            options: [
              (ThemeMode.system, l10n.themeSystem, Icons.brightness_auto),
              (ThemeMode.light, l10n.themeLight, Icons.light_mode_outlined),
              (ThemeMode.dark, l10n.themeDark, Icons.dark_mode_outlined),
            ],
          ),
          _ChoiceRow<AppLanguage>(
            label: l10n.settingsLanguage,
            selected: settings.language,
            onChanged: (language) => unawaited(notifier.setLanguage(language)),
            options: [
              (AppLanguage.system, l10n.languageSystem, Icons.translate),
              (AppLanguage.es, l10n.languageSpanish, null),
              (AppLanguage.en, l10n.languageEnglish, null),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l10n.settingsSystemHelp,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Divider(height: 32),
          _SectionTitle(l10n.settingsDebug),
          SwitchListTile(
            title: Text(l10n.simulateOutage),
            subtitle: Text(l10n.simulateOutageHelp),
            value: outage,
            onChanged: (down) {
              ref.read(simulatedApiOutageProvider.notifier).setDown(down: down);
              // Sin esto el indicador tardaría hasta 30 s en enterarse.
              unawaited(ref.read(connectivityMonitorProvider).refresh());
            },
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    ),
  );
}

/// Una opción de ajustes con sus valores en un [SegmentedButton]. Si con
/// letra grande no caben en una fila, pasan a una lista de radios.
class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onChanged,
    required this.options,
  });

  final String label;
  final T selected;
  final ValueChanged<T> onChanged;
  final List<(T, String, IconData?)> options;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    if (large) {
      return RadioGroup<T>(
        groupValue: selected,
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
            ),
            for (final (value, text, _) in options)
              RadioListTile<T>(value: value, title: Text(text)),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          SegmentedButton<T>(
            segments: [
              for (final (value, text, icon) in options)
                ButtonSegment(
                  value: value,
                  label: Text(text),
                  icon: icon == null ? null : Icon(icon),
                ),
            ],
            selected: {selected},
            onSelectionChanged: (s) => onChanged(s.single),
          ),
        ],
      ),
    );
  }
}
