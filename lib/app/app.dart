import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/settings/app_settings.dart';
import '../l10n/l10n.dart';
import 'router.dart';
import 'theme.dart';

/// La app: tema claro u oscuro (RF-COM-06) e idioma (RF-COM-05) según
/// Ajustes; con «Sistema» siguen al teléfono.
class PokedexApp extends ConsumerWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.language.locale,
      supportedLocales: supportedAppLocales,
      // Los de Material traducen lo que trae Flutter (el «Atrás» de la
      // AppBar, los menús, el lector de pantalla…).
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (device, _) => resolveAppLocale(device),
      routerConfig: appRouter,
    );
  }
}
