import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/domain/type_chart.dart';

// Ids de PokeAPI: 1 normal, 2 lucha, 3 volador, 4 veneno, 5 tierra, 6 roca,
// 7 bicho, 8 fantasma, 9 acero, 10 fuego, 11 agua, 12 planta, 13 eléctrico,
// 14 psíquico, 15 hielo, 16 dragón, 17 siniestro, 18 hada.
void main() {
  group('TypeChart.efficacy', () {
    test('lee la tabla con el orden atacante → defensor', () {
      expect(TypeChart.efficacy(11, 10), 200); // agua contra fuego
      expect(TypeChart.efficacy(10, 11), 50); // fuego contra agua
      expect(TypeChart.efficacy(13, 5), 0); // eléctrico contra tierra
    });

    test('un id desconocido cuenta como neutro', () {
      expect(TypeChart.efficacy(0, 1), 100);
      expect(TypeChart.efficacy(1, 99), 100);
    });
  });

  group('TypeChart.damageTaken', () {
    test('un tipo sencillo: fuego recibe ×2, ×0.5 y nada más', () {
      expect(TypeChart.damageTaken([10]), {
        200: [5, 6, 11], // tierra, roca, agua
        50: [7, 9, 10, 12, 15, 18], // bicho, acero, fuego, planta, hielo, hada
      });
    });

    test('normal: solo ×2 lucha y ×0 fantasma', () {
      expect(TypeChart.damageTaken([1]), {
        200: [2],
        0: [8],
      });
    });

    test('dos tipos multiplican: hielo contra dragón-volador es ×4', () {
      final result = TypeChart.damageTaken([16, 3]);
      expect(result[400], contains(15));
    });

    test('dos efectos opuestos se anulan y no aparecen', () {
      // Agua contra agua/tierra: ×0.5 × ×2 = ×1, no entra en el resultado.
      final result = TypeChart.damageTaken([11, 5]);
      expect(result.values.expand((ids) => ids), isNot(contains(11)));
    });

    test('un inmune a un tipo lo deja en ×0 aunque el otro sea débil', () {
      // Tierra/volador: eléctrico es ×0 (tierra) × ×2 (volador) = ×0, y agua
      // es ×2 (tierra) × ×1 (volador) = ×2.
      final result = TypeChart.damageTaken([5, 3]);
      expect(result[0], contains(13));
      expect(result[200], contains(11));
      expect(result[0], isNot(contains(11)));
    });

    test('las claves van de mayor a menor multiplicador', () {
      final keys = TypeChart.damageTaken([16, 3]).keys.toList();
      expect(keys, [...keys]..sort((a, b) => b.compareTo(a)));
    });
  });
}
