import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/pokemon_providers.dart';
import '../../domain/entities/pokemon.dart';
import '../../domain/failures/failure.dart';

/// Un Pokémon del catálogo local por su id, o `null` si aún no está
/// guardado. Lo usa la cadena de evolución para pintar el sprite de cada
/// especie sin descargar su ficha.
final pokemonByIdProvider = FutureProvider.autoDispose.family<Pokemon?, int>((
  ref,
  id,
) async {
  try {
    return await ref.watch(pokemonRepositoryProvider).getPokemon(id);
  } on NotFoundFailure {
    return null;
  }
}, retry: (_, _) => null);
