import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../connectivity/connectivity_providers.dart';
import '../network/simulated_outage.dart';
import 'app_settings.dart';
import 'settings_choice.dart';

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
          SettingsChoice<ThemeMode>(
            label: l10n.settingsTheme,
            selected: settings.themeMode,
            onChanged: (mode) => unawaited(notifier.setThemeMode(mode)),
            options: [
              (ThemeMode.system, l10n.themeSystem, Icons.brightness_auto),
              (ThemeMode.light, l10n.themeLight, Icons.light_mode_outlined),
              (ThemeMode.dark, l10n.themeDark, Icons.dark_mode_outlined),
            ],
          ),
          SettingsChoice<AppLanguage>(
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
          ListTile(
            leading: const Icon(Icons.waving_hand_outlined),
            title: Text(l10n.onboardingReplay),
            onTap: () => context.push(onboardingRoute),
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
          const Divider(height: 32),
          _SectionTitle(l10n.settingsAbout),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.settingsMadeBy),
            subtitle: const Text('Oscar Luciano y Miguel Rodriguez'),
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
