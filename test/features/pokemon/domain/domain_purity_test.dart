import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// RNF-MAN-02: el dominio es Dart puro. Si alguien importa Flutter, Dio o
/// Drift en `domain/`, esta prueba falla y señala el archivo.
void main() {
  test('domain/ no importa Flutter, Dio ni Drift', () {
    final forbidden = RegExp(
      r'''^\s*(import|export)\s+['"]package:(flutter|dio|drift)[/_]''',
      multiLine: true,
    );

    final offenders = Directory('lib/features/pokemon/domain')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => forbidden.hasMatch(file.readAsStringSync()))
        .map((file) => file.path)
        .toList();

    expect(offenders, isEmpty);
  });
}
