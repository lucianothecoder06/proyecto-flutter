import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/pokemon_providers.dart';
import '../../domain/entities/sync_status.dart';
import 'catalog_provider.dart';

/// Cada cuánto se vuelve a preguntar a PokeAPI si responde (IND-02).
/// En pruebas se sobrescribe para no dejar temporizadores colgando.
final healthCheckIntervalProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 20),
);

/// `true` si PokeAPI responde. Se repite cada [healthCheckIntervalProvider]
/// y cada vez que la sincronización termina o falla, para que el indicador
/// cambie a «Sin conexión» en cuanto se corta la red.
final serviceAvailableProvider = FutureProvider<bool>((ref) {
  final timer = Timer(
    ref.watch(healthCheckIntervalProvider),
    ref.invalidateSelf,
  );
  ref.onDispose(timer.cancel);
  ref.listen(catalogSyncProvider, (previous, next) {
    if (previous?.isLoading == true && !next.isLoading) ref.invalidateSelf();
  });
  return ref.watch(pokemonRepositoryProvider).isServiceAvailable();
}, retry: (_, _) => null);

/// Origen y vigencia de lo guardado (IND-05).
final syncStatusProvider = StreamProvider<SyncStatus>(
  (ref) => ref.watch(pokemonRepositoryProvider).watchSyncStatus(),
  retry: (_, _) => null,
);

/// Situación de la conexión que resume el indicador global (IND-01).
enum ConnectionState {
  /// Aún no se sabe si PokeAPI responde.
  checking,

  /// Hay una descarga del catálogo en curso.
  syncing,

  /// PokeAPI responde y no hay nada descargándose.
  online,

  /// PokeAPI no responde: la app trabaja solo con la base local.
  offline,
}

/// Lo que pinta el indicador: la conexión y el estado de lo guardado.
class DataStatus {
  const DataStatus({required this.connection, required this.sync});

  final ConnectionState connection;
  final SyncStatus sync;

  @override
  bool operator ==(Object other) =>
      other is DataStatus &&
      other.connection == connection &&
      other.sync == sync;

  @override
  int get hashCode => Object.hash(connection, sync);
}

/// Junta la descarga en curso, el health check y lo guardado en un solo
/// estado. Mientras se repite el health check se conserva el último
/// resultado, así el indicador no parpadea cada 20 s.
final dataStatusProvider = Provider<DataStatus>((ref) {
  final syncing = ref.watch(catalogSyncProvider).isLoading;
  final available = ref.watch(serviceAvailableProvider).value;
  final sync = ref.watch(syncStatusProvider).value ?? SyncStatus.never;

  final connection = switch ((syncing, available)) {
    (true, _) => ConnectionState.syncing,
    (_, null) => ConnectionState.checking,
    (_, true) => ConnectionState.online,
    (_, false) => ConnectionState.offline,
  };
  return DataStatus(connection: connection, sync: sync);
});
