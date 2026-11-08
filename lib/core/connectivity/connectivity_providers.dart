import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connectivity_monitor.dart';
import 'connectivity_status.dart';

/// Health check de PokeAPI que usa el monitor (IND-02).
///
/// `core/` no depende de ninguna feature, así que aquí no hay
/// implementación: `main.dart` lo sobrescribe con
/// `PokemonRepository.isServiceAvailable`. Sin esa sobrescritura el monitor
/// falla al crearse y [connectivityStatusProvider] queda en error.
final serviceHealthCheckProvider = Provider<HealthCheck>(
  (ref) => throw UnimplementedError(
    'serviceHealthCheckProvider debe sobrescribirse en el ProviderScope',
  ),
);

/// Acceso a `connectivity_plus`. Las pruebas lo sustituyen por un falso.
final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

/// `true` si alguna interfaz está activa. `connectivity_plus` devuelve
/// `[none]` cuando no hay ninguna.
bool hasNetwork(List<ConnectivityResult> results) =>
    results.any((r) => r != ConnectivityResult.none);

/// Única instancia del [ConnectivityMonitor] en la app. Arranca al leerse por
/// primera vez y se cierra con el `ProviderScope`.
final connectivityMonitorProvider = Provider<ConnectivityMonitor>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  final monitor = ConnectivityMonitor(
    networkChanges: connectivity.onConnectivityChanged.map(hasNetwork),
    checkNetwork: () async =>
        hasNetwork(await connectivity.checkConnectivity()),
    checkHealth: ref.watch(serviceHealthCheckProvider),
  );
  ref.onDispose(monitor.dispose);
  monitor.start();
  return monitor;
});

/// Estado de conectividad ya sin rebotes (IND-02 · IND-06). Es la API que
/// consume el indicador IND-01:
///
/// ```dart
/// final status = ref.watch(connectivityStatusProvider);
/// return switch (status) {
///   AsyncData(value: ConnectivityStatus.online) => /* en línea */,
///   AsyncData(value: ConnectivityStatus.offline) => /* sin conexión */,
///   AsyncData(value: ConnectivityStatus.serviceUnavailable) =>
///     /* PokeAPI no responde */,
///   _ => const SizedBox.shrink(), // aún sin primer health check
/// };
/// ```
///
/// Para forzar una comprobación (p. ej. al tocar el indicador):
/// `ref.read(connectivityMonitorProvider).refresh()`.
///
/// En pruebas de widgets basta con
/// `connectivityStatusProvider.overrideWithValue(const AsyncData(...))`, sin
/// tocar la red ni `connectivity_plus`.
final connectivityStatusProvider = StreamProvider<ConnectivityStatus>(
  (ref) => ref.watch(connectivityMonitorProvider).status,
);
