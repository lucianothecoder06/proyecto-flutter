/// Criterio por el que se ordena el catálogo (RF-FIL-04).
enum CatalogSortField {
  /// Número de la Pokédex nacional; es el orden por defecto (OF-16).
  dexNumber,
  name,

  /// Suma de las estadísticas base.
  baseStatTotal,
}

enum SortDirection { ascending, descending }

/// Búsqueda, filtros y orden del catálogo, tal como los dejó el usuario
/// (RF-FIL-04). Se guarda entre sesiones para que al volver a abrir la app el
/// catálogo se vea igual.
///
/// Es un value object inmutable: para cambiarlo se usa [copyWith] y dos
/// consultas con los mismos valores son iguales (`==`), así Riverpod no
/// reconstruye nada si el usuario vuelve a elegir lo mismo.
///
/// Dart puro (RNF-MAN-02). Solo describe la consulta; cómo se traduce a SQL
/// es asunto de la capa de datos.
class CatalogQuery {
  /// Los tipos se guardan como ids de PokeAPI, que no cambian entre
  /// sincronizaciones; los nombres los pone la UI. No modifiques el conjunto
  /// que pasas: usa [copyWith], que hace una copia inmodificable.
  const CatalogQuery({
    this.searchText = '',
    this.typeIds = const {},
    this.generationId,
    this.sortField = CatalogSortField.dexNumber,
    this.sortDirection = SortDirection.ascending,
  });

  /// Sin búsqueda ni filtros, por número de Pokédex ascendente.
  static const initial = CatalogQuery();

  /// Texto tal como lo escribió el usuario; quien consulta decide si
  /// recortarlo o ignorar mayúsculas.
  final String searchText;

  /// Tipos seleccionados. Vacío significa «todos».
  final Set<int> typeIds;

  /// Generación seleccionada, o `null` para todas.
  final int? generationId;

  final CatalogSortField sortField;
  final SortDirection sortDirection;

  /// `true` si hay búsqueda o algún filtro activo (el orden no cuenta).
  bool get hasFilters =>
      searchText.trim().isNotEmpty ||
      typeIds.isNotEmpty ||
      generationId != null;

  /// Copia con los campos indicados. Para quitar la generación se pasa
  /// `generationId: null` de forma explícita.
  CatalogQuery copyWith({
    String? searchText,
    Set<int>? typeIds,
    Object? generationId = _unset,
    CatalogSortField? sortField,
    SortDirection? sortDirection,
  }) {
    return CatalogQuery(
      searchText: searchText ?? this.searchText,
      typeIds: typeIds == null ? this.typeIds : Set.unmodifiable(typeIds),
      generationId: identical(generationId, _unset)
          ? this.generationId
          : generationId as int?,
      sortField: sortField ?? this.sortField,
      sortDirection: sortDirection ?? this.sortDirection,
    );
  }

  /// Agrega [typeId] si no estaba seleccionado o lo quita si estaba.
  CatalogQuery toggleType(int typeId) => copyWith(
    typeIds: typeIds.contains(typeId)
        ? ({...typeIds}..remove(typeId))
        : {...typeIds, typeId},
  );

  @override
  bool operator ==(Object other) =>
      other is CatalogQuery &&
      other.searchText == searchText &&
      other.generationId == generationId &&
      other.sortField == sortField &&
      other.sortDirection == sortDirection &&
      other.typeIds.length == typeIds.length &&
      other.typeIds.containsAll(typeIds);

  @override
  int get hashCode => Object.hash(
    searchText,
    generationId,
    sortField,
    sortDirection,
    Object.hashAllUnordered(typeIds),
  );

  @override
  String toString() =>
      'CatalogQuery(search: "$searchText", types: $typeIds, '
      'generation: $generationId, sort: ${sortField.name} '
      '${sortDirection.name})';
}

const Object _unset = Object();
