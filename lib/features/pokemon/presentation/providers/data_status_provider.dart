import 'dart:async';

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

/// Estado del indicador a partir de sus dos fuentes, sin tiempos (IND-03).
///
/// «Sin conexión» y «Servicio no disponible» ganan a «Sincronizando»: sin red
/// la descarga solo está esperando entre reintentos, y decir que sincroniza
/// sería falso. Con red, una descarga en curso se ve como «Sincronizando».
IndicatorState resolveIndicatorState({
  required bool syncing,
  required ConnectivityStatus? connectivity,
}) => switch (connectivity) {
  ConnectivityStatus.offline => IndicatorState.offline,
  ConnectivityStatus.serviceUnavailable => IndicatorState.serviceUnavailable,
  _ when syncing => IndicatorState.syncing,
  null => IndicatorState.checking,
  ConnectivityStatus.online => IndicatorState.online,
};

/// Junta la descarga en curso, la conectividad del `ConnectivityMonitor`
/// (red del sistema + health check de PokeAPI, con antirrebote · IND-02 ·
/// IND-06) y lo guardado, en un solo estado.
final dataStatusProvider = NotifierProvider<DataStatusNotifier, DataStatus>(
  DataStatusNotifier.new,
);

/// Calcula [DataStatus] y evita los parpadeos de «Sincronizando» (IND-07):
///
/// - Una descarga que dura menos de [syncShowDelay] no llega a mostrarse
///   (p. ej. retomar un catálogo ya completo, que acaba al instante).
/// - Una vez visible, «Sincronizando» se queda al menos [syncMinVisible],
///   aunque la descarga termine antes, para que se alcance a leer.
///
/// Los cambios de red ya llegan sin rebotes del monitor (IND-06), así que
/// pasan tal cual.
///
/// Además:
/// - Cuando una sincronización termina o falla pide al monitor una
///   comprobación inmediata: si falló por la red, el indicador pasa a «Sin
///   conexión» sin esperar al siguiente ciclo de 30 s.
/// - Si la descarga falló y la conexión vuelve a «En línea», la retoma sola
///   desde donde quedó (PA-12): el indicador pasa de «Sin conexión» o
///   «Servicio no disponible» a «Sincronizando» y luego a «En línea».
class DataStatusNotifier extends Notifier<DataStatus> {
  static const syncShowDelay = Duration(milliseconds: 500);
  static const syncMinVisible = Duration(seconds: 1);

  var _syncing = false;
  var _syncFailed = false;
  var _syncShown = false;
  ConnectivityStatus? _connectivity;
  var _saved = SyncStatus.never;
  Timer? _showTimer;
  Timer? _holdTimer;

  @override
  DataStatus build() {
    ref.onDispose(() {
      _showTimer?.cancel();
      _holdTimer?.cancel();
    });

    // Solo `listen`, nada de `watch`: así `build` corre una sola vez y los
    // temporizadores y los campos no se reinician con cada cambio.
    ref.listen(catalogSyncProvider, (previous, next) {
      if (previous?.isLoading == true && !next.isLoading) {
        unawaited(ref.read(connectivityMonitorProvider).refresh());
      }
      _syncFailed = next.hasError && !next.isLoading;
      _setSyncing(next.isLoading);
    });
    ref.listen(connectivityStatusProvider, (previous, next) {
      final before = _connectivity;
      _connectivity = next.value;
      if (before != null &&
          before != ConnectivityStatus.online &&
          _connectivity == ConnectivityStatus.online &&
          _syncFailed &&
          !_syncing) {
        ref.invalidate(catalogSyncProvider);
      }
      _emit();
    });
    ref.listen(syncStatusProvider, (_, next) {
      _saved = next.value ?? SyncStatus.never;
      _emit();
    });

    final sync = ref.read(catalogSyncProvider);
    _syncFailed = sync.hasError && !sync.isLoading;
    _connectivity = ref.read(connectivityStatusProvider).value;
    _saved = ref.read(syncStatusProvider).value ?? SyncStatus.never;
    _syncing = sync.isLoading;
    if (_syncing) _scheduleShow();
    return _compute();
  }

  void _setSyncing(bool syncing) {
    if (syncing == _syncing) return;
    _syncing = syncing;
    if (syncing) {
      _scheduleShow();
    } else {
      _showTimer?.cancel();
      _showTimer = null;
    }
    _emit();
  }

  void _scheduleShow() {
    if (_syncShown || _showTimer != null) return;
    _showTimer = Timer(syncShowDelay, () {
      _showTimer = null;
      if (!_syncing) return;
      _syncShown = true;
      _holdTimer = Timer(syncMinVisible, () {
        _holdTimer = null;
        _emit();
      });
      _emit();
    });
  }

  DataStatus _compute() {
    if (_syncShown && !_syncing && _holdTimer == null) _syncShown = false;
    return DataStatus(
      state: resolveIndicatorState(
        syncing: _syncShown,
        connectivity: _connectivity,
      ),
      sync: _saved,
    );
  }

  void _emit() {
    final next = _compute();
    if (next != state) state = next;
  }
}
