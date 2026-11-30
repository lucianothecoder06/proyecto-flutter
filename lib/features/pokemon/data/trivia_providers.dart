import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../domain/repositories/trivia_repository.dart';
import 'pokemon_providers.dart';
import 'trivia_repository_impl.dart';

/// Repositorio de la trivia (RF-TRV). La UI solo conoce el contrato.
final triviaRepositoryProvider = Provider<TriviaRepository>(
  (ref) => TriviaRepositoryImpl(
    dao: ref.watch(appDatabaseProvider).triviaDao,
    pokemon: ref.watch(pokemonRepositoryProvider),
  ),
);
