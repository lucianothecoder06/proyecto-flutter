import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/connectivity/connectivity_providers.dart';
import '../../../core/connectivity/connectivity_status.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/repositories/pokemon_repository.dart';
import 'local/pokemon_dao.dart';
import 'local/pokemon_detail_dao.dart';
import 'pokemon_repository_impl.dart';
import 'remote/pokemon_remote_data_source.dart';
import 'sync/catalog_integrity.dart';
import 'sync/sync_coordinator.dart';

/// DAO del catálogo, colgado de la base compartida.
final pokemonDaoProvider = Provider<PokemonDao>(
  (ref) => ref.watch(appDatabaseProvider).pokemonDao,
);

/// DAO de la ficha de cada Pokémon (RF-DET).
final pokemonDetailDaoProvider = Provider<PokemonDetailDao>(
  (ref) => ref.watch(appDatabaseProvider).pokemonDetailDao,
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

/// Revisión de alteraciones del catálogo (OF-19). Una sola instancia, para
/// que su single-flight alcance a todos los que la disparan.
final catalogIntegrityProvider = Provider<CatalogIntegrity>(
  (ref) => CatalogIntegrity(
    database: ref.watch(appDatabaseProvider),
    fetchById: (id) =>
        ref.read(pokemonRemoteDataSourceProvider).fetchCatalogPokemon(id),
  ),
);

/// Repositorio de Pokémon (RNF-MAN-03). La UI depende de este provider y del
/// contrato [PokemonRepository], nunca de la implementación concreta.
final pokemonRepositoryProvider = Provider<PokemonRepository>(
  (ref) => PokemonRepositoryImpl(
    dao: ref.watch(pokemonDaoProvider),
    detailDao: ref.watch(pokemonDetailDaoProvider),
    remote: ref.watch(pokemonRemoteDataSourceProvider),
    sync: ref.watch(syncCoordinatorProvider),
    integrity: ref.watch(catalogIntegrityProvider),
    isOnline: () =>
        ref.read(connectivityStatusProvider).value == ConnectivityStatus.online,
  ),
);
