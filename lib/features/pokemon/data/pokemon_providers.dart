import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../domain/repositories/pokemon_repository.dart';
import 'local/pokemon_dao.dart';

/// DAO del catálogo, colgado de la base compartida.
final pokemonDaoProvider = Provider<PokemonDao>(
  (ref) => ref.watch(appDatabaseProvider).pokemonDao,
);

/// Repositorio de Pokémon (RNF-MAN-03). La UI depende de este provider y del
/// contrato [PokemonRepository], nunca de la implementación concreta.
final pokemonRepositoryProvider = Provider<PokemonRepository>((ref) {
  // TODO(OF-18): devolver la implementación de `data/` cuando exista, p. ej.
  // PokemonRepositoryImpl(dao: ref.watch(pokemonDaoProvider),
  //                       dio: ref.watch(dioProvider)).
  throw UnimplementedError('PokemonRepository todavía no tiene implementación');
});
