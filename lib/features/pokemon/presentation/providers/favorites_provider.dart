import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/favorites_providers.dart';
import '../../domain/entities/pokemon.dart';

// Lecturas de favoritos para la UI (RF-FAV-01 · RF-FAV-04). Para marcar o
// desmarcar se llama directo al repositorio:
// `ref.read(favoritesRepositoryProvider).toggleFavorite(id)`; estos streams
// vuelven a emitir solos cuando la escritura termina.
//
// Igual que en el catálogo, se apaga el reintento automático de Riverpod 3
// para que un error de la base se muestre en vez de quedarse cargando.

/// Lista de favoritos en orden de agregado (RF-FAV-04).
final favoritesProvider = StreamProvider<List<Pokemon>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchFavorites(),
  retry: (_, _) => null,
);

/// Ids de los favoritos. El catálogo pinta todas sus estrellas con este
/// conjunto, sin una consulta por fila.
final favoriteIdsProvider = StreamProvider<Set<int>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchFavoriteIds(),
  retry: (_, _) => null,
);

/// Si un Pokémon es favorito, para la pantalla de detalle.
final isFavoriteProvider = StreamProvider.family<bool, int>(
  (ref, pokemonId) =>
      ref.watch(favoritesRepositoryProvider).watchIsFavorite(pokemonId),
  retry: (_, _) => null,
);
