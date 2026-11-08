import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/connectivity/connectivity_monitor.dart';
import 'package:pokedex/core/connectivity/connectivity_status.dart';

/// Red y PokeAPI falsas que las pruebas cambian a mano.
class FakeEnvironment {
  final network = StreamController<bool>.broadcast();
  bool hasNetwork = true;
  bool serviceUp = true;
  int healthChecks = 0;

  /// Si existe, el health check espera a este Completer.
  Completer<void>? healthGate;

  ConnectivityMonitor monitor() => ConnectivityMonitor(
    networkChanges: network.stream,
    checkNetwork: () async => hasNetwork,
    checkHealth: () async {
      healthChecks++;
      await healthGate?.future;
      return serviceUp;
    },
  );

  /// Cambia la red y avisa al monitor, como haría `connectivity_plus`.
  void setNetwork(bool value) {
    hasNetwork = value;
    network.add(value);
  }
}

void main() {
  const debounce = ConnectivityMonitor.defaultDebounce;
  const poll = ConnectivityMonitor.defaultPollInterval;

  late FakeEnvironment env;

  setUp(() => env = FakeEnvironment());

  /// Arranca el monitor dentro de [async] y acumula lo que publica.
  (ConnectivityMonitor, List<ConnectivityStatus>) startMonitor(
    FakeAsync async,
  ) {
    final monitor = env.monitor();
    final emitted = <ConnectivityStatus>[];
    monitor.status.listen(emitted.add);
    monitor.start();
    async.flushMicrotasks();
    return (monitor, emitted);
  }

  group('arranque', () {
    test('con red y PokeAPI arriba publica online al instante', () {
      fakeAsync((async) {
        final (monitor, emitted) = startMonitor(async);

        expect(emitted, [ConnectivityStatus.online]);
        expect(monitor.current, ConnectivityStatus.online);
        expect(env.healthChecks, 1);
        monitor.dispose();
      });
    });

    test('sin red publica offline sin llamar al health check', () {
      fakeAsync((async) {
        env.hasNetwork = false;
        final (monitor, emitted) = startMonitor(async);

        expect(emitted, [ConnectivityStatus.offline]);
        expect(env.healthChecks, 0);
        monitor.dispose();
      });
    });

    test('con red pero PokeAPI caída publica serviceUnavailable', () {
      fakeAsync((async) {
        env.serviceUp = false;
        final (monitor, emitted) = startMonitor(async);

        expect(emitted, [ConnectivityStatus.serviceUnavailable]);
        monitor.dispose();
      });
    });

    test('un suscriptor tardío recibe el estado actual', () {
      fakeAsync((async) {
        final (monitor, _) = startMonitor(async);
        final lateEmitted = <ConnectivityStatus>[];
        monitor.status.listen(lateEmitted.add);
        async.flushMicrotasks();

        expect(lateEmitted, [ConnectivityStatus.online]);
        monitor.dispose();
      });
    });
  });

  group('antirrebote (IND-06)', () {
    test('un corte más corto que 1.5 s no se publica', () {
      fakeAsync((async) {
        final (monitor, emitted) = startMonitor(async);

        env.setNetwork(false);
        async.elapse(const Duration(milliseconds: 1000));
        env.setNetwork(true);
        async.elapse(debounce * 2);

        expect(emitted, [ConnectivityStatus.online]);
        monitor.dispose();
      });
    });

    test('un corte que dura 1.5 s se publica justo al vencer el plazo', () {
      fakeAsync((async) {
        final (monitor, emitted) = startMonitor(async);

        env.setNetwork(false);
        async.elapse(debounce - const Duration(milliseconds: 1));
        expect(emitted, [ConnectivityStatus.online]);

        async.elapse(const Duration(milliseconds: 1));
        expect(emitted, [
          ConnectivityStatus.online,
          ConnectivityStatus.offline,
        ]);
        monitor.dispose();
      });
    });

    test('eventos repetidos de la red no reinician el plazo', () {
      fakeAsync((async) {
        final (monitor, emitted) = startMonitor(async);

        env.setNetwork(false);
        async.elapse(const Duration(milliseconds: 1000));
        env.setNetwork(false);
        async.elapse(const Duration(milliseconds: 500));

        expect(emitted.last, ConnectivityStatus.offline);
        monitor.dispose();
      });
    });

    test('solo se publica el último de varios estados intermedios', () {
      fakeAsync((async) {
        final (monitor, emitted) = startMonitor(async);

        env.setNetwork(false);
        async.elapse(const Duration(milliseconds: 500));
        env.serviceUp = false;
        env.setNetwork(true);
        async.elapse(debounce);

        expect(emitted, [
          ConnectivityStatus.online,
          ConnectivityStatus.serviceUnavailable,
        ]);
        monitor.dispose();
      });
    });
  });

  group('red sin servicio y recuperación', () {
    test('hay red pero PokeAPI deja de responder → serviceUnavailable', () {
      fakeAsync((async) {
        final (monitor, emitted) = startMonitor(async);

        env.serviceUp = false;
        async.elapse(poll + debounce);

        expect(emitted, [
          ConnectivityStatus.online,
          ConnectivityStatus.serviceUnavailable,
        ]);
        monitor.dispose();
      });
    });

    test('el health check se repite cada 30 s solo mientras hay red', () {
      fakeAsync((async) {
        final (monitor, _) = startMonitor(async);
        expect(env.healthChecks, 1);

        async.elapse(poll * 2);
        expect(env.healthChecks, 3);

        env.setNetwork(false);
        async.elapse(poll * 3);
        expect(env.healthChecks, 3);
        monitor.dispose();
      });
    });

    test('al volver la red comprueba PokeAPI al momento', () {
      fakeAsync((async) {
        env.hasNetwork = false;
        final (monitor, emitted) = startMonitor(async);

        env.setNetwork(true);
        async.flushMicrotasks();
        expect(env.healthChecks, 1);

        async.elapse(debounce);
        expect(emitted, [
          ConnectivityStatus.offline,
          ConnectivityStatus.online,
        ]);
        monitor.dispose();
      });
    });

    test('PokeAPI vuelve tras una caída → online', () {
      fakeAsync((async) {
        env.serviceUp = false;
        final (monitor, emitted) = startMonitor(async);

        env.serviceUp = true;
        async.elapse(poll + debounce);

        expect(emitted, [
          ConnectivityStatus.serviceUnavailable,
          ConnectivityStatus.online,
        ]);
        monitor.dispose();
      });
    });

    test('refresh comprueba ya, sin esperar al ciclo', () {
      fakeAsync((async) {
        env.serviceUp = false;
        final (monitor, emitted) = startMonitor(async);

        env.serviceUp = true;
        monitor.refresh();
        async.elapse(debounce);

        expect(env.healthChecks, 2);
        expect(emitted.last, ConnectivityStatus.online);
        monitor.dispose();
      });
    });

    test('un health check que lanza cuenta como servicio caído', () {
      fakeAsync((async) {
        final monitor = ConnectivityMonitor(
          networkChanges: env.network.stream,
          checkNetwork: () async => true,
          checkHealth: () async => throw StateError('boom'),
        );
        final emitted = <ConnectivityStatus>[];
        monitor.status.listen(emitted.add);
        monitor.start();
        async.flushMicrotasks();

        expect(emitted, [ConnectivityStatus.serviceUnavailable]);
        monitor.dispose();
      });
    });

    test('si se va la red durante el health check, su resultado se ignora', () {
      fakeAsync((async) {
        env.healthGate = Completer<void>();
        final (monitor, emitted) = startMonitor(async);

        env.setNetwork(false);
        async.flushMicrotasks();
        expect(emitted, [ConnectivityStatus.offline]);

        env.healthGate!.complete();
        async.elapse(debounce * 2);
        expect(emitted, [ConnectivityStatus.offline]);
        monitor.dispose();
      });
    });
  });

  group('dispose', () {
    test('cierra el stream y cancela timers y suscripción', () {
      fakeAsync((async) {
        final (monitor, emitted) = startMonitor(async);
        var done = false;
        monitor.status.listen(null, onDone: () => done = true);

        env.setNetwork(false);
        monitor.dispose();
        async.flushMicrotasks();

        expect(done, isTrue);
        expect(env.network.hasListener, isFalse);
        expect(async.pendingTimers, isEmpty);

        async.elapse(poll * 2);
        expect(emitted, [ConnectivityStatus.online]);
        expect(env.healthChecks, 1);
      });
    });

    test('un health check en curso al cerrar no publica nada', () {
      fakeAsync((async) {
        env.healthGate = Completer<void>();
        final monitor = env.monitor();
        final emitted = <ConnectivityStatus>[];
        monitor.status.listen(emitted.add);
        monitor.start();
        async.flushMicrotasks();

        monitor.dispose();
        env.healthGate!.complete();
        async.flushMicrotasks();

        expect(emitted, isEmpty);
        expect(monitor.current, isNull);
      });
    });
  });
}
