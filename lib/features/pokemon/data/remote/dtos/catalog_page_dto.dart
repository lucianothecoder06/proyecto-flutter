/// DTOs de la consulta `CatalogPage` (ver `pokemon_queries.dart`).
///
/// Reflejan el JSON de PokeAPI tal cual llega, sin decidir nada de la app:
/// convertirlos a filas de Drift o a entidades es trabajo de los mappers.
/// Si falta un campo obligatorio o tiene otro tipo, `fromJson` lanza
/// [FormatException] y la fuente remota lo traduce a `ParsingFailure`.
library;

/// Una página del catálogo más el total de Pokémon en PokeAPI.
class CatalogPageDto {
  const CatalogPageDto({required this.pokemon, required this.totalCount});

  /// Recibe el objeto `data` de la respuesta GraphQL.
  factory CatalogPageDto.fromJson(Map<String, dynamic> data) {
    final list = _read<List<dynamic>>(data, 'pokemon');
    final aggregate = _read<Map<String, dynamic>>(
      _read<Map<String, dynamic>>(data, 'pokemon_aggregate'),
      'aggregate',
    );
    return CatalogPageDto(
      pokemon: [
        for (final item in list)
          PokemonDto.fromJson(_cast<Map<String, dynamic>>(item, 'pokemon[]')),
      ],
      totalCount: _read<int>(aggregate, 'count'),
    );
  }

  final List<PokemonDto> pokemon;
  final int totalCount;
}

class PokemonDto {
  const PokemonDto({
    required this.id,
    required this.name,
    required this.speciesId,
    required this.isDefault,
    required this.generationId,
    required this.types,
    this.artworkUrl,
    this.spriteUrl,
  });

  factory PokemonDto.fromJson(Map<String, dynamic> json) {
    final species = _read<Map<String, dynamic>>(json, 'pokemonspecy');
    final types = _read<List<dynamic>>(json, 'pokemontypes');
    // `pokemonsprites` es una lista de 0 o 1 elementos; las URLs pueden ser
    // null en algunas formas alternativas (PS-08).
    final sprites = json['pokemonsprites'];
    final sprite = sprites is List && sprites.isNotEmpty
        ? _cast<Map<String, dynamic>>(sprites.first, 'pokemonsprites[0]')
        : const <String, dynamic>{};

    return PokemonDto(
      id: _read<int>(json, 'id'),
      name: _read<String>(json, 'name'),
      speciesId: _read<int>(json, 'pokemon_species_id'),
      isDefault: _read<bool>(json, 'is_default'),
      generationId: _read<int>(species, 'generation_id'),
      types: [
        for (final item in types)
          PokemonTypeSlotDto.fromJson(
            _cast<Map<String, dynamic>>(item, 'pokemontypes[]'),
          ),
      ],
      artworkUrl: sprite['artwork'] as String?,
      spriteUrl: sprite['sprite'] as String?,
    );
  }

  final int id;
  final String name;

  /// `pokemon_species_id`: número de la Pokédex nacional.
  final int speciesId;
  final bool isDefault;
  final int generationId;

  /// En el orden en que llegan (`order_by: {slot: asc}`).
  final List<PokemonTypeSlotDto> types;
  final String? artworkUrl;
  final String? spriteUrl;
}

class PokemonTypeSlotDto {
  const PokemonTypeSlotDto({
    required this.slot,
    required this.typeId,
    required this.typeName,
  });

  factory PokemonTypeSlotDto.fromJson(Map<String, dynamic> json) {
    final type = _read<Map<String, dynamic>>(json, 'type');
    return PokemonTypeSlotDto(
      slot: _read<int>(json, 'slot'),
      typeId: _read<int>(type, 'id'),
      typeName: _read<String>(type, 'name'),
    );
  }

  /// 1 = tipo primario, 2 = secundario.
  final int slot;
  final int typeId;
  final String typeName;
}

T _read<T>(Map<String, dynamic> json, String key) => _cast<T>(json[key], key);

T _cast<T>(Object? value, String field) {
  if (value is T) return value;
  throw FormatException(
    'Campo "$field": se esperaba $T y llegó ${value.runtimeType}',
  );
}
