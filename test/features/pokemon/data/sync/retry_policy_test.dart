import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/sync/retry_policy.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';

void main() {
  const policy = RetryPolicy();
  const offline = NetworkFailure('sin conexión');

  group('backoff (RNF-RES-02)', () {
    test('base 2 s y factor 2: 2, 4, 8, 16, 32 s', () {
      expect(
        [for (var i = 1; i <= 5; i++) policy.backoff(i).inSeconds],
        [2, 4, 8, 16, 32],
      );
    });

    test('no pasa del tope de 60 s', () {
      expect(policy.backoff(6), const Duration(seconds: 60));
      expect(policy.backoff(7), const Duration(seconds: 60));
      expect(policy.backoff(1000), const Duration(seconds: 60));
    });
  });

  group('qué se reintenta', () {
    test('transitorios: timeout, sin conexión, 5xx y 429', () {
      for (final failure in const <Failure>[
        NetworkFailure('tiempo agotado'),
        offline,
        ServerFailure('HTTP 500', statusCode: 500),
        ServerFailure('HTTP 503', statusCode: 503),
        RateLimitFailure('HTTP 429'),
      ]) {
        expect(RetryPolicy.isTransient(failure), isTrue, reason: '$failure');
      }
    });

    test('de datos o definitivos: no', () {
      for (final failure in <Failure>[
        const NetworkFailure('cancelada', isTransient: false),
        const ServerFailure('HTTP 400', statusCode: 400),
        const ServerFailure('sin código'),
        const GraphQLFailure('errors', statusCode: 200),
        const PartialResponseFailure('parcial', partialData: {}),
        const GraphQLFailure('errors con 500', statusCode: 500),
        const ParsingFailure('forma rara'),
        const StorageFailure('disco'),
        const NotFoundFailure('no está'),
        const UnexpectedFailure('?'),
      ]) {
        expect(RetryPolicy.isTransient(failure), isFalse, reason: '$failure');
      }
    });
  });

  group('run', () {
    late List<Duration> waits;
    Future<void> record(Duration d) async => waits.add(d);

    setUp(() => waits = []);

    test('falla siempre: 5 intentos con 2, 4, 8 y 16 s entre ellos', () async {
      var calls = 0;

      await expectLater(
        policy.run<void>(() async {
          calls++;
          throw offline;
        }, delay: record),
        throwsA(same(offline)),
      );

      expect(calls, 5);
      expect(waits, const [
        Duration(seconds: 2),
        Duration(seconds: 4),
        Duration(seconds: 8),
        Duration(seconds: 16),
      ]);
    });

    test('con más intentos, la espera se queda en el tope', () async {
      const long = RetryPolicy(maxAttempts: 8);

      await expectLater(
        long.run<void>(() async => throw offline, delay: record),
        throwsA(isA<NetworkFailure>()),
      );

      expect([for (final w in waits) w.inSeconds], [2, 4, 8, 16, 32, 60, 60]);
    });

    test('si se recupera, devuelve el valor y deja de esperar', () async {
      var calls = 0;

      final value = await policy.run(() async {
        if (++calls < 3) throw const ServerFailure('503', statusCode: 503);
        return 'ok';
      }, delay: record);

      expect(value, 'ok');
      expect(calls, 3);
      expect(waits, const [Duration(seconds: 2), Duration(seconds: 4)]);
    });

    test('un error de datos termina al primer intento', () async {
      var calls = 0;

      await expectLater(
        policy.run<void>(() async {
          calls++;
          throw const GraphQLFailure('field not found');
        }, delay: record),
        throwsA(isA<GraphQLFailure>()),
      );

      expect(calls, 1);
      expect(waits, isEmpty);
    });

    test('Retry-After manda sobre el backoff (RNF-RES-05)', () async {
      var calls = 0;

      await policy.run(() async {
        if (++calls == 1) {
          throw const RateLimitFailure(
            '429',
            retryAfter: Duration(seconds: 45),
          );
        }
        if (calls == 2) throw const RateLimitFailure('429 sin cabecera');
      }, delay: record);

      // 45 s del servidor; luego, sin cabecera, el backoff del intento 2.
      expect(waits, const [Duration(seconds: 45), Duration(seconds: 4)]);
    });

    test('un Retry-After mayor que maxRetryAfter no se espera', () async {
      await expectLater(
        policy.run<void>(
          () async => throw const RateLimitFailure(
            '429',
            retryAfter: Duration(hours: 1),
          ),
          delay: record,
        ),
        throwsA(isA<RateLimitFailure>()),
      );

      expect(waits, isEmpty);
    });

    test('RetryPolicy.none no reintenta', () async {
      var calls = 0;

      await expectLater(
        RetryPolicy.none.run<void>(() async {
          calls++;
          throw offline;
        }, delay: record),
        throwsA(isA<NetworkFailure>()),
      );

      expect(calls, 1);
    });
  });
}
