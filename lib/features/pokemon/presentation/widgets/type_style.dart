import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/pokemon_type.dart';

/// Nombre en inglés (el de PokeAPI) y en español, y color de cada tipo.
///
/// Las claves son los ids de PokeAPI (1 = normal … 18 = hada), que no cambian
/// entre sincronizaciones; por eso los filtros guardan ids y no nombres.
abstract final class TypeStyle {
  static const all = <int, (String name, String spanish, Color color)>{
    1: ('normal', 'Normal', Color(0xFF9FA19F)),
    2: ('fighting', 'Lucha', Color(0xFFFF8000)),
    3: ('flying', 'Volador', Color(0xFF81B9EF)),
    4: ('poison', 'Veneno', Color(0xFF9141CB)),
    5: ('ground', 'Tierra', Color(0xFF915121)),
    6: ('rock', 'Roca', Color(0xFFAFA981)),
    7: ('bug', 'Bicho', Color(0xFF91A119)),
    8: ('ghost', 'Fantasma', Color(0xFF704170)),
    9: ('steel', 'Acero', Color(0xFF60A1B8)),
    10: ('fire', 'Fuego', Color(0xFFE62829)),
    11: ('water', 'Agua', Color(0xFF2980EF)),
    12: ('grass', 'Planta', Color(0xFF3FA129)),
    13: ('electric', 'Eléctrico', Color(0xFFFAC000)),
    14: ('psychic', 'Psíquico', Color(0xFFEF4179)),
    15: ('ice', 'Hielo', Color(0xFF3DCEF3)),
    16: ('dragon', 'Dragón', Color(0xFF5060E1)),
    17: ('dark', 'Siniestro', Color(0xFF624D4E)),
    18: ('fairy', 'Hada', Color(0xFFEF70EF)),
  };

  static const _fallback = Color(0xFF8A8A8A);

  /// Nombre en español a partir del id, o el nombre interno si es un tipo
  /// que esta versión no conoce (p. ej. `stellar`).
  static String spanishName(PokemonType type) =>
      all[type.id]?.$2 ?? _capitalize(type.name);

  /// Nombre en inglés: el de PokeAPI con mayúscula (`fairy` → `Fairy`).
  static String englishName(PokemonType type) =>
      _capitalize(all[type.id]?.$1 ?? type.name);

  /// Nombre en el idioma de [l10n] (RF-COM-05); sin él, en español.
  static String localizedName(PokemonType type, [AppLocalizations? l10n]) =>
      l10n != null && l10n.isEnglish ? englishName(type) : spanishName(type);

  /// Nombre de un tipo dado solo por su id.
  static String nameForId(int id, [AppLocalizations? l10n]) =>
      localizedName(PokemonType(id: id, name: all[id]?.$1 ?? '$id'), l10n);

  static Color color(PokemonType type) => all[type.id]?.$3 ?? _fallback;

  /// Negro o blanco, el que más contraste tenga con [background]. Con
  /// cualquier color de fondo uno de los dos llega a 4,5:1 (RNF-ACC); el
  /// blanco fijo de antes no pasaba en Eléctrico, Hielo, Volador…
  static Color onColor(Color background) {
    final l = background.computeLuminance();
    return (1.05 / (l + 0.05)) >= ((l + 0.05) / 0.05)
        ? Colors.white
        : Colors.black;
  }

  static Color colorForId(int id) => all[id]?.$3 ?? _fallback;

  static String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

/// Etiqueta compacta de un tipo con su color.
class TypeBadge extends StatelessWidget {
  const TypeBadge({required this.type, this.dense = false, super.key});

  final PokemonType type;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final color = TypeStyle.color(type);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(dense ? 4 : 6),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 6 : 10,
          vertical: dense ? 1 : 3,
        ),
        child: Text(
          TypeStyle.localizedName(type, context.l10n),
          style: TextStyle(
            color: TypeStyle.onColor(color),
            fontSize: dense ? 11 : 13,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
      ),
    );
  }
}

/// Nombre del Pokémon para mostrar: primera letra en mayúscula, como en el
/// catálogo (`venusaur-mega` → `Venusaur-mega`).
String displayPokemonName(String name) =>
    name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);

/// `#0025`
String dexLabel(int dexNumber) => '#${dexNumber.toString().padLeft(4, '0')}';

/// Generaciones en números romanos, para el filtro.
const generationLabels = <int, String>{
  1: 'I',
  2: 'II',
  3: 'III',
  4: 'IV',
  5: 'V',
  6: 'VI',
  7: 'VII',
  8: 'VIII',
  9: 'IX',
};
