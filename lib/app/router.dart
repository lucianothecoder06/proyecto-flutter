import 'package:go_router/go_router.dart';

import '../core/widgets/app_shell.dart';
import '../features/pokemon/presentation/pages/pokemon_list_page.dart';

abstract final class AppRoutes {
  static const pokemonList = '/';
}

/// Todas las rutas viven dentro del [ShellRoute], de modo que el indicador
/// (IND-01) que pinta [AppShell] permanece visible al navegar entre pantallas.
final appRouter = GoRouter(
  initialLocation: AppRoutes.pokemonList,
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.pokemonList,
          builder: (context, state) => const PokemonListPage(),
        ),
      ],
    ),
  ],
);
