import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/catalog_preferences_repository.dart';
import 'catalog_preferences_repository_impl.dart';

/// Preferencias del catálogo (RF-FIL-04). En pruebas basta con
/// `SharedPreferences.setMockInitialValues({...})` antes de leerlo, o con
/// sobrescribir este provider con un repositorio falso.
final catalogPreferencesRepositoryProvider =
    Provider<CatalogPreferencesRepository>(
      (ref) =>
          CatalogPreferencesRepositoryImpl(SharedPreferences.getInstance()),
    );
