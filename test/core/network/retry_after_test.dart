import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/network/retry_after.dart';

void main() {
  final now = DateTime.utc(2026, 11, 8, 10);

  test('segundos', () {
    expect(parseRetryAfter('120'), const Duration(seconds: 120));
    expect(parseRetryAfter(' 0 '), Duration.zero);
  });

  test('fecha HTTP: espera hasta esa hora', () {
    expect(
      parseRetryAfter('Sun, 08 Nov 2026 10:01:30 GMT', now: now),
      const Duration(seconds: 90),
    );
  });

  test('fecha HTTP ya pasada → sin espera', () {
    expect(
      parseRetryAfter('Sun, 08 Nov 2026 09:00:00 GMT', now: now),
      Duration.zero,
    );
  });

  test('ausente, vacía, negativa o ilegible → null', () {
    expect(parseRetryAfter(null), isNull);
    expect(parseRetryAfter(''), isNull);
    expect(parseRetryAfter('-5'), isNull);
    expect(parseRetryAfter('pronto'), isNull);
    expect(parseRetryAfter('Sun, 08 Foo 2026 10:00:00 GMT', now: now), isNull);
    // RFC 850, obsoleto.
    expect(parseRetryAfter('Sunday, 08-Nov-26 10:00:00 GMT', now: now), isNull);
  });
}
