import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/network/request_log_interceptor.dart';
import 'package:pokedex/features/pokemon/data/remote/pokemon_remote_data_source.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';

/// Adaptador falso: en vez de salir a la red, responde lo que diga [handler].
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(
  String body, {
  int status = 200,
  Map<String, List<String>> headers = const {},
}) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
    ...headers,
  },
);

void main() {
  late List<String> logs;

  PokemonRemoteDataSource sourceWith(FakeAdapter adapter) {
    final dio = Dio(BaseOptions(contentType: Headers.jsonContentType))
      ..httpClientAdapter = adapter
      ..interceptors.add(RequestLogInterceptor(log: logs.add));
    return PokemonRemoteDataSource(dio);
  }

  setUp(() => logs = []);

  test('fetchCatalogPage envía la consulta con limit y offset', () async {
    final fixture = File('test/fixtures/catalog_page_first.json')
        .readAsStringSync();
    final adapter = FakeAdapter((_) async => jsonBody(fixture));

    final page = await sourceWith(adapter)
        .fetchCatalogPage(limit: 20, offset: 0);

    expect(page.pokemon, hasLength(20));
    expect(page.totalCount, 1351);

    final sent = adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.uri.toString(), 'https://graphql.pokeapi.co/v1beta2');
    final body = sent.data as Map<String, dynamic>;
    expect(body['operationName'], 'CatalogPage');
    expect(body['variables'], {'limit': 20, 'offset': 0});
  });

  group('decodificación en otro isolate (RNF-REN-03)', () {
    PokemonRemoteDataSource inIsolate(FakeAdapter adapter) {
      final dio = Dio()..httpClientAdapter = adapter;
      // Umbral 0: cualquier página pasa por compute.
      return PokemonRemoteDataSource(dio, isolateThreshold: 0);
    }

    test('una página grande llega igual que decodificada en línea', () async {
      final fixture = File('test/fixtures/catalog_page_last.json')
          .readAsStringSync();
      Future<ResponseBody> respond(RequestOptions _) async => jsonBody(fixture);

      final isolated = await inIsolate(FakeAdapter(respond))
          .fetchCatalogPage(limit: 100, offset: 1280);
      final inline = await sourceWith(FakeAdapter(respond))
          .fetchCatalogPage(limit: 100, offset: 1280);

      expect(isolated.totalCount, inline.totalCount);
      expect(
        [for (final p in isolated.pokemon) (p.id, p.name, p.types.length)],
        [for (final p in inline.pokemon) (p.id, p.name, p.types.length)],
      );
      expect(isolated.pokemon, hasLength(71));
    });

    test('los Failure lanzados en el isolate conservan su tipo', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody('{"errors":[{"message":"field not found"}]}'),
      );

      await expectLater(
        inIsolate(adapter).fetchCatalogPage(limit: 1, offset: 0),
        throwsA(
          isA<GraphQLFailure>().having((f) => f.errors, 'errors', [
            'field not found',
          ]),
        ),
      );
    });

    test('un cuerpo que no es JSON → ParsingFailure', () async {
      final adapter = FakeAdapter((_) async => jsonBody('<html>502</html>'));

      await expectLater(
        inIsolate(adapter).fetchCatalogPage(limit: 1, offset: 0),
        throwsA(isA<ParsingFailure>()),
      );
    });
  });

  test('fetchPokemonDetail envía el id y lee el detalle', () async {
    final fixture = File('test/fixtures/pokemon_detail_eevee.json')
        .readAsStringSync();
    final adapter = FakeAdapter((_) async => jsonBody(fixture));

    final detail = await sourceWith(adapter).fetchPokemonDetail(133);

    expect(detail.pokemon.name, 'eevee');
    final body = adapter.requests.single.data as Map<String, dynamic>;
    expect(body['operationName'], 'PokemonDetail');
    expect(body['variables'], {'id': 133});
  });

  test('fetchMoveDetails envía los ids y lee los movimientos', () async {
    final fixture = File('test/fixtures/move_details_eevee.json')
        .readAsStringSync();
    final adapter = FakeAdapter((_) async => jsonBody(fixture));

    final moves = await sourceWith(adapter).fetchMoveDetails([33, 45]);

    expect(moves, hasLength(74));
    final body = adapter.requests.single.data as Map<String, dynamic>;
    expect(body['operationName'], 'MoveDetails');
    expect(body['variables'], {
      'ids': [33, 45],
    });
  });

  test('fetchMoveDetails sin ids no hace ninguna petición', () async {
    final adapter = FakeAdapter((_) async => jsonBody('{}'));
    expect(await sourceWith(adapter).fetchMoveDetails(const []), isEmpty);
    expect(adapter.requests, isEmpty);
  });

  test('fetchPokemonDetail sin resultados → NotFoundFailure', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody('{"data":{"pokemon":[]}}'),
    );

    expect(
      sourceWith(adapter).fetchPokemonDetail(99999),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('el interceptor registra la consulta por su nombre', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody('{"data":{"pokemon":[{"id":1}]}}'),
    );

    await sourceWith(adapter).checkHealth();

    expect(logs.single, startsWith('POST Health → 200 en '));
  });

  group('errores GraphQL (RNF-RES-05)', () {
    test('errors con HTTP 200 → GraphQLFailure con el mensaje', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody('{"errors":[{"message":"field not found"}]}'),
      );

      await expectLater(
        sourceWith(adapter).fetchCatalogPage(limit: 1, offset: 0),
        throwsA(
          isA<GraphQLFailure>()
              .having((f) => f.message, 'message', contains('field not found'))
              .having((f) => f.errors, 'errors', ['field not found'])
              .having((f) => f.statusCode, 'status', 200),
        ),
      );
    });

    test('data: null con errors no cuenta como parcial', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody('{"data":null,"errors":[{"message":"boom"}]}'),
      );

      await expectLater(
        sourceWith(adapter).fetchCatalogPage(limit: 1, offset: 0),
        throwsA(
          allOf(isA<GraphQLFailure>(), isNot(isA<PartialResponseFailure>())),
        ),
      );
    });

    test('varios errors: los guarda todos, en orden', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody(
          jsonEncode({
            'errors': [
              {'message': 'primero'},
              {'sin': 'mensaje'},
              {'message': 'tercero'},
            ],
          }),
        ),
      );

      await expectLater(
        sourceWith(adapter).fetchCatalogPage(limit: 1, offset: 0),
        throwsA(
          isA<GraphQLFailure>().having((f) => f.errors, 'errors', [
            'primero',
            'error GraphQL',
            'tercero',
          ]),
        ),
      );
    });

    test('data + errors → PartialResponseFailure con lo que llegó', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody(
          jsonEncode({
            'data': {'pokemon': [], 'pokemon_aggregate': null},
            'errors': [
              {
                'message': 'timeout resolving pokemon_aggregate',
                'path': ['pokemon_aggregate'],
              },
            ],
          }),
        ),
      );

      await expectLater(
        sourceWith(adapter).fetchCatalogPage(limit: 1, offset: 0),
        throwsA(
          isA<PartialResponseFailure>()
              .having((f) => f.partialData, 'partialData', {
                'pokemon': [],
                'pokemon_aggregate': null,
              })
              .having((f) => f.errors.single, 'error', contains('timeout')),
        ),
      );
    });

    test('checkHealth devuelve false ante errors de GraphQL', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody('{"errors":[{"message":"down"}]}'),
      );

      expect(await sourceWith(adapter).checkHealth(), isFalse);
    });
  });

  test('HTTP 503 → ServerFailure con el código', () async {
    final adapter = FakeAdapter((_) async => jsonBody('{}', status: 503));

    expect(
      sourceWith(adapter).fetchCatalogPage(limit: 1, offset: 0),
      throwsA(isA<ServerFailure>().having((f) => f.statusCode, 'status', 503)),
    );
  });

  group('HTTP 429 (RNF-RES-05)', () {
    final now = DateTime.utc(2026, 11, 8, 10);

    PokemonRemoteDataSource limited(Map<String, List<String>> headers) {
      final dio = Dio()
        ..httpClientAdapter = FakeAdapter(
          (_) async => jsonBody('{}', status: 429, headers: headers),
        );
      return PokemonRemoteDataSource(dio, clock: () => now);
    }

    test('Retry-After en segundos → RateLimitFailure con esa espera', () {
      expect(
        limited({
          'retry-after': ['30'],
        }).fetchCatalogPage(limit: 1, offset: 0),
        throwsA(
          isA<RateLimitFailure>()
              .having((f) => f.statusCode, 'status', 429)
              .having(
                (f) => f.retryAfter,
                'retryAfter',
                const Duration(seconds: 30),
              ),
        ),
      );
    });

    test('Retry-After con fecha HTTP → espera hasta esa hora', () {
      expect(
        limited({
          'Retry-After': ['Sun, 08 Nov 2026 10:02:00 GMT'],
        }).fetchCatalogPage(limit: 1, offset: 0),
        throwsA(
          isA<RateLimitFailure>().having(
            (f) => f.retryAfter,
            'retryAfter',
            const Duration(minutes: 2),
          ),
        ),
      );
    });

    test('sin Retry-After → RateLimitFailure sin espera', () {
      expect(
        limited({}).fetchCatalogPage(limit: 1, offset: 0),
        throwsA(
          isA<RateLimitFailure>().having(
            (f) => f.retryAfter,
            'retryAfter',
            isNull,
          ),
        ),
      );
    });
  });

  test('tiempo agotado → NetworkFailure y queda en el log', () async {
    final adapter = FakeAdapter(
      (options) async => throw DioException.receiveTimeout(
        timeout: const Duration(seconds: 10),
        requestOptions: options,
      ),
    );

    await expectLater(
      sourceWith(adapter).fetchCatalogPage(limit: 1, offset: 0),
      throwsA(isA<NetworkFailure>()),
    );
    expect(logs.single, contains('CatalogPage ✗ receiveTimeout'));
  });

  test('sin conexión → NetworkFailure', () async {
    final adapter = FakeAdapter(
      (options) async => throw DioException.connectionError(
        requestOptions: options,
        reason: 'Failed host lookup',
      ),
    );

    expect(
      sourceWith(adapter).fetchCatalogPage(limit: 1, offset: 0),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('JSON con otra forma → ParsingFailure', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(
        jsonEncode({
          'data': {'pokemon': 'nope'},
        }),
      ),
    );

    expect(
      sourceWith(adapter).fetchCatalogPage(limit: 1, offset: 0),
      throwsA(isA<ParsingFailure>()),
    );
  });

  test('checkHealth devuelve false en vez de lanzar', () async {
    final adapter = FakeAdapter(
      (options) async => throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      ),
    );

    expect(await sourceWith(adapter).checkHealth(), isFalse);
  });
}
