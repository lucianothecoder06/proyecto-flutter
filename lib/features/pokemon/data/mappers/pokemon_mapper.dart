import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/pokemon.dart';
import '../../domain/entities/pokemon_type.dart';
import '../local/pokemon_dao.dart';
import '../remote/dtos/catalog_page_dto.dart';

/// Filas listas para guardar una página del catálogo en una transacción.
///
/// Los tipos van sin repetir: varios Pokémon de la página comparten tipo y
/// basta con un upsert por cada uno.
class CatalogPageRows {
  const CatalogPageRows({
    required this.pokemon,
    required this.types,
    required this.pokemonTypes,
  });

  final List<PokemonEntriesCompanion> pokemon;
  final List<TypeEntriesCompanion> types;
  final List<PokemonTypeEntriesCompanion> pokemonTypes;
}

/// Conversiones entre las tres representaciones de un Pokémon:
/// DTO de PokeAPI → filas de Drift → entidad del dominio.
///
/// Nunca se pasa de DTO a entidad directamente: la UI lee siempre de la base
/// (D6), así que todo dato remoto entra primero a Drift.
abstract final class PokemonMapper {
  /// DTO → filas de Drift para el upsert por id (RNF-RES-04).
  static CatalogPageRows toRows(List<PokemonDto> page) {
    final types = <int, TypeEntriesCompanion>{};
    final pokemonTypes = <PokemonTypeEntriesCompanion>[];

    for (final dto in page) {
      for (final t in dto.types) {
        types.putIfAbsent(
          t.typeId,
          () => TypeEntriesCompanion.insert(
            id: Value(t.typeId),
            name: t.typeName,
          ),
        );
        pokemonTypes.add(
          PokemonTypeEntriesCompanion.insert(
            pokemonId: dto.id,
            typeId: t.typeId,
            slot: t.slot,
          ),
        );
      }
    }

    return CatalogPageRows(
      pokemon: [for (final dto in page) toPokemonRow(dto)],
      types: types.values.toList(),
      pokemonTypes: pokemonTypes,
    );
  }

  static PokemonEntriesCompanion toPokemonRow(PokemonDto dto) =>
      PokemonEntriesCompanion.insert(
        id: Value(dto.id),
        name: dto.name,
        dexNumber: dto.speciesId,
        generationId: dto.generationId,
        isDefault: Value(dto.isDefault),
        artworkUrl: Value(dto.artworkUrl),
        spriteUrl: Value(dto.spriteUrl),
        // Si PokeAPI no da el total, se conserva el que ya hubiera.
        baseStatTotal: Value.absentIfNull(dto.baseStatTotal),
      );

  /// Filas de Drift → entidad del dominio. Los tipos ya vienen ordenados por
  /// `slot` desde [PokemonDao.watchCatalog].
  static Pokemon toEntity(CatalogEntry entry) {
    final row = entry.pokemon;
    return Pokemon(
      id: row.id,
      name: row.name,
      dexNumber: row.dexNumber,
      generationId: row.generationId,
      isDefault: row.isDefault,
      artworkUrl: row.artworkUrl,
      spriteUrl: row.spriteUrl,
      baseStatTotal: row.baseStatTotal,
      types: [for (final t in entry.types) toTypeEntity(t)],
    );
  }

  static PokemonType toTypeEntity(TypeRow row) =>
      PokemonType(id: row.id, name: row.name);
}
