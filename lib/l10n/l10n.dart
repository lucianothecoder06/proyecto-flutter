import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Textos en español: los que se usan si no hay [AppLocalizations] en el
/// árbol (pruebas de un widget suelto) y en funciones sin `BuildContext`.
final AppLocalizations spanishStrings = lookupAppLocalizations(
  const Locale('es'),
);

/// `context.l10n.retry` (RF-COM-05).
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      spanishStrings;
}

/// `true` si [l10n] es inglés; para las tablas de nombres (juegos, objetos,
/// regiones) que viven en Dart y no en los ARB.
extension AppLocalizationsLanguage on AppLocalizations {
  bool get isEnglish => localeName.startsWith('en');
}
