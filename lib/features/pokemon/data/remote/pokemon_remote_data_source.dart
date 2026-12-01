import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/retry_after.dart';
import '../../domain/failures/failure.dart';
import 'dtos/catalog_page_dto.dart';
import 'dtos/json_read.dart';
import 'dtos/pokemon_detail_dto.dart';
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
    this._isolateThreshold = defaultIsolateThreshold,
  }) : _clock = clock ?? DateTime.now;

  final Dio _dio;
  final DateTime Function() _clock;
  final int _isolateThreshold;

  /// URL de GraphQL; las pruebas pueden apuntar a otra.
  final String endpoint;

  /// Desde este tamaño (en caracteres del cuerpo, ≈ bytes) la página se
  /// decodifica fuera del hilo de la UI (RNF-REN-03 · RNF-REN-04). Una
  /// página de 100 Pokémon ronda los 75 KB, así que siempre pasa por el
  /// isolate; las respuestas pequeñas no pagan el coste de crearlo.
  static const defaultIsolateThreshold = 50 * 1024;

  /// Pide [limit] Pokémon a partir de [offset], ordenados por id.
  ///
  /// El cuerpo llega como texto y `jsonDecode` + `CatalogPageDto.fromJson`
  /// corren juntos en otro isolate con `compute`: decodificar 100 Pokémon con
  /// sus tipos en el hilo principal cuesta frames mientras se ve el catálogo.
  /// En web `compute` corre en el mismo hilo, pero el código es el mismo.
  Future<CatalogPageDto> fetchCatalogPage({
    required int limit,
    required int offset,
  }) async {
    const operationName = 'CatalogPage';
    final response = await _post(
      PokemonQueries.catalogPage,
      operationName: operationName,
      variables: {'limit': limit, 'offset': offset},
      responseType: ResponseType.plain,
    );
    final message = (body: response.data, statusCode: response.statusCode);
    final body = response.data;
    if (body is String && body.length >= _isolateThreshold) {
      return compute(_decodeCatalogPage, message, debugLabel: operationName);
    }
    return _decodeCatalogPage(message);
  }

  /// Datos del catálogo de un Pokémon por id, para restaurarlo (OF-19).
  /// Devuelve `null` si PokeAPI no tiene ese id.
  Future<PokemonDto?> fetchCatalogPokemon(int id) async {
    const operationName = 'CatalogById';
    final response = await _post(
      PokemonQueries.catalogById,
      operationName: operationName,
      variables: {'id': id},
    );
    final data = _unwrap(
      response.data,
      operationName: operationName,
      statusCode: response.statusCode,
    );
    final list = _parse(() => readField<List<dynamic>>(data, 'pokemon'));
    if (list.isEmpty) return null;
    return _parse(
      () => PokemonDto.fromJson(
        castField<Map<String, dynamic>>(list.first, 'pokemon[0]'),
      ),
    );
  }

  /// Detalle completo de un Pokémon (RF-DET). Termina con [NotFoundFailure]
  /// si PokeAPI no tiene ese id.
  ///
  /// La ficha pesa cientos de KB (casi todo son movimientos), así que se
  /// decodifica en otro isolate igual que las páginas del catálogo.
  Future<PokemonDetailDto> fetchPokemonDetail(int id) async {
    const operationName = 'PokemonDetail';
    final response = await _post(
      PokemonQueries.pokemonDetail,
      operationName: operationName,
      variables: {'id': id},
      responseType: ResponseType.plain,
    );
    final message = (body: response.data, statusCode: response.statusCode);
    final body = response.data;
    final PokemonDetailDto? detail;
    if (body is String && body.length >= _isolateThreshold) {
      detail = await compute(
        _decodePokemonDetail,
        message,
        debugLabel: operationName,
      );
    } else {
      detail = _decodePokemonDetail(message);
    }
    if (detail == null) {
      throw NotFoundFailure('PokeAPI no tiene el Pokémon $id');
    }
    return detail;
  }

  /// Datos de batalla de los movimientos [ids] (v6): tipo, poder, precisión,
  /// PP, clase, nombre en español y descripción. Son pocos KB (un registro
  /// por movimiento), así que se decodifica aquí mismo.
  Future<List<MoveDetailDto>> fetchMoveDetails(List<int> ids) async {
    if (ids.isEmpty) return const [];
    const operationName = 'MoveDetails';
    final response = await _post(
      PokemonQueries.moveDetails,
      operationName: operationName,
      variables: {'ids': ids},
    );
    final data = _unwrap(
      response.data,
      operationName: operationName,
      statusCode: response.statusCode,
    );
    return _parse(() => readList(data, 'move', MoveDetailDto.fromJson));
  }

  /// `true` si PokeAPI responde a la consulta mínima (IND-02). No lanza.
  Future<bool> checkHealth() async {
    try {
      const operationName = 'Health';
      final response = await _post(
        PokemonQueries.health,
        operationName: operationName,
      );
      final data = _unwrap(
        response.data,
        operationName: operationName,
        statusCode: response.statusCode,
      );
      return data['pokemon'] is List;
    } on Failure {
      return false;
    }
  }

  /// Envía una consulta y devuelve la respuesta sin interpretar.
  Future<Response<dynamic>> _post(
    String query, {
    required String operationName,
    Map<String, dynamic> variables = const {},
    ResponseType? responseType,
  }) async {
    try {
      return await _dio.post<dynamic>(
        endpoint,
        data: {
          'query': query,
          'operationName': operationName,
          'variables': variables,
        },
        options: Options(responseType: responseType),
      );
    } on DioException catch (e) {
      throw _fromDio(e, operationName);
    }
  }

  /// Corre en otro isolate: debe ser estática y recibir solo datos
  /// enviables. Lanza [Failure], que `compute` reenvía tal cual.
  static CatalogPageDto _decodeCatalogPage(
    ({Object? body, int? statusCode}) message,
  ) {
    final data = _unwrap(
      message.body,
      operationName: 'CatalogPage',
      statusCode: message.statusCode,
    );
    return _parse(() => CatalogPageDto.fromJson(data));
  }

  /// Como [_decodeCatalogPage], para la ficha. Devuelve `null` si la lista
  /// llega vacía: el id no existe en PokeAPI.
  static PokemonDetailDto? _decodePokemonDetail(
    ({Object? body, int? statusCode}) message,
  ) {
    final data = _unwrap(
      message.body,
      operationName: 'PokemonDetail',
      statusCode: message.statusCode,
    );
    final list = _parse(() => readField<List<dynamic>>(data, 'pokemon'));
    if (list.isEmpty) return null;
    return _parse(
      () => PokemonDetailDto.fromJson(
        castField<Map<String, dynamic>>(list.first, 'pokemon[0]'),
      ),
    );
  }

  /// Comprueba el cuerpo GraphQL (texto o ya decodificado) y devuelve su
  /// objeto `data`.
  static Map<String, dynamic> _unwrap(
    Object? raw, {
    required String operationName,
    int? statusCode,
  }) {
    final body = raw is String ? _parse(() => jsonDecode(raw)) : raw;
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
          statusCode: statusCode,
          cause: errors,
        );
      }
      throw GraphQLFailure(
        message,
        errors: messages,
        statusCode: statusCode,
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
