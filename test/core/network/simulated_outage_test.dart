import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/network/simulated_outage.dart';
import 'package:pokedex/core/providers/core_providers.dart';
import 'package:pokedex/features/pokemon/data/remote/pokemon_remote_data_source.dart';

/// Adaptador falso: cuenta las peticiones que llegan a la «red» y responde
/// lo que diga [handler].
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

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

ResponseBody _healthyBody() => ResponseBody.fromString(
  '{"data":{"pokemon":[]}}',
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  test('el interruptor empieza apagado y se puede encender y apagar', () {
    expect(container.read(simulatedApiOutageProvider), isFalse);

    container.read(simulatedApiOutageProvider.notifier).setDown(down: true);
    expect(container.read(simulatedApiOutageProvider), isTrue);

    container.read(simulatedApiOutageProvider.notifier).setDown(down: false);
    expect(container.read(simulatedApiOutageProvider), isFalse);
  });

  test('con la simulación activa, ninguna petición sale a la red', () async {
    container.read(simulatedApiOutageProvider.notifier).setDown(down: true);
    final dio = container.read(dioProvider);
    final adapter = _FakeAdapter((_) async => _healthyBody());
    dio.httpClientAdapter = adapter;

    // El health check falla sin llegar al adaptador: el indicador verá
    // «Servicio no disponible».
    expect(await PokemonRemoteDataSource(dio).checkHealth(), isFalse);
    expect(adapter.requests, isEmpty);
  });

  test('con la simulación apagada, la petición sí llega a la red', () async {
    final dio = container.read(dioProvider);
    final adapter = _FakeAdapter((_) async => _healthyBody());
    dio.httpClientAdapter = adapter;

    expect(await PokemonRemoteDataSource(dio).checkHealth(), isTrue);
    expect(adapter.requests, hasLength(1));
  });

  test('al apagarla de nuevo, las peticiones vuelven a salir', () async {
    final notifier = container.read(simulatedApiOutageProvider.notifier);
    final dio = container.read(dioProvider);
    final adapter = _FakeAdapter((_) async => _healthyBody());
    dio.httpClientAdapter = adapter;
    final source = PokemonRemoteDataSource(dio);

    notifier.setDown(down: true);
    expect(await source.checkHealth(), isFalse);

    notifier.setDown(down: false);
    expect(await source.checkHealth(), isTrue);
    expect(adapter.requests, hasLength(1));
  });
}
