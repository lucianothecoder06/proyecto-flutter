/// Rutas de la feature de Pokémon. Viven aquí y no en `app/router.dart` para
/// que las pantallas naveguen sin importar la capa `app/`.
abstract final class PokemonRoutes {
  static const catalog = '/';
  static const favorites = '/favoritos';

  /// Patrón de la ficha para `GoRoute`.
  static const detailPattern = '/pokemon/:id';

  /// Trivia (RF-TRV): inicio, partida y ranking.
  static const trivia = '/trivia';
  static const triviaPlay = '/trivia/jugar';
  static const triviaRanking = '/trivia/ranking';

  /// Ruta de la ficha de [id] (RF-DET).
  static String detail(int id) => '/pokemon/$id';
}
