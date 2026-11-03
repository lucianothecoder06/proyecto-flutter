import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../domain/repositories/pokemon_repository.dart';
import 'local/pokemon_dao.dart';
import 'remote/pokemon_remote_data_source.dart';
import 'sync/sync_coordinator.dart';

/// DAO del catálogo, colgado de la base compartida.
final pokemonDaoProvider = Provider<PokemonDao>(
  (ref) => ref.watch(appDatabaseProvider).pokemonDao,
);

/// Fuente remota de PokeAPI sobre el Dio compartido (OF-01).
final pokemonRemoteDataSourceProvider = Provider<PokemonRemoteDataSource>(
  (ref) => PokemonRemoteDataSource(ref.watch(dioProvider)),
);

/// Coordinador de sincronización. Una sola instancia en la app para que el
/// single-flight (RNF-RES-03) funcione entre todos los que lo llamen.
final syncCoordinatorProvider = Provider<SyncCoordinator>(
  (ref) => SyncCoordinator(
    database: ref.watch(appDatabaseProvider),
    remote: ref.watch(pokemonRemoteDataSourceProvider),
  ),
);

/// Repositorio de Pokémon (RNF-MAN-03). La UI depende de este provider y del
/// contrato [PokemonRepository], nunca de la implementación concreta.
final pokemonRepositoryProvider = Provider<PokemonRepository>((ref) {
  // TODO(OF-18): devolver la implementación de `data/` cuando exista, p. ej.
  // PokemonRepositoryImpl(dao: ref.watch(pokemonDaoProvider),
  //                       dio: ref.watch(dioProvider)).
  throw UnimplementedError('PokemonRepository todavía no tiene implementación');
});
