import 'dart:math' as math;

import '../../domain/failures/failure.dart';

/// Espera inyectable: en la app es `Future.delayed`; en pruebas, una función
/// que solo anota la duración y vuelve al instante.
typedef Delay = Future<void> Function(Duration duration);

/// Backoff exponencial de la sincronización (RNF-RES-02 · OF-15).
///
/// Por defecto: base 2 s, factor 2, tope 60 s y 5 intentos en total, así
/// que entre intento e intento se espera 2, 4, 8 y 16 s. Con más intentos
/// la serie seguiría 32, 60, 60…
///
/// Solo reintenta errores transitorios ([isTransient]): tiempo agotado, sin
/// conexión, HTTP 5xx y 429. Un error de datos (GraphQL, JSON con otra
/// forma, HTTP 4xx) fallaría igual, así que termina al primer intento.
///
/// Si un 429 trae `Retry-After`, esa espera manda sobre el backoff
/// (RNF-RES-05). Si pide más de [maxRetryAfter], no se espera: el error
/// llega a la UI y el usuario decide cuándo reintentar, en vez de dejar la
/// sincronización colgada.
class RetryPolicy {
  const RetryPolicy({
    this.baseDelay = const Duration(seconds: 2),
    this.factor = 2,
    this.maxDelay = const Duration(seconds: 60),
    this.maxAttempts = 5,
    this.maxRetryAfter = const Duration(minutes: 5),
  }) : assert(maxAttempts >= 1),
       assert(factor >= 1);

  /// Un solo intento, sin reintentos.
  static const none = RetryPolicy(maxAttempts: 1);

  final Duration baseDelay;
  final num factor;
  final Duration maxDelay;

  /// Intentos en total, contando el primero.
  final int maxAttempts;

  /// Mayor `Retry-After` que se está dispuesto a esperar.
  final Duration maxRetryAfter;

  /// Espera antes del reintento número [retry] (1 = el primero):
  /// `baseDelay · factor^(retry − 1)`, sin pasar de [maxDelay].
  Duration backoff(int retry) {
    assert(retry >= 1);
    // En double: con enteros, `pow` desborda y da 0 en reintentos altos.
    final ms =
        baseDelay.inMilliseconds * math.pow(factor.toDouble(), retry - 1);
    return Duration(
      milliseconds: math.min(ms, maxDelay.inMilliseconds).round(),
    );
  }

  /// `true` si repetir la petición puede dar otro resultado.
  static bool isTransient(Failure failure) => switch (failure) {
    NetworkFailure(:final isTransient) => isTransient,
    RateLimitFailure() => true,
    GraphQLFailure() => false,
    ServerFailure(:final statusCode?) => statusCode >= 500,
    _ => false,
  };

  /// Cuánto esperar tras fallar el intento [attempt] (1 = el primero) con
  /// [failure], o `null` si no hay que reintentar.
  Duration? delayAfter(Failure failure, int attempt) {
    if (attempt >= maxAttempts || !isTransient(failure)) return null;
    if (failure case RateLimitFailure(:final retryAfter?)) {
      return retryAfter > maxRetryAfter ? null : retryAfter;
    }
    return backoff(attempt);
  }

  /// Ejecuta [action] y la repite mientras falle con un error transitorio,
  /// esperando con [delay] entre intentos. Agotados los intentos, termina
  /// con el último [Failure].
  Future<T> run<T>(Future<T> Function() action, {required Delay delay}) async {
    for (var attempt = 1; ; attempt++) {
      try {
        return await action();
      } on Failure catch (failure) {
        final wait = delayAfter(failure, attempt);
        if (wait == null) rethrow;
        await delay(wait);
      }
    }
  }
}
