import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/detail_actions.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/detail_labels.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/effect_summary.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/moves_section.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/stats_view.dart';

PokemonMove move(
  String name, {
  String method = 'level-up',
  int level = 0,
  int versionGroupId = 25,
  String versionGroup = 'scarlet-violet',
}) => PokemonMove(
  moveId: name.hashCode,
  name: name,
  versionGroupId: versionGroupId,
  versionGroup: versionGroup,
  learnMethod: method,
  level: level,
);

void main() {
  group('summarizeEffect (RF-DET-03)', () {
    test('un efecto corto se deja entero', () {
      const effect = 'Aumenta la Velocidad bajo el sol.';
      expect(summarizeEffect(effect), effect);
    });

    test('junta saltos de línea y espacios repetidos', () {
      expect(summarizeEffect('Sube\n  el   Ataque.'), 'Sube el Ataque.');
    });

    test('corta al final de una frase entre 140 y 160 caracteres', () {
      final first = '${'a' * 144}.';
      final summary = summarizeEffect('$first Segunda frase que sobra.');

      expect(summary, first);
      expect(summary.length, inInclusiveRange(140, 160));
    });

    test('sin fin de frase corta por palabra y añade «…»', () {
      final words = List.filled(60, 'palabra').join(' ');
      final summary = summarizeEffect(words);

      expect(summary.length, inInclusiveRange(140, 160));
      expect(summary, endsWith('palabra…'));
    });

    test('una palabra de más de 160 caracteres se corta en 160', () {
      final summary = summarizeEffect('x' * 300);

      expect(summary.length, 160);
      expect(summary, endsWith('…'));
    });

    test('ningún texto largo pasa de 160 ni queda en menos de 140', () {
      for (var n = 161; n < 400; n += 7) {
        final text = List.generate(n, (i) => i % 9 == 8 ? ' ' : 'b').join();
        expect(
          summarizeEffect(text).length,
          inInclusiveRange(140, 160),
          reason: 'largo $n',
        );
      }
    });
  });

  group('filterAndSortMoves (RF-DET-05)', () {
    final moves = [
      move('vine-whip', level: 9),
      move('tackle', level: 1),
      move('solar-beam', method: 'machine'),
      move('amnesia', method: 'egg'),
      move('growl', level: 1),
    ];

    test('por nivel: primero los de nivel en orden, luego MT y huevo', () {
      expect(filterAndSortMoves(moves).map((m) => m.name), [
        'growl',
        'tackle',
        'vine-whip',
        'solar-beam',
        'amnesia',
      ]);
    });

    test('por nombre: orden alfabético', () {
      expect(
        filterAndSortMoves(moves, sort: MoveSort.name).map((m) => m.name),
        ['amnesia', 'growl', 'solar-beam', 'tackle', 'vine-whip'],
      );
    });

    test('el filtro por método deja solo ese método', () {
      expect(filterAndSortMoves(moves, method: 'machine').map((m) => m.name), [
        'solar-beam',
      ]);
    });

    test('learnMethodsOf da los métodos presentes en orden fijo', () {
      expect(learnMethodsOf(moves), ['level-up', 'machine', 'egg']);
    });
  });

  group('textos', () {
    test('juegos y grupos huevo en español', () {
      expect(versionGroupName('scarlet-violet'), 'Escarlata y Púrpura');
      expect(versionGroupName('juego-futuro'), 'Juego futuro');
      expect(eggGroupName('humanshape'), 'Humanoide');
    });

    test('los juegos de Regiones y juegos van por fecha, sin repetir', () {
      final games = RegionsAndGamesView.gamesOf([
        move('a', versionGroupId: 25, versionGroup: 'scarlet-violet'),
        move('b', versionGroupId: 29, versionGroup: 'blue-japan'),
        move('c', versionGroupId: 1, versionGroup: 'red-blue'),
        move('d', versionGroupId: 1, versionGroup: 'red-blue'),
      ]);

      expect(games, ['blue-japan', 'red-blue', 'scarlet-violet']);
    });

    test('porcentaje de una estadística sobre 255', () {
      expect(StatsView.percentOf(255), 100);
      expect(StatsView.percentOf(45), 18);
    });
  });
}
