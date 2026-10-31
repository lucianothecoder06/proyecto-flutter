import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';

void main() {
  const grass = PokemonType(id: 12, name: 'grass');
  const poison = PokemonType(id: 4, name: 'poison');

  Pokemon bulbasaur({List<PokemonType> types = const [grass, poison]}) =>
      Pokemon(
        id: 1,
        name: 'bulbasaur',
        dexNumber: 1,
        generationId: 1,
        types: types,
      );

  test('dos Pokémon con los mismos datos son iguales', () {
    expect(bulbasaur(), bulbasaur());
    expect(bulbasaur().hashCode, bulbasaur().hashCode);
  });

  test('el orden de los tipos importa', () {
    expect(bulbasaur(), isNot(bulbasaur(types: const [poison, grass])));
  });

  test('tipo primario y secundario', () {
    expect(bulbasaur().primaryType, grass);
    expect(bulbasaur().secondaryType, poison);
    expect(bulbasaur(types: const [grass]).secondaryType, isNull);
  });
}
