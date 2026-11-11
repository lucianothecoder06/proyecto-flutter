import 'dart:convert';

import '../../domain/entities/catalog_query.dart';

/// Serializa [CatalogQuery] a JSON para guardarla en las preferencias
/// (RF-FIL-04).
///
/// La lectura es tolerante campo por campo: un valor ausente, de otro tipo o
/// desconocido (por ejemplo un orden que agregue una versión futura) vuelve
/// a su valor por defecto sin descartar el resto. Un JSON ilegible da
/// [CatalogQuery.initial].
abstract final class CatalogQueryCodec {
  /// Versión del formato, por si algún día cambia de forma incompatible.
  static const version = 1;

  static String encode(CatalogQuery query) => jsonEncode({
    'v': version,
    'search': query.searchText,
    'types': (query.typeIds.toList()..sort()),
    'generation': query.generationId,
    'sort': query.sortField.name,
    'direction': query.sortDirection.name,
  });

  static CatalogQuery decode(String? source) {
    if (source == null || source.isEmpty) return CatalogQuery.initial;

    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException {
      return CatalogQuery.initial;
    }
    if (json is! Map<String, Object?>) return CatalogQuery.initial;

    const defaults = CatalogQuery.initial;
    final search = json['search'];
    final generation = json['generation'];
    return CatalogQuery(
      searchText: search is String ? search : defaults.searchText,
      typeIds: Set.unmodifiable(_ids(json['types'])),
      generationId: generation is int && generation > 0 ? generation : null,
      sortField: _byName(
        CatalogSortField.values,
        json['sort'],
        defaults.sortField,
      ),
      sortDirection: _byName(
        SortDirection.values,
        json['direction'],
        defaults.sortDirection,
      ),
    );
  }

  /// Ids positivos de la lista; lo demás se descarta.
  static Set<int> _ids(Object? value) => {
    if (value is List<Object?>)
      for (final id in value)
        if (id is int && id > 0) id,
  };

  static T _byName<T extends Enum>(List<T> values, Object? name, T fallback) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}
