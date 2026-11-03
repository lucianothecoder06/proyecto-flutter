import 'package:dio/dio.dart';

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
/// - HTTP 4xx/5xx o `errors` en la respuesta GraphQL → [ServerFailure]
/// - JSON con otra forma → [ParsingFailure]
class PokemonRemoteDataSource {
  PokemonRemoteDataSource(this._dio, {this.endpoint = PokemonQueries.endpoint});

  final Dio _dio;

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

    final errors = body['errors'];
    if (errors is List && errors.isNotEmpty) {
      throw ServerFailure(
        '$operationName: ${_firstMessage(errors)}',
        statusCode: response.statusCode,
        cause: errors,
      );
    }

    final data = body['data'];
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

  static Failure _fromDio(DioException e, String operationName) {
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
        return ServerFailure(
          '$operationName: HTTP $status',
          statusCode: status,
          cause: e,
        );
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return NetworkFailure(
          '$operationName: ${e.message ?? e.type.name}',
          cause: e,
        );
    }
  }

  static String _firstMessage(List<dynamic> errors) {
    final first = errors.first;
    final message = first is Map ? first['message'] : null;
    return message is String ? message : 'error GraphQL';
  }
}
