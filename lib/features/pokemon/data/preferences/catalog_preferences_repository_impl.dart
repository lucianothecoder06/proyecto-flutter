import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/catalog_query.dart';
import '../../domain/failures/failure.dart';
import '../../domain/repositories/catalog_preferences_repository.dart';
import 'catalog_query_codec.dart';

/// [CatalogPreferencesRepository] sobre `shared_preferences` (RF-FIL-04).
///
/// Se usa en vez de Drift porque es un único valor pequeño y así no hace
/// falta tocar el esquema de la base. La consulta va entera como JSON en una
/// sola clave, de modo que se guarda o se lee completa, nunca a medias.
class CatalogPreferencesRepositoryImpl implements CatalogPreferencesRepository {
  /// Recibe el `Future` de [SharedPreferences.getInstance] para no bloquear
  /// el arranque: la instancia se espera recién al leer o escribir.
  CatalogPreferencesRepositoryImpl(this._preferences);

  /// Clave en las preferencias del dispositivo.
  static const key = 'catalog_query';

  final Future<SharedPreferences> _preferences;

  @override
  Future<CatalogQuery> loadCatalogQuery() async {
    try {
      final preferences = await _preferences;
      final stored = preferences.get(key);
      return CatalogQueryCodec.decode(stored is String ? stored : null);
    } catch (_) {
      // Perder la última búsqueda no debe impedir abrir el catálogo.
      return CatalogQuery.initial;
    }
  }

  @override
  Future<void> saveCatalogQuery(CatalogQuery query) async {
    final bool saved;
    try {
      final preferences = await _preferences;
      saved = await preferences.setString(key, CatalogQueryCodec.encode(query));
    } catch (e) {
      throw StorageFailure(
        'No se pudieron guardar los filtros del catálogo',
        cause: e,
      );
    }
    if (!saved) {
      throw const StorageFailure(
        'No se pudieron guardar los filtros del catálogo',
      );
    }
  }
}
