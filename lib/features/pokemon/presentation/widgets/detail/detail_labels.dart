/// Textos de la ficha que PokeAPI da en inglés o como nombre interno.
library;

/// `run-away` → `Run away`. Respaldo para lo que no tiene traducción.
String prettyApiName(String apiName) {
  final text = apiName.replaceAll('-', ' ');
  return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

/// Grupos de versiones en orden de lanzamiento, según el campo `order` de
/// `/version-group` en PokeAPI, con el nombre de los juegos en español.
const _versionGroups = <(String, String)>[
  ('red-green-japan', 'Rojo y Verde (JP)'),
  ('blue-japan', 'Azul (JP)'),
  ('red-blue', 'Rojo y Azul'),
  ('yellow', 'Amarillo'),
  ('gold-silver', 'Oro y Plata'),
  ('crystal', 'Cristal'),
  ('ruby-sapphire', 'Rubí y Zafiro'),
  ('emerald', 'Esmeralda'),
  ('colosseum', 'Colosseum'),
  ('xd', 'XD'),
  ('firered-leafgreen', 'Rojo Fuego y Verde Hoja'),
  ('diamond-pearl', 'Diamante y Perla'),
  ('platinum', 'Platino'),
  ('heartgold-soulsilver', 'Oro HeartGold y Plata SoulSilver'),
  ('black-white', 'Negro y Blanco'),
  ('black-2-white-2', 'Negro 2 y Blanco 2'),
  ('x-y', 'X e Y'),
  ('omega-ruby-alpha-sapphire', 'Rubí Omega y Zafiro Alfa'),
  ('sun-moon', 'Sol y Luna'),
  ('ultra-sun-ultra-moon', 'Ultrasol y Ultraluna'),
  ('lets-go-pikachu-lets-go-eevee', "Let's Go, Pikachu! y Eevee!"),
  ('sword-shield', 'Espada y Escudo'),
  ('the-isle-of-armor', 'La isla de la armadura'),
  ('the-crown-tundra', 'Las nieves de la corona'),
  ('brilliant-diamond-shining-pearl', 'Diamante Brillante y Perla Reluciente'),
  ('legends-arceus', 'Leyendas: Arceus'),
  ('scarlet-violet', 'Escarlata y Púrpura'),
  ('the-teal-mask', 'La máscara turquesa'),
  ('the-indigo-disk', 'El disco índigo'),
  ('legends-za', 'Leyendas: Z-A'),
  ('mega-dimension', 'Megadimensión'),
  ('champions', 'Champions'),
];

/// Posición de un grupo de versiones por fecha de salida. Uno que no esté en
/// la lista es de un juego posterior: va al final, por su id. El id de
/// PokeAPI solo no sirve: los juegos japoneses de la Gen I tienen ids 28 y 29.
int versionGroupReleaseRank(String versionGroup, int id) {
  final index = _versionGroups.indexWhere((v) => v.$1 == versionGroup);
  return index >= 0 ? index : _versionGroups.length + id;
}

/// `scarlet-violet` → `Escarlata y Púrpura`.
String versionGroupName(String versionGroup) {
  for (final (apiName, spanish) in _versionGroups) {
    if (apiName == versionGroup) return spanish;
  }
  return prettyApiName(versionGroup);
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

const _eggGroups = {
  'monster': 'Monstruo',
  'water1': 'Agua 1',
  'water2': 'Agua 2',
  'water3': 'Agua 3',
  'bug': 'Bicho',
  'flying': 'Volador',
  'ground': 'Campo',
  'fairy': 'Hada',
  'plant': 'Planta',
  'humanshape': 'Humanoide',
  'mineral': 'Mineral',
  'indeterminate': 'Amorfo',
  'ditto': 'Ditto',
  'dragon': 'Dragón',
  'no-eggs': 'Desconocido',
};

/// `humanshape` → `Humanoide`.
String eggGroupName(String apiName) =>
    _eggGroups[apiName] ?? prettyApiName(apiName);
