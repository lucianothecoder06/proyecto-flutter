import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Idioma de la interfaz (RF-COM-05). [system] sigue al teléfono: inglés si
/// el teléfono está en inglés y español en cualquier otro caso.
enum AppLanguage {
  system,
  es,
  en;

  /// `null` deja que [MaterialApp] elija según el teléfono.
  Locale? get locale => switch (this) {
    system => null,
    es => const Locale('es'),
    en => const Locale('en'),
  };
}

/// Idiomas que tiene la app; el primero es el de respaldo.
const supportedAppLocales = [Locale('es'), Locale('en')];

/// Elige entre [supportedAppLocales] para el idioma del teléfono: inglés
/// solo si el teléfono está en inglés; con cualquier otro, español.
Locale resolveAppLocale(Locale? device) =>
    device?.languageCode == 'en' ? const Locale('en') : const Locale('es');

/// Ruta de la introducción (RF-COM-08), que también se abre desde Ajustes.
const onboardingRoute = '/bienvenida';

/// Preferencias de la app que el usuario cambia en Ajustes: tema (RF-COM-06)
/// e idioma (RF-COM-05), y si ya vio la introducción (RF-COM-08).
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.language = AppLanguage.system,
    this.onboardingSeen = false,
  });

  final ThemeMode themeMode;
  final AppLanguage language;

  /// `false` solo la primera vez que se abre la app: entonces se muestra la
  /// introducción antes del catálogo.
  final bool onboardingSeen;

  AppSettings copyWith({
    ThemeMode? themeMode,
    AppLanguage? language,
    bool? onboardingSeen,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    language: language ?? this.language,
    onboardingSeen: onboardingSeen ?? this.onboardingSeen,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.language == language &&
      other.onboardingSeen == onboardingSeen;

  @override
  int get hashCode => Object.hash(themeMode, language, onboardingSeen);
}

/// Dónde se guardan los [AppSettings].
abstract interface class AppSettingsStore {
  AppSettings read();
  Future<void> write(AppSettings settings);
}

/// Guarda los ajustes en `shared_preferences`. Se crea en `main` con la
/// instancia ya cargada, así el primer cuadro ya sale con el tema y el
/// idioma elegidos, sin un parpadeo del tema del sistema.
class SharedPreferencesAppSettingsStore implements AppSettingsStore {
  SharedPreferencesAppSettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _themeKey = 'app.themeMode';
  static const _languageKey = 'app.language';
  static const _onboardingKey = 'app.onboardingSeen';

  @override
  AppSettings read() => AppSettings(
    themeMode:
        _byName(ThemeMode.values, _prefs.getString(_themeKey)) ??
        ThemeMode.system,
    language:
        _byName(AppLanguage.values, _prefs.getString(_languageKey)) ??
        AppLanguage.system,
    onboardingSeen: _prefs.getBool(_onboardingKey) ?? false,
  );

  @override
  Future<void> write(AppSettings settings) async {
    await _prefs.setString(_themeKey, settings.themeMode.name);
    await _prefs.setString(_languageKey, settings.language.name);
    await _prefs.setBool(_onboardingKey, settings.onboardingSeen);
  }

  static T? _byName<T extends Enum>(List<T> values, String? name) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return null;
  }
}

/// En memoria: lo que se usa en pruebas y si no se sobrescribe el provider.
class InMemoryAppSettingsStore implements AppSettingsStore {
  InMemoryAppSettingsStore([this._settings = const AppSettings()]);

  AppSettings _settings;

  @override
  AppSettings read() => _settings;

  @override
  Future<void> write(AppSettings settings) async => _settings = settings;
}

/// En la app se sobrescribe en `main` con [SharedPreferencesAppSettingsStore].
final appSettingsStoreProvider = Provider<AppSettingsStore>(
  (ref) => InMemoryAppSettingsStore(),
);

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(appSettingsStoreProvider).read();

  Future<void> setThemeMode(ThemeMode mode) =>
      _save(state.copyWith(themeMode: mode));

  Future<void> setLanguage(AppLanguage language) =>
      _save(state.copyWith(language: language));

  /// Marca la introducción como vista: no vuelve a salir al abrir la app.
  Future<void> completeOnboarding() =>
      _save(state.copyWith(onboardingSeen: true));

  /// Cambia al momento y guarda después: la pantalla no espera al disco.
  Future<void> _save(AppSettings settings) {
    state = settings;
    return ref.read(appSettingsStoreProvider).write(settings);
  }
}
