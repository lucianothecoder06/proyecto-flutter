import 'package:go_router/go_router.dart';

import '../core/settings/ajustes_page.dart';
import '../core/settings/app_settings.dart';
import '../core/widgets/app_shell.dart';
import '../features/pokemon/presentation/pages/catalog_page.dart';
import '../features/pokemon/presentation/pages/favorites_page.dart';
import '../features/pokemon/presentation/pages/pokemon_detail_page.dart';
import '../features/pokemon/presentation/pokemon_routes.dart';
import '../features/pokemon/presentation/trivia/trivia_game_page.dart';
import '../features/pokemon/presentation/trivia/trivia_home_page.dart';
import '../features/pokemon/presentation/trivia/trivia_ranking_page.dart';
import 'onboarding_page.dart';

abstract final class AppRoutes {
  static const catalog = PokemonRoutes.catalog;
  static const favorites = PokemonRoutes.favorites;
  static const trivia = PokemonRoutes.trivia;
  static String detail(int id) => PokemonRoutes.detail(id);
}

/// Todas las rutas viven dentro del [ShellRoute], de modo que el indicador
/// (IND-01) permanece visible al navegar entre pantallas.
final appRouter = GoRouter(
  initialLocation: AppRoutes.catalog,
  routes: [
    ShellRoute(
      // El indicador (IND-01) va como icono en la AppBar de cada pantalla
      // (DataStatusIcon), a la izquierda del título en el catálogo.
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: PokemonRoutes.catalog,
          builder: (context, state) => const CatalogPage(),
        ),
        GoRoute(
          path: PokemonRoutes.favorites,
          builder: (context, state) => const FavoritesPage(),
        ),
        GoRoute(
          path: PokemonRoutes.trivia,
          builder: (context, state) => const TriviaHomePage(),
        ),
        GoRoute(
          path: PokemonRoutes.triviaPlay,
          builder: (context, state) => const TriviaGamePage(),
        ),
        GoRoute(
          path: PokemonRoutes.triviaRanking,
          builder: (context, state) => const TriviaRankingPage(),
        ),
        GoRoute(
          path: ajustesRoute,
          builder: (context, state) => const AjustesPage(),
        ),
        // RF-COM-08: la introducción, vuelta a abrir desde Ajustes.
        GoRoute(
          path: onboardingRoute,
          builder: (context, state) =>
              OnboardingPage(onDone: () => context.pop()),
        ),
        GoRoute(
          path: PokemonRoutes.detailPattern,
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '');
            return id == null
                ? const PokemonNotFoundPage()
                : PokemonDetailPage(pokemonId: id);
          },
        ),
      ],
    ),
  ],
);
