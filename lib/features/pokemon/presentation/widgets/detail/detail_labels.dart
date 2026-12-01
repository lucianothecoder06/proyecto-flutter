/// Textos de la ficha que PokeAPI da en inglés o como nombre interno, con
/// su nombre en español y en inglés (RF-COM-05). Son nombres propios de los
/// juegos, así que viven aquí en tablas y no en los ARB.
///
/// Las funciones reciben el [AppLocalizations] de la pantalla; sin él, dan
/// el nombre en español.
library;

import 'package:intl/intl.dart';

import '../../../../../l10n/l10n.dart';

/// `run-away` → `Run away`. Respaldo para lo que no tiene traducción.
String prettyApiName(String apiName) {
  final text = apiName.replaceAll('-', ' ');
  return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

/// `fire-stone` → `Fire Stone`: así escriben los juegos en inglés los
/// nombres de objetos y juegos.
String titleCaseApiName(String apiName) => apiName
    .split('-')
    .where((w) => w.isNotEmpty)
    .map((w) => w[0].toUpperCase() + w.substring(1))
    .join(' ');

bool _english(AppLocalizations? l10n) => l10n?.isEnglish ?? false;

/// Grupos de versiones en orden de lanzamiento, según el campo `order` de
/// `/version-group` en PokeAPI, con el nombre de los juegos en español y en
/// inglés.
const _versionGroups = <(String, String, String)>[
  ('red-green-japan', 'Rojo y Verde (JP)', 'Red and Green (JP)'),
  ('blue-japan', 'Azul (JP)', 'Blue (JP)'),
  ('red-blue', 'Rojo y Azul', 'Red and Blue'),
  ('yellow', 'Amarillo', 'Yellow'),
  ('gold-silver', 'Oro y Plata', 'Gold and Silver'),
  ('crystal', 'Cristal', 'Crystal'),
  ('ruby-sapphire', 'Rubí y Zafiro', 'Ruby and Sapphire'),
  ('emerald', 'Esmeralda', 'Emerald'),
  ('colosseum', 'Colosseum', 'Colosseum'),
  ('xd', 'XD', 'XD'),
  ('firered-leafgreen', 'Rojo Fuego y Verde Hoja', 'FireRed and LeafGreen'),
  ('diamond-pearl', 'Diamante y Perla', 'Diamond and Pearl'),
  ('platinum', 'Platino', 'Platinum'),
  (
    'heartgold-soulsilver',
    'Oro HeartGold y Plata SoulSilver',
    'HeartGold and SoulSilver',
  ),
  ('black-white', 'Negro y Blanco', 'Black and White'),
  ('black-2-white-2', 'Negro 2 y Blanco 2', 'Black 2 and White 2'),
  ('x-y', 'X e Y', 'X and Y'),
  (
    'omega-ruby-alpha-sapphire',
    'Rubí Omega y Zafiro Alfa',
    'Omega Ruby and Alpha Sapphire',
  ),
  ('sun-moon', 'Sol y Luna', 'Sun and Moon'),
  ('ultra-sun-ultra-moon', 'Ultrasol y Ultraluna', 'Ultra Sun and Ultra Moon'),
  (
    'lets-go-pikachu-lets-go-eevee',
    "Let's Go, Pikachu! y Eevee!",
    "Let's Go, Pikachu! and Eevee!",
  ),
  ('sword-shield', 'Espada y Escudo', 'Sword and Shield'),
  ('the-isle-of-armor', 'La isla de la armadura', 'The Isle of Armor'),
  ('the-crown-tundra', 'Las nieves de la corona', 'The Crown Tundra'),
  (
    'brilliant-diamond-shining-pearl',
    'Diamante Brillante y Perla Reluciente',
    'Brilliant Diamond and Shining Pearl',
  ),
  ('legends-arceus', 'Leyendas: Arceus', 'Legends: Arceus'),
  ('scarlet-violet', 'Escarlata y Púrpura', 'Scarlet and Violet'),
  ('the-teal-mask', 'La máscara turquesa', 'The Teal Mask'),
  ('the-indigo-disk', 'El disco índigo', 'The Indigo Disk'),
  ('legends-za', 'Leyendas: Z-A', 'Legends: Z-A'),
  ('mega-dimension', 'Megadimensión', 'Mega Dimension'),
  ('champions', 'Champions', 'Champions'),
];

/// Posición de un grupo de versiones por fecha de salida. Uno que no esté en
/// la lista es de un juego posterior: va al final, por su id. El id de
/// PokeAPI solo no sirve: los juegos japoneses de la Gen I tienen ids 28 y 29.
int versionGroupReleaseRank(String versionGroup, int id) {
  final index = _versionGroups.indexWhere((v) => v.$1 == versionGroup);
  return index >= 0 ? index : _versionGroups.length + id;
}

/// `scarlet-violet` → `Escarlata y Púrpura` (o `Scarlet and Violet`).
String versionGroupName(String versionGroup, [AppLocalizations? l10n]) {
  for (final (apiName, spanish, english) in _versionGroups) {
    if (apiName == versionGroup) return _english(l10n) ? english : spanish;
  }
  return _english(l10n)
      ? titleCaseApiName(versionGroup)
      : prettyApiName(versionGroup);
}

/// Región de cada generación, con su nombre en español.
const generationRegions = <int, String>{
  1: 'Kanto',
  2: 'Johto',
  3: 'Hoenn',
  4: 'Sinnoh',
  5: 'Teselia',
  6: 'Kalos',
  7: 'Alola',
  8: 'Galar',
  9: 'Paldea',
};

/// Región de [generation] en el idioma de [l10n]; solo Teselia cambia
/// (Unova en inglés).
String? regionName(int generation, [AppLocalizations? l10n]) =>
    _english(l10n) && generation == 5 ? 'Unova' : generationRegions[generation];

const _eggGroups = {
  'monster': ('Monstruo', 'Monster'),
  'water1': ('Agua 1', 'Water 1'),
  'water2': ('Agua 2', 'Water 2'),
  'water3': ('Agua 3', 'Water 3'),
  'bug': ('Bicho', 'Bug'),
  'flying': ('Volador', 'Flying'),
  'ground': ('Campo', 'Field'),
  'fairy': ('Hada', 'Fairy'),
  'plant': ('Planta', 'Grass'),
  'humanshape': ('Humanoide', 'Human-Like'),
  'mineral': ('Mineral', 'Mineral'),
  'indeterminate': ('Amorfo', 'Amorphous'),
  'ditto': ('Ditto', 'Ditto'),
  'dragon': ('Dragón', 'Dragon'),
  'no-eggs': ('Desconocido', 'Undiscovered'),
};

/// `humanshape` → `Humanoide` (o `Human-Like`).
String eggGroupName(String apiName, [AppLocalizations? l10n]) {
  final names = _eggGroups[apiName];
  if (names == null) return prettyApiName(apiName);
  return _english(l10n) ? names.$2 : names.$1;
}

/// Objetos de evolución más comunes en español; en inglés, y los que no
/// están aquí, salen del nombre de PokeAPI (`fire-stone` → `Fire Stone`).
const _itemNames = {
  'fire-stone': 'Piedra Fuego',
  'water-stone': 'Piedra Agua',
  'thunder-stone': 'Piedra Trueno',
  'leaf-stone': 'Piedra Hoja',
  'moon-stone': 'Piedra Lunar',
  'sun-stone': 'Piedra Solar',
  'shiny-stone': 'Piedra Día',
  'dusk-stone': 'Piedra Noche',
  'dawn-stone': 'Piedra Alba',
  'ice-stone': 'Piedra Hielo',
  'oval-stone': 'Piedra Oval',
  'kings-rock': 'Roca del Rey',
  'metal-coat': 'Revestimiento Metálico',
  'dragon-scale': 'Escama Dragón',
  'up-grade': 'Mejora',
  'dubious-disc': 'Disco Extraño',
  'protector': 'Protector',
  'electirizer': 'Electrizador',
  'magmarizer': 'Magmatizador',
  'reaper-cloth': 'Tela Terrible',
  'razor-claw': 'Garra Afilada',
  'razor-fang': 'Colmillo Agudo',
  'prism-scale': 'Escama Bella',
  'deep-sea-tooth': 'Diente Marino',
  'deep-sea-scale': 'Escama Marina',
  'sachet': 'Saquito Fragante',
  'whipped-dream': 'Dulce de Nata',
};

/// Los pocos objetos cuyo nombre en inglés no sale de su nombre interno.
const _englishItemNames = {'kings-rock': "King's Rock", 'up-grade': 'Up-Grade'};

/// `fire-stone` → `Piedra Fuego` (o `Fire Stone`).
String itemName(String apiName, [AppLocalizations? l10n]) => _english(l10n)
    ? _englishItemNames[apiName] ?? titleCaseApiName(apiName)
    : _itemNames[apiName] ?? prettyApiName(apiName);

/// `6.9` → «6,9 m» en español y «6.9 m» en inglés; `null` → «—».
String formatMeasure(double? value, String unit, [AppLocalizations? l10n]) {
  if (value == null) return '—';
  final locale = (l10n ?? spanishStrings).localeName;
  return '${NumberFormat('0.0', locale).format(value)} $unit';
}
