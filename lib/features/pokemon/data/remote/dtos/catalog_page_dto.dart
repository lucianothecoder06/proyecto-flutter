/// DTOs de la consulta `CatalogPage` (ver `pokemon_queries.dart`).
///
/// Reflejan el JSON de PokeAPI tal cual llega, sin decidir nada de la app:
/// convertirlos a filas de Drift o a entidades es trabajo de los mappers.
/// Si falta un campo obligatorio o tiene otro tipo, `fromJson` lanza
/// [FormatException] y la fuente remota lo traduce a `ParsingFailure`.
library;

import 'json_read.dart';

/// Una página del catálogo más el total de Pokémon en PokeAPI.
class CatalogPageDto {
  const CatalogPageDto({required this.pokemon, required this.totalCount});

  /// Recibe el objeto `data` de la respuesta GraphQL.
  factory CatalogPageDto.fromJson(Map<String, dynamic> data) {
    final list = readField<List<dynamic>>(data, 'pokemon');
    final aggregate = readField<Map<String, dynamic>>(
      readField<Map<String, dynamic>>(data, 'pokemon_aggregate'),
      'aggregate',
    );
    return CatalogPageDto(
      pokemon: [
        for (final item in list)
          PokemonDto.fromJson(
            castField<Map<String, dynamic>>(item, 'pokemon[]'),
          ),
      ],
      totalCount: readField<int>(aggregate, 'count'),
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
    this.baseStatTotal,
  });

  factory PokemonDto.fromJson(Map<String, dynamic> json) {
    final species = readField<Map<String, dynamic>>(json, 'pokemonspecy');
    final types = readField<List<dynamic>>(json, 'pokemontypes');
    // `pokemonsprites` es una lista de 0 o 1 elementos; las URLs pueden ser
    // null en algunas formas alternativas (PS-08).
    final sprites = json['pokemonsprites'];
    final sprite = sprites is List && sprites.isNotEmpty
        ? castField<Map<String, dynamic>>(sprites.first, 'pokemonsprites[0]')
        : const <String, dynamic>{};

    return PokemonDto(
      id: readField<int>(json, 'id'),
      name: readField<String>(json, 'name'),
      speciesId: readField<int>(json, 'pokemon_species_id'),
      isDefault: readField<bool>(json, 'is_default'),
      generationId: readField<int>(species, 'generation_id'),
      types: [
        for (final item in types)
          PokemonTypeSlotDto.fromJson(
            castField<Map<String, dynamic>>(item, 'pokemontypes[]'),
          ),
      ],
      artworkUrl: sprite['artwork'] as String?,
      spriteUrl: sprite['sprite'] as String?,
      baseStatTotal: _baseStatTotal(json),
    );
  }

  /// `pokemonstats_aggregate.aggregate.sum.base_stat`. Es opcional: PokeAPI
  /// da `null` si un Pokémon no tiene estadísticas, y las respuestas
  /// guardadas antes de pedir el agregado no lo traen.
  static int? _baseStatTotal(Map<String, dynamic> json) {
    final aggregate = readOptional<Map<String, dynamic>>(
      json,
      'pokemonstats_aggregate',
    );
    final inner = aggregate == null
        ? null
        : readOptional<Map<String, dynamic>>(aggregate, 'aggregate');
    final sum = inner == null
        ? null
        : readOptional<Map<String, dynamic>>(inner, 'sum');
    return sum == null ? null : readOptional<int>(sum, 'base_stat');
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

  /// Suma de las seis estadísticas base (RF-FIL-03).
  final int? baseStatTotal;
}

class PokemonTypeSlotDto {
  const PokemonTypeSlotDto({
    required this.slot,
    required this.typeId,
    required this.typeName,
  });

  factory PokemonTypeSlotDto.fromJson(Map<String, dynamic> json) {
    final type = readField<Map<String, dynamic>>(json, 'type');
    return PokemonTypeSlotDto(
      slot: readField<int>(json, 'slot'),
      typeId: readField<int>(type, 'id'),
      typeName: readField<String>(type, 'name'),
    );
  }

  /// 1 = tipo primario, 2 = secundario.
  final int slot;
  final int typeId;
  final String typeName;
}
