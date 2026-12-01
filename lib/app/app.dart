import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/settings/app_settings.dart';
import '../l10n/l10n.dart';
import 'onboarding_page.dart';
import 'router.dart';
import 'theme.dart';

/// La app: tema claro u oscuro (RF-COM-06) e idioma (RF-COM-05) según
/// Ajustes; con «Sistema» siguen al teléfono.
///
/// La primera vez que se abre muestra la introducción (RF-COM-08) en lugar
/// de las rutas; al terminarla o saltarla, pasa al catálogo y ya no vuelve
/// a salir sola. El catálogo se descarga de fondo mientras tanto.
class PokedexApp extends ConsumerWidget {
  const PokedexApp({super.key});

  // Los de Material traducen lo que trae Flutter (el «Atrás» de la AppBar,
  // los menús, el lector de pantalla…).
  static const _delegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    if (!settings.onboardingSeen) {
      return MaterialApp(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: settings.themeMode,
        locale: settings.language.locale,
        supportedLocales: supportedAppLocales,
        localizationsDelegates: _delegates,
        localeResolutionCallback: (device, _) => resolveAppLocale(device),
        home: OnboardingPage(
          onDone: () => unawaited(
            ref.read(appSettingsProvider.notifier).completeOnboarding(),
          ),
        ),
      );
    }
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.language.locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: _delegates,
      localeResolutionCallback: (device, _) => resolveAppLocale(device),
      routerConfig: appRouter,
    );
  }
}
