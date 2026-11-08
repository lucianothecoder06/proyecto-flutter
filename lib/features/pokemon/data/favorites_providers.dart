import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../domain/repositories/favorites_repository.dart';
import 'favorites_repository_impl.dart';
import 'local/favorites_dao.dart';

/// DAO de favoritos sobre la base compartida. Va en su propio archivo para
/// no mezclar lo local de RF-FAV-01 con la sincronización del catálogo.
final favoritesDaoProvider = Provider<FavoritesDao>(
  (ref) => FavoritesDao(ref.watch(appDatabaseProvider)),
);

/// Repositorio de favoritos. La UI depende del contrato
/// [FavoritesRepository], nunca de la implementación concreta.
final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepositoryImpl(dao: ref.watch(favoritesDaoProvider)),
);
