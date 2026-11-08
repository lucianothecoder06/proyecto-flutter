/// Errores del dominio (OF-18 · RNF-CAL-03).
///
/// La capa de datos traduce las excepciones de Dio, Drift o del parseo a uno
/// de estos tipos, así la UI nunca ve una `DioException` ni un `SqliteException`
/// y puede decidir qué mostrar con un `switch` exhaustivo.
sealed class Failure implements Exception {
  const Failure(this.message, {this.cause});

  /// Descripción para logs; la UI elige su propio texto según el tipo.
  final String message;

  /// Excepción original, para depurar.
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Sin conexión o se agotó el tiempo de espera.
final class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.cause, this.isTransient = true});

  /// `true` si reintentar puede servir (tiempo agotado, sin conexión).
  /// `false` para una petición cancelada o un certificado inválido, que
  /// fallarían igual al repetirlos (RNF-RES-02).
  final bool isTransient;
}

/// PokeAPI respondió, pero con un error (HTTP 4xx/5xx o `errors` en GraphQL).
final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode, super.cause});

  final int? statusCode;
}

/// La respuesta GraphQL trae `errors` (RNF-RES-05). PokeAPI los devuelve con
/// HTTP 200: la consulta llegó, pero no se pudo resolver. Es un error de
/// datos, no de red, así que repetir la misma consulta no lo arregla.
final class GraphQLFailure extends ServerFailure {
  const GraphQLFailure(
    super.message, {
    this.errors = const [],
    super.statusCode,
    super.cause,
  });

  /// Mensaje de cada error, en el orden en que llegaron.
  final List<String> errors;
}

/// Respuesta parcial: `data` y `errors` a la vez (RNF-RES-05).
///
/// No se guarda nada de una página parcial: le faltarían campos y el upsert
/// pisaría datos buenos con nulos. [partialData] queda solo para depurar.
final class PartialResponseFailure extends GraphQLFailure {
  const PartialResponseFailure(
    super.message, {
    required this.partialData,
    super.errors,
    super.statusCode,
    super.cause,
  });

  final Map<String, dynamic> partialData;
}

/// HTTP 429: PokeAPI pide bajar el ritmo (RNF-RES-05).
///
/// [retryAfter] es la espera que pidió el servidor en `Retry-After`; manda
/// sobre el backoff. `null` si no la mandó o no se pudo leer.
final class RateLimitFailure extends ServerFailure {
  const RateLimitFailure(super.message, {this.retryAfter, super.cause})
    : super(statusCode: 429);

  final Duration? retryAfter;
}

/// La respuesta no tiene la forma esperada.
final class ParsingFailure extends Failure {
  const ParsingFailure(super.message, {super.cause});
}

/// Falló la lectura o escritura en la base local.
final class StorageFailure extends Failure {
  const StorageFailure(super.message, {super.cause});
}

/// No existe un Pokémon con el id pedido.
final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.cause});
}

/// Cualquier otro error no previsto.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message, {super.cause});
}
