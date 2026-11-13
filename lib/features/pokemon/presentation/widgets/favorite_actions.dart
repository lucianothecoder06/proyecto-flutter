import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/favorites_providers.dart';
import '../../domain/failures/failure.dart';
import 'catalog_states.dart';
import 'type_style.dart';

/// Marca o desmarca [pokemonId] y avisa con un SnackBar (RF-FAV-01).
///
/// La estrella cambia sola porque los providers de favoritos escuchan la
/// base; aquí solo se informa del resultado o del error.
Future<void> toggleFavorite(
  BuildContext context,
  WidgetRef ref, {
  required int pokemonId,
  required String name,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final label = displayPokemonName(name);
  try {
    final added = await ref
        .read(favoritesRepositoryProvider)
        .toggleFavorite(pokemonId);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? '$label agregado a favoritos'
                : '$label quitado de favoritos',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  } on Failure catch (failure) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failureMessage(failure))));
  }
}
