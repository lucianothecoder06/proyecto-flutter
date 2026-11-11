import 'package:go_router/go_router.dart';

import '../core/widgets/app_shell.dart';
import '../features/pokemon/presentation/pages/catalog_page.dart';
import '../features/pokemon/presentation/widgets/data_status_indicator.dart';

abstract final class AppRoutes {
  static const catalog = '/';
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
          path: AppRoutes.catalog,
          builder: (context, state) => const CatalogPage(),
        ),
      ],
    ),
  ],
);
