/// Rutas de la feature de Pokémon. Viven aquí y no en `app/router.dart` para
/// que las pantallas naveguen sin importar la capa `app/`.
abstract final class PokemonRoutes {
  static const catalog = '/';
  static const favorites = '/favoritos';

  /// Patrón de la ficha para `GoRoute`.
  static const detailPattern = '/pokemon/:id';

  /// Ruta de la ficha de [id] (RF-DET).
  static String detail(int id) => '/pokemon/$id';
}
