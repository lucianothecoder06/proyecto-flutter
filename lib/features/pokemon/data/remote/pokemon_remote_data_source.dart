import 'package:dio/dio.dart';

import '../../../../core/network/retry_after.dart';
import '../../domain/failures/failure.dart';
import 'dtos/catalog_page_dto.dart';
import 'pokemon_queries.dart';

/// Acceso a PokeAPI por GraphQL (OF-01).
///
/// Solo habla con la red y devuelve DTOs; nunca escribe en la base. Quien la
/// usa (la sincronización) decide qué guardar.
///
/// Errores: nunca deja escapar una [DioException]. Todo termina en un
/// [Failure] del dominio:
/// - sin red, tiempo agotado o conexión cortada → [NetworkFailure]
/// - HTTP 429 → [RateLimitFailure] con la espera de `Retry-After`
/// - otros HTTP 4xx/5xx → [ServerFailure]
/// - `errors` en la respuesta GraphQL, aunque llegue con HTTP 200 →
///   [GraphQLFailure]; si además trae `data`, [PartialResponseFailure]
///   (RNF-RES-05)
/// - JSON con otra forma → [ParsingFailure]
///
/// [clock] solo se sustituye en pruebas: sirve para convertir un
/// `Retry-After` con fecha HTTP en una espera.
class PokemonRemoteDataSource {
  PokemonRemoteDataSource(
    this._dio, {
    this.endpoint = PokemonQueries.endpoint,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Dio _dio;
  final DateTime Function() _clock;

  /// URL de GraphQL; las pruebas pueden apuntar a otra.
  final String endpoint;

  /// Pide [limit] Pokémon a partir de [offset], ordenados por id.
  Future<CatalogPageDto> fetchCatalogPage({
    required int limit,
    required int offset,
  }) async {
    final data = await _query(
      PokemonQueries.catalogPage,
      operationName: 'CatalogPage',
      variables: {'limit': limit, 'offset': offset},
    );
    return _parse(() => CatalogPageDto.fromJson(data));
  }

  /// `true` si PokeAPI responde a la consulta mínima (IND-02). No lanza.
  Future<bool> checkHealth() async {
    try {
      final data = await _query(PokemonQueries.health, operationName: 'Health');
      return data['pokemon'] is List;
    } on Failure {
      return false;
    }
  }

  /// Ejecuta una consulta y devuelve su objeto `data`.
  Future<Map<String, dynamic>> _query(
    String query, {
    required String operationName,
    Map<String, dynamic> variables = const {},
  }) async {
    final Response<dynamic> response;
    try {
      response = await _dio.post<dynamic>(
        endpoint,
        data: {
          'query': query,
          'operationName': operationName,
          'variables': variables,
        },
      );
    } on DioException catch (e) {
      throw _fromDio(e, operationName);
    }

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw ParsingFailure(
        '$operationName: la respuesta no es un objeto JSON',
        cause: body,
      );
    }

    final data = body['data'];
    final errors = body['errors'];
    if (errors is List && errors.isNotEmpty) {
      final messages = _messages(errors);
      final message = '$operationName: ${messages.join('; ')}';
      if (data is Map<String, dynamic>) {
        throw PartialResponseFailure(
          message,
          partialData: data,
          errors: messages,
          statusCode: response.statusCode,
          cause: errors,
        );
      }
      throw GraphQLFailure(
        message,
        errors: messages,
        statusCode: response.statusCode,
        cause: errors,
      );
    }

    if (data is! Map<String, dynamic>) {
      throw ParsingFailure('$operationName: falta "data"', cause: body);
    }
    return data;
  }

  static T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on FormatException catch (e) {
      throw ParsingFailure(e.message, cause: e);
    }
  }

  Failure _fromDio(DioException e, String operationName) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return NetworkFailure('$operationName: tiempo agotado', cause: e);
      case DioExceptionType.connectionError:
        return NetworkFailure('$operationName: sin conexión', cause: e);
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        if (status == 429) {
          return RateLimitFailure(
            '$operationName: HTTP 429',
            retryAfter: parseRetryAfter(
              e.response?.headers['retry-after']?.first,
              now: _clock(),
            ),
            cause: e,
          );
        }
        return ServerFailure(
          '$operationName: HTTP $status',
          statusCode: status,
          cause: e,
        );
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
        return NetworkFailure(
          '$operationName: ${e.message ?? e.type.name}',
          cause: e,
          isTransient: false,
        );
      case DioExceptionType.unknown:
        // Suele ser un SocketException que Dio no clasificó: se reintenta.
        return NetworkFailure(
          '$operationName: ${e.message ?? e.type.name}',
          cause: e,
        );
    }
  }

  /// El `message` de cada error GraphQL; si falta, un texto genérico.
  static List<String> _messages(List<dynamic> errors) => [
    for (final error in errors)
      switch (error) {
        {'message': final String message} => message,
        _ => 'error GraphQL',
      },
  ];
}
