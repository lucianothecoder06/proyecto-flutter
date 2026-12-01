import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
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
  final l10n = context.l10n;
  final label = displayPokemonName(name);
  // Microinteracción (RF-COM-03): un toque corto al marcar o quitar.
  unawaited(HapticFeedback.selectionClick());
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
                ? l10n.addedToFavorites(label)
                : l10n.removedFromFavorites(label),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  } on Failure catch (failure) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failureMessage(failure, l10n))));
  }
}
