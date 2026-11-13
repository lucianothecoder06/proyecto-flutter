import 'package:go_router/go_router.dart';

import '../core/widgets/app_shell.dart';
import '../features/pokemon/presentation/pages/catalog_page.dart';
import '../features/pokemon/presentation/pages/favorites_page.dart';
import '../features/pokemon/presentation/pages/pokemon_detail_page.dart';
import '../features/pokemon/presentation/pokemon_routes.dart';
import '../features/pokemon/presentation/widgets/data_status_indicator.dart';

abstract final class AppRoutes {
  static const catalog = PokemonRoutes.catalog;
  static const favorites = PokemonRoutes.favorites;
  static String detail(int id) => PokemonRoutes.detail(id);
}

/// Todas las rutas viven dentro del [ShellRoute], de modo que el indicador
/// (IND-01) que pinta [AppShell] permanece visible al navegar entre pantallas.
final appRouter = GoRouter(
  initialLocation: AppRoutes.catalog,
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(indicator: const DataStatusIndicator(), child: child),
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
