import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_providers.dart';
import '../../../../core/connectivity/connectivity_status.dart';
import '../../data/pokemon_providers.dart';
import '../../domain/entities/sync_status.dart';
import 'catalog_provider.dart';

/// Origen y vigencia de lo guardado (IND-05).
final syncStatusProvider = StreamProvider<SyncStatus>(
  (ref) => ref.watch(pokemonRepositoryProvider).watchSyncStatus(),
  retry: (_, _) => null,
);

/// Situación que resume el indicador global (IND-01).
enum IndicatorState {
  /// Aún no hay resultado del primer health check.
  checking,

  /// Hay una descarga del catálogo en curso.
  syncing,

  /// Hay red y PokeAPI responde.
  online,

  /// El sistema no tiene ninguna red.
  offline,

  /// Hay red, pero PokeAPI no responde.
  serviceUnavailable,
}

/// Lo que pinta el indicador: la conexión y el estado de lo guardado.
class DataStatus {
  const DataStatus({required this.state, required this.sync});

  final IndicatorState state;
  final SyncStatus sync;

  @override
  bool operator ==(Object other) =>
      other is DataStatus && other.state == state && other.sync == sync;

  @override
  int get hashCode => Object.hash(state, sync);
}

/// Junta la descarga en curso, la conectividad del `ConnectivityMonitor`
/// (red del sistema + health check de PokeAPI, con antirrebote · IND-02 ·
/// IND-06) y lo guardado, en un solo estado.
///
/// Cuando una sincronización termina o falla pide al monitor una
/// comprobación inmediata: si falló por la red, el indicador pasa a «Sin
/// conexión» sin esperar al siguiente ciclo de 30 s.
final dataStatusProvider = Provider<DataStatus>((ref) {
  ref.listen(catalogSyncProvider, (previous, next) {
    if (previous?.isLoading == true && !next.isLoading) {
      ref.read(connectivityMonitorProvider).refresh();
    }
  });

  final syncing = ref.watch(catalogSyncProvider).isLoading;
  final connectivity = ref.watch(connectivityStatusProvider).value;
  final sync = ref.watch(syncStatusProvider).value ?? SyncStatus.never;

  final state = syncing
      ? IndicatorState.syncing
      : switch (connectivity) {
          null => IndicatorState.checking,
          ConnectivityStatus.online => IndicatorState.online,
          ConnectivityStatus.offline => IndicatorState.offline,
          ConnectivityStatus.serviceUnavailable =>
            IndicatorState.serviceUnavailable,
        };
  return DataStatus(state: state, sync: sync);
});
