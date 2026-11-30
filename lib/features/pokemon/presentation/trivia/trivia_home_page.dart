import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/trivia.dart';
import '../pokemon_routes.dart';
import '../widgets/data_status_indicator.dart';
import 'trivia_game_controller.dart';
import 'trivia_strings.dart';

/// Inicio de la trivia: idioma, reglas, «Jugar» y acceso al ranking
/// (RF-TRV-01 · RF-TRV-06). «Jugar» solo se habilita con datos locales
/// suficientes (RF-TRV-05).
class TriviaHomePage extends ConsumerStatefulWidget {
  const TriviaHomePage({super.key});

  @override
  ConsumerState<TriviaHomePage> createState() => _TriviaHomePageState();
}

class _TriviaHomePageState extends ConsumerState<TriviaHomePage> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Tras el cuadro: un provider no se cambia mientras se construye.
    final appLanguage = context.l10n.isEnglish
        ? TriviaLanguage.en
        : TriviaLanguage.es;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(triviaLanguageProvider.notifier).followApp(appLanguage);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(triviaLanguageProvider);
    final strings = TriviaStrings(language);
    final ready = ref.watch(triviaReadyProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.menuTitle),
        actions: const [DataStatusIcon()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.catching_pokemon,
                size: 72,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                strings.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              strings.intro,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Text(strings.languageLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<TriviaLanguage>(
              segments: [
                for (final l in TriviaLanguage.values)
                  ButtonSegment(value: l, label: Text(strings.languageName(l))),
              ],
              selected: {language},
              onSelectionChanged: (s) =>
                  ref.read(triviaLanguageProvider.notifier).set(s.first),
            ),
            const SizedBox(height: 24),
            switch (ready) {
              AsyncData(value: false) => _Notice(text: strings.notEnoughData),
              AsyncData(value: true) => const SizedBox.shrink(),
              AsyncError() => _Notice(text: strings.notEnoughData),
              _ => Text(strings.checking, textAlign: TextAlign.center),
            },
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: ready.value == true
                  ? () => context.push(PokemonRoutes.triviaPlay)
                  : null,
              icon: const Icon(Icons.play_arrow),
              label: Text(strings.play),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => context.push(PokemonRoutes.triviaRanking),
              icon: const Icon(Icons.emoji_events_outlined),
              label: Text(strings.ranking),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: colors.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: colors.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
