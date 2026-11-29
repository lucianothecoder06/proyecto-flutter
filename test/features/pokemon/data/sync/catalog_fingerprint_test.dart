import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/sync/catalog_fingerprint.dart';

String _fp({
  String name = 'bulbasaur',
  String? artwork = 'https://a/1.png',
  List<({int slot, int typeId})> types = const [
    (slot: 1, typeId: 12),
    (slot: 2, typeId: 4),
  ],
}) => catalogFingerprint(
  id: 1,
  name: name,
  dexNumber: 1,
  generationId: 1,
  isDefault: true,
  artworkUrl: artwork,
  spriteUrl: 'https://a/s1.png',
  types: types,
);

void main() {
  group('catalogFingerprint (OF-19 · PS-12)', () {
    test('mismos datos, misma huella', () {
      expect(_fp(), _fp());
    });

    test('cambiar un campo del catálogo cambia la huella', () {
      expect(_fp(name: 'bulbasaur2'), isNot(_fp()));
      expect(_fp(artwork: null), isNot(_fp()));
      expect(
        _fp(types: const [(slot: 1, typeId: 10), (slot: 2, typeId: 4)]),
        isNot(_fp()),
      );
    });

    test('el orden de los tipos en la lista no cambia la huella', () {
      expect(
        _fp(types: const [(slot: 2, typeId: 4), (slot: 1, typeId: 12)]),
        _fp(),
      );
    });

    test('un nombre que imita a otro campo no produce la misma huella', () {
      expect(_fp(name: 'a|b'), isNot(_fp(name: 'a')));
    });
  });
}
