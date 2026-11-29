import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Huella (sha1) de un Pokémon del catálogo (OF-19 · PS-12).
///
/// Cubre solo los campos que llegan de PokeAPI en la consulta del catálogo:
/// nombre, número, generación, si es el de por defecto, imágenes y tipos con
/// su orden. Los datos de la ficha (estadísticas, altura, movimientos…) no
/// entran: se descargan aparte y no son el catálogo.
///
/// Se calcula igual al guardar y al revisar. Así, cualquier cambio que no hizo
/// la app cambia la huella, y eso es lo que detecta la revisión.
String catalogFingerprint({
  required int id,
  required String name,
  required int dexNumber,
  required int generationId,
  required bool isDefault,
  required String? artworkUrl,
  required String? spriteUrl,
  required List<({int slot, int typeId})> types,
}) {
  final ordered = [...types]..sort((a, b) => a.slot.compareTo(b.slot));
  // JSON evita ambigüedades: un nombre con «|» no puede imitar otro campo.
  final canonical = jsonEncode([
    id,
    name,
    dexNumber,
    generationId,
    isDefault,
    artworkUrl,
    spriteUrl,
    [
      for (final t in ordered) [t.slot, t.typeId],
    ],
  ]);
  return sha1.convert(utf8.encode(canonical)).toString();
}
