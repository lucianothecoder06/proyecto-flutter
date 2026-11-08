import '../entities/catalog_query.dart';
import '../failures/failure.dart';

/// Guarda la búsqueda, los filtros y el orden del catálogo entre sesiones
/// (RF-FIL-04).
abstract interface class CatalogPreferencesRepository {
  /// La última [CatalogQuery] guardada, o [CatalogQuery.initial] si no hay
  /// ninguna. No falla: si lo guardado está dañado o viene de una versión
  /// con valores que esta no conoce, esos campos vuelven a su valor por
  /// defecto.
  Future<CatalogQuery> loadCatalogQuery();

  /// Reemplaza la consulta guardada. Termina con [StorageFailure] si no se
  /// pudo escribir.
  Future<void> saveCatalogQuery(CatalogQuery query);
}
