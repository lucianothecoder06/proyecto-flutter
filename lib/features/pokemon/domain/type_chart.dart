/// Tabla de efectividad entre tipos y cálculo de daño recibido (RF-DET-06).
///
/// Dart puro (RNF-MAN-02). La tabla viene de PokeAPI (`typeefficacy`, Gen 6
/// en adelante, 18 tipos) y se guardó en el código: la efectividad entre
/// tipos no cambia entre sincronizaciones y así el cálculo funciona sin red
/// ni consultas a la base.
///
/// Los multiplicadores se manejan en porcentaje entero (0, 25, 50, 100, 200,
/// 400) para no mezclar decimales al multiplicar dos tipos.
abstract final class TypeChart {
  /// Filas = tipo atacante, columnas = tipo defensor, en porcentaje.
  /// Índice = id de PokeAPI − 1 (1 = normal … 18 = hada).
  // dart format off
  static const _table = <List<int>>[
    //                 nor fig fly poi gro roc bug gho ste fir wat gra ele psy ice dra dar fai
    [100, 100, 100, 100, 100,  50, 100,   0,  50, 100, 100, 100, 100, 100, 100, 100, 100, 100], // normal
    [200, 100,  50,  50, 100, 200,  50,   0, 200, 100, 100, 100, 100,  50, 200, 100, 200,  50], // fighting
    [100, 200, 100, 100, 100,  50, 200, 100,  50, 100, 100, 200,  50, 100, 100, 100, 100, 100], // flying
    [100, 100, 100,  50,  50,  50, 100,  50,   0, 100, 100, 200, 100, 100, 100, 100, 100, 200], // poison
    [100, 100,   0, 200, 100, 200,  50, 100, 200, 200, 100,  50, 200, 100, 100, 100, 100, 100], // ground
    [100,  50, 200, 100,  50, 100, 200, 100,  50, 200, 100, 100, 100, 100, 200, 100, 100, 100], // rock
    [100,  50,  50,  50, 100, 100, 100,  50,  50,  50, 100, 200, 100, 200, 100, 100, 200,  50], // bug
    [  0, 100, 100, 100, 100, 100, 100, 200, 100, 100, 100, 100, 100, 200, 100, 100,  50, 100], // ghost
    [100, 100, 100, 100, 100, 200, 100, 100,  50,  50,  50, 100,  50, 100, 200, 100, 100, 200], // steel
    [100, 100, 100, 100, 100,  50, 200, 100, 200,  50,  50, 200, 100, 100, 200,  50, 100, 100], // fire
    [100, 100, 100, 100, 200, 200, 100, 100, 100, 200,  50,  50, 100, 100, 100,  50, 100, 100], // water
    [100, 100,  50,  50, 200, 200,  50, 100,  50,  50, 200,  50, 100, 100, 100,  50, 100, 100], // grass
    [100, 100, 200, 100,   0, 100, 100, 100, 100, 100, 200,  50,  50, 100, 100,  50, 100, 100], // electric
    [100, 200, 100, 200, 100, 100, 100, 100,  50, 100, 100, 100, 100,  50, 100, 100,   0, 100], // psychic
    [100, 100, 200, 100, 200, 100, 100, 100,  50,  50,  50, 200, 100, 100,  50, 200, 100, 100], // ice
    [100, 100, 100, 100, 100, 100, 100, 100,  50, 100, 100, 100, 100, 100, 100, 200, 100,   0], // dragon
    [100,  50, 100, 100, 100, 100, 100, 200, 100, 100, 100, 100, 100, 200, 100, 100,  50,  50], // dark
    [100, 200, 100,  50, 100, 100, 100, 100,  50,  50, 100, 100, 100, 100, 100, 200, 200, 100], // fairy
  ];
  // dart format on

  /// Porcentaje de daño que el tipo [attackerId] hace al tipo [defenderId]:
  /// 0, 50, 100 o 200. Un id desconocido cuenta como neutro (100).
  static int efficacy(int attackerId, int defenderId) {
    if (!_inRange(attackerId) || !_inRange(defenderId)) return 100;
    return _table[attackerId - 1][defenderId - 1];
  }

  /// Daño total recibido de cada tipo atacante, en porcentaje, para un
  /// Pokémon con los tipos [defenderIds] (uno o dos).
  ///
  /// El resultado solo trae los tipos que no hacen daño normal (≠ 100), agrupados
  /// por multiplicador y ordenados de mayor a menor (400 antes que 200…). Un
  /// tipo de ataque que pega ×2 contra un tipo y ×0.5 contra otro queda en
  /// ×1 y no aparece.
  static Map<int, List<int>> damageTaken(List<int> defenderIds) {
    final byMultiplier = <int, List<int>>{};
    for (var attacker = 1; attacker <= _table.length; attacker++) {
      var percent = 100;
      for (final defender in defenderIds) {
        percent = percent * efficacy(attacker, defender) ~/ 100;
      }
      if (percent == 100) continue;
      byMultiplier.putIfAbsent(percent, () => []).add(attacker);
    }
    final keys = byMultiplier.keys.toList()..sort((a, b) => b.compareTo(a));
    return {for (final k in keys) k: byMultiplier[k]!};
  }

  static bool _inRange(int typeId) => typeId >= 1 && typeId <= _table.length;
}
