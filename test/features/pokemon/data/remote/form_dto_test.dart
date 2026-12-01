import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/remote/dtos/pokemon_detail_dto.dart';

Map<String, dynamic> _form({Object? sprites}) => {
  'id': 10001,
  'name': 'unown-b',
  'form_name': 'b',
  'is_default': false,
  'is_mega': false,
  'is_battle_only': false,
  'pokemonformsprites': sprites,
};

void main() {
  group('FormDto.spriteUrl (RF-DET-08)', () {
    test('usa la imagen home de la forma', () {
      final dto = FormDto.fromJson(
        _form(
          sprites: [
            {
              'sprites': {
                'other': {
                  'home': {'front_default': 'https://example.com/201-b.png'},
                },
                'front_default': 'https://example.com/top.png',
              },
            },
          ],
        ),
      );
      expect(dto.spriteUrl, 'https://example.com/201-b.png');
    });

    test('si no hay home, cae a front_default', () {
      final dto = FormDto.fromJson(
        _form(
          sprites: [
            {
              'sprites': {
                'other': {'home': null},
                'front_default': 'https://example.com/top.png',
              },
            },
          ],
        ),
      );
      expect(dto.spriteUrl, 'https://example.com/top.png');
    });

    test('sin imágenes, la forma queda sin sprite', () {
      expect(FormDto.fromJson(_form(sprites: const [])).spriteUrl, isNull);
      expect(FormDto.fromJson(_form()).spriteUrl, isNull);
      expect(
        FormDto.fromJson(
          _form(
            sprites: [
              {'sprites': null},
            ],
          ),
        ).spriteUrl,
        isNull,
      );
    });
  });
}
