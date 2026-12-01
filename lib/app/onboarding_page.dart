import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/settings/app_settings.dart';
import '../core/settings/settings_choice.dart';
import '../features/pokemon/presentation/providers/data_status_provider.dart';
import '../features/pokemon/presentation/widgets/data_status_indicator.dart';
import '../features/pokemon/presentation/widgets/favorite_star.dart';
import '../features/pokemon/presentation/widgets/motion.dart';
import '../l10n/l10n.dart';

/// Introducción de la app (RF-COM-08), en cuatro pasos: cómo funciona sin
/// conexión, qué dice el indicador, lo que se puede hacer y, al final, el
/// idioma y el tema.
///
/// Sale sola la primera vez que se abre la app y luego desde Ajustes. Es
/// local: no espera a la red, y mientras se lee, el catálogo ya se está
/// descargando de fondo (OF-03). [onDone] se llama con «Empezar» y con
/// «Omitir».
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({required this.onDone, super.key});

  final VoidCallback onDone;

  static const steps = 4;

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pages = PageController();
  var _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  bool get _isLast => _index == OnboardingPage.steps - 1;

  void _goTo(int page) {
    final duration = Motion.of(context, const Duration(milliseconds: 300));
    if (duration == Duration.zero) {
      _pages.jumpToPage(page);
    } else {
      unawaited(
        _pages.animateToPage(
          page,
          duration: duration,
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  /// «Atrás», los puntos de avance y «Siguiente» / «Empezar». Con la letra
  /// grande (RNF-ACC) no caben en una fila: los puntos suben a la suya.
  Widget _controls(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final back = _index == 0
        ? null
        : TextButton(
            onPressed: () => _goTo(_index - 1),
            child: Text(l10n.onboardingBack),
          );
    final forward = FilledButton(
      onPressed: _isLast ? widget.onDone : () => _goTo(_index + 1),
      child: Text(_isLast ? l10n.onboardingStart : l10n.onboardingNext),
    );
    final dots = Semantics(
      label: l10n.onboardingStep(_index + 1, OnboardingPage.steps),
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < OnboardingPage.steps; i++)
            AnimatedContainer(
              duration: Motion.of(context, Motion.short),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == _index ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == _index ? colors.primary : colors.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );

    if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          dots,
          const SizedBox(height: 8),
          // Si ni así caben, «Siguiente» baja debajo de «Atrás».
          OverflowBar(
            alignment: back == null
                ? MainAxisAlignment.end
                : MainAxisAlignment.spaceBetween,
            overflowAlignment: OverflowBarAlignment.end,
            overflowSpacing: 8,
            children: [?back, forward],
          ),
        ],
      );
    }
    return Row(
      children: [
        // Mismo ancho con y sin «Atrás»: los puntos no se mueven.
        SizedBox(width: 96, child: back),
        Expanded(child: dots),
        forward,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          if (!_isLast)
            TextButton(
              onPressed: widget.onDone,
              child: Text(l10n.onboardingSkip),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                children: const [
                  _OfflineStep(),
                  _StatusStep(),
                  _ExtrasStep(),
                  _SetupStep(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: _controls(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un paso: icono grande, título y contenido. Se desplaza si con letra
/// grande no cabe (RNF-ACC).
class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                icon,
                size: 44,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge,
    ),
  );
}

/// Icono pequeño y texto, para las listas de cada paso.
class _Point extends StatelessWidget {
  const _Point({
    required this.icon,
    required this.text,
    this.title,
    this.iconColor,
  });

  final Widget icon;
  final String text;
  final String? title;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = this.title;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: IconTheme.merge(
                data: IconThemeData(
                  color: iconColor ?? theme.colorScheme.primary,
                ),
                child: icon,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(title, style: theme.textTheme.titleSmall),
                  Text(text, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineStep extends StatelessWidget {
  const _OfflineStep();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Step(
      icon: Icons.offline_bolt_outlined,
      title: l10n.onboardingOfflineTitle,
      children: [
        _Body(l10n.onboardingOfflineBody),
        _Point(
          icon: const Icon(Icons.download_outlined),
          text: l10n.onboardingOfflinePoint1,
        ),
        _Point(
          icon: const Icon(Icons.save_outlined),
          text: l10n.onboardingOfflinePoint2,
        ),
      ],
    );
  }
}

/// Los cuatro estados del indicador, con su icono y su nombre reales
/// (los de `indicatorVisuals`), para reconocerlos luego en la AppBar.
class _StatusStep extends StatelessWidget {
  const _StatusStep();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final states = [
      (IndicatorState.online, l10n.onboardingStatusOnline),
      (IndicatorState.syncing, l10n.onboardingStatusSyncing),
      (IndicatorState.offline, l10n.onboardingStatusOffline),
      (IndicatorState.serviceUnavailable, l10n.onboardingStatusUnavailable),
    ];
    return _Step(
      icon: Icons.cloud_done_outlined,
      title: l10n.onboardingStatusTitle,
      children: [
        _Body(l10n.onboardingStatusBody),
        for (final (state, text) in states)
          Builder(
            builder: (context) {
              final (icon, title, _, _) = indicatorVisuals(state, colors, l10n);
              return _Point(
                icon: Icon(icon),
                iconColor: switch (state) {
                  IndicatorState.offline ||
                  IndicatorState.serviceUnavailable => colors.error,
                  IndicatorState.syncing => colors.tertiary,
                  _ => colors.onSurfaceVariant,
                },
                title: title,
                text: text,
              );
            },
          ),
      ],
    );
  }
}

class _ExtrasStep extends StatelessWidget {
  const _ExtrasStep();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return _Step(
      icon: Icons.catching_pokemon,
      title: l10n.onboardingExtrasTitle,
      children: [
        _Point(
          icon: const Icon(Icons.star_rounded),
          iconColor: favoriteStarColor(colors),
          text: l10n.onboardingExtrasFavorites,
        ),
        _Point(
          icon: const Icon(Icons.style_outlined),
          text: l10n.onboardingExtrasCard,
        ),
        _Point(
          icon: const Icon(Icons.quiz_outlined),
          text: l10n.onboardingExtrasTrivia,
        ),
      ],
    );
  }
}

/// Último paso: idioma y tema, que se aplican al momento (RF-COM-05 ·
/// RF-COM-06).
class _SetupStep extends ConsumerWidget {
  const _SetupStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    return _Step(
      icon: Icons.tune,
      title: l10n.onboardingSetupTitle,
      children: [
        _Body(l10n.onboardingSetupBody),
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
      ],
    );
  }
}
