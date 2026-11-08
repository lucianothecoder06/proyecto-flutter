import 'dart:async';

import 'connectivity_status.dart';

/// Consulta puntual: `true` si el sistema reporta alguna interfaz de red.
typedef NetworkCheck = Future<bool> Function();

/// Health check de PokeAPI (IND-02). Debe devolver `false` ante cualquier
/// fallo en lugar de lanzar; si lanza, el monitor lo trata como `false`.
typedef HealthCheck = Future<bool> Function();

/// Combina los cambios de red del sistema con el health check de PokeAPI y
/// publica un [ConnectivityStatus] estable (IND-02 · IND-06).
///
/// Dart puro: no conoce Flutter ni `connectivity_plus`. Recibe la red como un
/// `Stream<bool>` y el health check como función, así las pruebas lo manejan
/// con `fake_async` sin red real.
///
/// Cuándo se ejecuta el health check:
/// - al arrancar ([start]), si hay red;
/// - cada vez que la red vuelve (sin red → con red);
/// - cada [pollInterval] mientras hay red, para notar que PokeAPI se cae o
///   vuelve sin que cambie la interfaz;
/// - a demanda con [refresh] (p. ej. un botón «Reintentar»).
///
/// Antirrebote (IND-06): el primer estado se publica en cuanto se conoce; los
/// siguientes cambios solo se publican si el nuevo estado se mantiene durante
/// [debounce]. Si en ese tiempo se vuelve al estado publicado, no se emite
/// nada: así un corte de un segundo no hace parpadear el indicador.
class ConnectivityMonitor {
  ConnectivityMonitor({
    required this._networkChanges,
    required this._checkNetwork,
    required this._checkHealth,
    this.debounce = defaultDebounce,
    this.pollInterval = defaultPollInterval,
  });

  /// Tiempo que un estado nuevo debe mantenerse antes de publicarse (IND-06).
  static const defaultDebounce = Duration(milliseconds: 1500);

  /// Intervalo del health check periódico. 30 s detecta una caída de PokeAPI
  /// en menos de medio minuto sin gastar batería ni cuota: la consulta de
  /// salud pide un solo Pokémon.
  static const defaultPollInterval = Duration(seconds: 30);

  final Stream<bool> _networkChanges;
  final NetworkCheck _checkNetwork;
  final HealthCheck _checkHealth;

  final Duration debounce;
  final Duration pollInterval;

  final _controller = StreamController<ConnectivityStatus>.broadcast();
  StreamSubscription<bool>? _networkSub;
  Timer? _debounceTimer;
  Timer? _pollTimer;

  ConnectivityStatus? _current;
  ConnectivityStatus? _pending;
  bool? _hasNetwork;

  /// Sube con cada cambio de red o health check nuevo; un resultado que llega
  /// con una generación vieja se descarta.
  int _generation = 0;
  bool _started = false;
  bool _disposed = false;

  /// Último estado publicado; `null` hasta el primer health check.
  ConnectivityStatus? get current => _current;

  /// Estados publicados, ya sin rebotes. Quien se suscribe recibe primero
  /// [current] (si existe) y luego cada cambio. Nunca repite un estado.
  Stream<ConnectivityStatus> get status => Stream<ConnectivityStatus>.multi((
    listener,
  ) {
    final current = _current;
    if (current != null) listener.add(current);
    if (_disposed) {
      listener.close();
      return;
    }
    final sub = _controller.stream.listen(listener.add, onDone: listener.close);
    // Sin devolver el Future de la cancelación: si se devuelve, el `done`
    // espera a un Future de la zona raíz y bajo `fake_async` nunca llega.
    listener.onCancel = () => unawaited(sub.cancel());
  });

  /// Empieza a escuchar la red y lanza la primera comprobación. Llamarlo dos
  /// veces no tiene efecto.
  void start() {
    if (_started || _disposed) return;
    _started = true;
    _networkSub = _networkChanges.listen(_onNetwork);
    _pollTimer = Timer.periodic(pollInterval, (_) {
      if (_hasNetwork ?? false) unawaited(_runHealthCheck());
    });
    unawaited(_initialCheck());
  }

  /// Repite el health check ya, sin esperar al siguiente ciclo.
  Future<void> refresh() async {
    if (_disposed) return;
    if (_hasNetwork ?? false) {
      await _runHealthCheck();
    } else {
      await _initialCheck();
    }
  }

  /// Cancela timers y suscripciones y cierra [status]. Los health checks en
  /// curso terminan, pero su resultado se ignora.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _generation++;
    _debounceTimer?.cancel();
    _pollTimer?.cancel();
    unawaited(_networkSub?.cancel());
    unawaited(_controller.close());
  }

  Future<void> _initialCheck() async {
    final generation = ++_generation;
    bool hasNetwork;
    try {
      hasNetwork = await _checkNetwork();
    } catch (_) {
      // Sin respuesta del sistema: que decida el health check.
      hasNetwork = true;
    }
    // Si entretanto llegó un evento de red, ese manda.
    if (_disposed || generation != _generation) return;
    await _applyNetwork(hasNetwork);
  }

  void _onNetwork(bool hasNetwork) {
    if (_disposed || hasNetwork == _hasNetwork) return;
    _generation++;
    unawaited(_applyNetwork(hasNetwork));
  }

  Future<void> _applyNetwork(bool hasNetwork) async {
    _hasNetwork = hasNetwork;
    if (hasNetwork) {
      await _runHealthCheck();
    } else {
      _propose(ConnectivityStatus.offline);
    }
  }

  Future<void> _runHealthCheck() async {
    final generation = ++_generation;
    bool available;
    try {
      available = await _checkHealth();
    } catch (_) {
      available = false;
    }
    if (_disposed || generation != _generation) return;
    if (!(_hasNetwork ?? false)) return;
    _propose(
      available
          ? ConnectivityStatus.online
          : ConnectivityStatus.serviceUnavailable,
    );
  }

  /// Aplica el antirrebote de IND-06 al estado observado.
  void _propose(ConnectivityStatus next) {
    if (_current == null) {
      _publish(next);
      return;
    }
    if (next == _current) {
      // Volvió al estado publicado antes de que venciera el plazo.
      _debounceTimer?.cancel();
      _pending = null;
      return;
    }
    if (next == _pending) return; // Ya está esperando; no reinicia el plazo.
    _pending = next;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      _pending = null;
      _publish(next);
    });
  }

  void _publish(ConnectivityStatus status) {
    if (_disposed || status == _current) return;
    _current = status;
    _controller.add(status);
  }
}
