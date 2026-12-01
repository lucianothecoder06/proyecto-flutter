import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/remote/dtos/pokemon_detail_dto.dart';

/// Detalle leído de una respuesta real de PokeAPI (ADR-0002):
/// `pokemon_detail_eevee` (cadena con ocho ramas) y `pokemon_detail_tauros`
/// (no evoluciona, pero tiene tres variantes de Paldea).
PokemonDetailDto loadDetailFixture(String name) {
  final json = jsonDecode(File('test/fixtures/$name.json').readAsStringSync());
  final data = (json as Map<String, dynamic>)['data'] as Map<String, dynamic>;
  return PokemonDetailDto.fromJson(
    (data['pokemon'] as List<dynamic>).single as Map<String, dynamic>,
  );
}

/// Respuesta real de `MoveDetails` (v6) para los movimientos de [name].
List<MoveDetailDto> loadMoveDetailsFixture(String name) {
  final json = jsonDecode(File('test/fixtures/$name.json').readAsStringSync());
  final data = (json as Map<String, dynamic>)['data'] as Map<String, dynamic>;
  return [
    for (final m in data['move'] as List<dynamic>)
      MoveDetailDto.fromJson(m as Map<String, dynamic>),
  ];
}

void main() {
  group('MoveDetailDto (v6)', () {
    late Map<String, MoveDetailDto> byName;

    setUpAll(() {
      byName = {
        for (final m in loadMoveDetailsFixture('move_details_eevee')) m.name: m,
      };
    });

    test('lee tipo, poder, precisión, PP, clase y textos', () {
      final tackle = byName['tackle']!;
      expect(tackle.power, 40);
      expect(tackle.accuracy, 100);
      expect(tackle.pp, 35);
      expect(tackle.priority, 0);
      expect(tackle.typeId, 1);
      expect(tackle.damageClassId, 2);
      expect(tackle.spanishName, 'Placaje');
      expect(tackle.flavorTexts.map((f) => f.language), ['es', 'en']);
    });

    test('poder y precisión pueden ser nulos', () {
      // Gruñido es de estado (sin poder); Rapidez nunca falla.
      expect(byName['growl']!.power, isNull);
      expect(byName['swift']!.accuracy, isNull);
    });

    test('trae un movimiento por id, sin repetir', () {
      expect(byName, hasLength(74));
    });
  });

  group('Eevee (cadena ramificada)', () {
    late PokemonDetailDto eevee;

    setUpAll(() => eevee = loadDetailFixture('pokemon_detail_eevee'));

    test('trae los campos del catálogo, medidas y sprites shiny', () {
      expect(eevee.pokemon.id, 133);
      expect(eevee.pokemon.name, 'eevee');
      expect(eevee.pokemon.generationId, 1);
      expect(eevee.pokemon.types.single.typeName, 'normal');
      expect(eevee.height, 3);
      expect(eevee.weight, 65);
      expect(
        eevee.shinyArtworkUrl,
        endsWith('/official-artwork/shiny/133.png'),
      );
      expect(eevee.shinySpriteUrl, endsWith('/shiny/133.png'));
    });

    test('las seis estadísticas base en orden de stat_id', () {
      expect(eevee.stats.map((s) => (s.statName, s.baseStat)), [
        ('hp', 55),
        ('attack', 55),
        ('defense', 50),
        ('special-attack', 45),
        ('special-defense', 65),
        ('speed', 55),
      ]);
      expect(eevee.stats.fold<int>(0, (n, s) => n + s.baseStat), 325);
      expect(eevee.stats[4].effort, 1);
    });

    test('habilidades con oculta, nombre en español y efecto', () {
      expect(eevee.abilities.map((a) => (a.slot, a.ability.name, a.isHidden)), [
        (1, 'run-away', false),
        (2, 'adaptability', false),
        (3, 'anticipation', true),
      ]);
      final runAway = eevee.abilities.first.ability;
      expect(runAway.spanishName, 'Fuga');
      expect(runAway.effects.single.language, 'en');
      expect(runAway.effects.single.text, contains('fleeing'));
    });

    test('la cadena tiene a Eevee como raíz y ocho evoluciones', () {
      final chain = eevee.species.chain;
      expect(chain.first.name, 'eevee');
      expect(chain.first.evolvesFromSpeciesId, isNull);
      expect(chain.first.evolutions, isEmpty);

      final branches = chain.where((s) => s.evolvesFromSpeciesId == 133);
      expect(branches.map((s) => s.name), [
        'vaporeon',
        'jolteon',
        'flareon',
        'espeon',
        'umbreon',
        'leafeon',
        'glaceon',
        'sylveon',
      ]);
    });

    test('las condiciones de evolución traen trigger y detalles', () {
      ChainSpeciesDto species(String name) =>
          eevee.species.chain.firstWhere((s) => s.name == name);

      final vaporeon = species('vaporeon').evolutions.single;
      expect(vaporeon.trigger, 'use-item');
      expect(vaporeon.item, 'water-stone');

      final espeon = species('espeon').evolutions.single;
      expect(espeon.trigger, 'level-up');
      expect(espeon.minHappiness, 160);
      expect(espeon.timeOfDay, 'day');

      // Leafeon tiene varias formas de evolucionar según la generación.
      final leafeon = species('leafeon').evolutions;
      expect(leafeon.length, greaterThan(1));
      expect(leafeon.map((e) => e.location), contains('eterna-forest'));
      expect(leafeon.map((e) => e.item), contains('leaf-stone'));

      final sylveon = species('sylveon').evolutions;
      expect(sylveon.map((e) => e.knownMoveType), everyElement('fairy'));
    });

    test('grupos huevo, formas y variantes', () {
      expect(eevee.species.eggGroups.map((g) => g.name), ['ground']);
      expect(eevee.forms.first.name, 'eevee');
      expect(eevee.forms.first.isDefault, isTrue);
      expect(eevee.species.varieties.first.id, 133);
    });

    test('movimientos con versión, método y nivel', () {
      expect(eevee.moves, isNotEmpty);
      final first = eevee.moves.first;
      expect(first.versionGroupName, 'red-blue');
      expect(first.methodName, 'level-up');
      expect(first.level, greaterThanOrEqualTo(1));

      final methods = eevee.moves.map((m) => m.methodName).toSet();
      expect(methods, containsAll(['level-up', 'egg', 'machine']));
      // Lo que no se aprende por nivel llega con nivel 0.
      expect(
        eevee.moves.where((m) => m.methodName == 'machine').map((m) => m.level),
        everyElement(0),
      );
    });
  });

  group('Tauros (sin evolución)', () {
    late PokemonDetailDto tauros;

    setUpAll(() => tauros = loadDetailFixture('pokemon_detail_tauros'));

    test('su cadena solo lo tiene a él', () {
      expect(tauros.species.chain.single.name, 'tauros');
      expect(tauros.species.chain.single.evolutions, isEmpty);
      expect(tauros.species.evolvesFromSpeciesId, isNull);
    });

    test('las variantes de Paldea vienen con sus tipos', () {
      final varieties = tauros.species.varieties;
      expect(varieties.map((v) => v.id), [128, 10250, 10251, 10252]);
      expect(varieties.where((v) => v.isDefault).single.id, 128);
      expect(varieties.every((v) => v.speciesId == 128), isTrue);
      final blaze = varieties.firstWhere((v) => v.id == 10251);
      expect(blaze.types.map((t) => t.typeName), ['fighting', 'fire']);
    });

    test('dos grupos huevo y una habilidad oculta', () {
      expect(tauros.species.eggGroups, isNotEmpty);
      expect(tauros.abilities.where((a) => a.isHidden), hasLength(1));
    });
  });

  test('lanza FormatException si falta un campo del detalle', () {
    final json = jsonDecode(
      File('test/fixtures/pokemon_detail_tauros.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final pokemon =
        ((json['data'] as Map<String, dynamic>)['pokemon'] as List<dynamic>)
                  .single
              as Map<String, dynamic>
          ..remove('pokemonstats');

    expect(
      () => PokemonDetailDto.fromJson(pokemon),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('pokemonstats'),
        ),
      ),
    );
  });
}
