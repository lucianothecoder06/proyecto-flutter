import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/connectivity/connectivity_providers.dart';
import 'package:pokedex/core/connectivity/connectivity_status.dart';

/// `connectivity_plus` falso: siempre con Wi-Fi salvo que se diga otra cosa.
class FakeConnectivity implements Connectivity {
  final changes = StreamController<List<ConnectivityResult>>.broadcast();
  List<ConnectivityResult> current = const [ConnectivityResult.wifi];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => changes.stream;

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => current;
}

void main() {
  group('hasNetwork', () {
    test('[none] es sin red', () {
      expect(hasNetwork(const [ConnectivityResult.none]), isFalse);
      expect(hasNetwork(const []), isFalse);
    });

    test('cualquier interfaz activa cuenta como red', () {
      expect(hasNetwork(const [ConnectivityResult.mobile]), isTrue);
      expect(
        hasNetwork(const [ConnectivityResult.none, ConnectivityResult.vpn]),
        isTrue,
      );
    });
  });

  group('connectivityStatusProvider', () {
    late FakeConnectivity connectivity;
    late ProviderContainer container;

    ProviderContainer build({required bool serviceUp}) => ProviderContainer(
      overrides: [
        connectivityProvider.overrideWithValue(connectivity),
        serviceHealthCheckProvider.overrideWithValue(() async => serviceUp),
      ],
    );

    /// Primer estado publicado. Escucha antes de leer: en Riverpod 3 un
    /// provider sin oyentes queda en pausa y su `future` no se resuelve.
    Future<ConnectivityStatus> firstStatus() {
      container.listen(connectivityStatusProvider, (_, _) {});
      return container.read(connectivityStatusProvider.future);
    }

    setUp(() => connectivity = FakeConnectivity());

    tearDown(() async {
      container.dispose();
      await connectivity.changes.close();
    });

    test('con red y PokeAPI arriba emite online', () async {
      container = build(serviceUp: true);

      expect(await firstStatus(), ConnectivityStatus.online);
    });

    test('con red y PokeAPI caída emite serviceUnavailable', () async {
      container = build(serviceUp: false);

      expect(await firstStatus(), ConnectivityStatus.serviceUnavailable);
    });

    test('sin red emite offline', () async {
      connectivity.current = const [ConnectivityResult.none];
      container = build(serviceUp: true);

      expect(await firstStatus(), ConnectivityStatus.offline);
    });

    test('el monitor es único y se cierra con el contenedor', () async {
      container = build(serviceUp: true);
      final monitor = container.read(connectivityMonitorProvider);
      await firstStatus();

      expect(container.read(connectivityMonitorProvider), same(monitor));
      expect(connectivity.changes.hasListener, isTrue);

      container.dispose();
      await pumpEventQueue();
      expect(connectivity.changes.hasListener, isFalse);
    });
  });
}
