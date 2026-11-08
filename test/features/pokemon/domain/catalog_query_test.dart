import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';

void main() {
  test('por defecto no filtra y ordena por número ascendente', () {
    const query = CatalogQuery.initial;

    expect(query.searchText, isEmpty);
    expect(query.typeIds, isEmpty);
    expect(query.generationId, isNull);
    expect(query.sortField, CatalogSortField.dexNumber);
    expect(query.sortDirection, SortDirection.ascending);
    expect(query.hasFilters, isFalse);
  });

  test('dos consultas con los mismos valores son iguales', () {
    const a = CatalogQuery(searchText: 'pika', typeIds: {10, 3});
    const b = CatalogQuery(searchText: 'pika', typeIds: {3, 10});

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(b.copyWith(sortDirection: SortDirection.descending)));
  });

  test('copyWith conserva lo no indicado y permite quitar la generación', () {
    final query = CatalogQuery.initial.copyWith(
      generationId: 3,
      sortField: CatalogSortField.name,
    );

    expect(query.generationId, 3);
    expect(query.sortField, CatalogSortField.name);
    expect(query.copyWith(searchText: 'a').generationId, 3);
    expect(query.copyWith(generationId: null).generationId, isNull);
  });

  test('toggleType agrega y quita un tipo', () {
    final withFire = CatalogQuery.initial.toggleType(10);
    expect(withFire.typeIds, {10});
    expect(withFire.hasFilters, isTrue);

    expect(withFire.toggleType(10).typeIds, isEmpty);
  });

  test('copyWith deja los tipos inmodificables', () {
    final query = CatalogQuery.initial.copyWith(typeIds: {1});

    expect(() => query.typeIds.add(2), throwsUnsupportedError);
  });

  test('un texto de solo espacios no cuenta como filtro', () {
    expect(const CatalogQuery(searchText: '   ').hasFilters, isFalse);
  });
}
