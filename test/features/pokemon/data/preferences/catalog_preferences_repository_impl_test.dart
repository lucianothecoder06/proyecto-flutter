import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/preferences/catalog_preferences_repository_impl.dart';
import 'package:pokedex/features/pokemon/data/preferences/catalog_query_codec.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = CatalogPreferencesRepositoryImpl.key;

const _full = CatalogQuery(
  searchText: 'char',
  typeIds: {10, 3},
  generationId: 1,
  sortField: CatalogSortField.baseStatTotal,
  sortDirection: SortDirection.descending,
);

void main() {
  group('CatalogQueryCodec', () {
    test('ida y vuelta conserva todos los campos', () {
      expect(CatalogQueryCodec.decode(CatalogQueryCodec.encode(_full)), _full);
      expect(
        CatalogQueryCodec.decode(
          CatalogQueryCodec.encode(CatalogQuery.initial),
        ),
        CatalogQuery.initial,
      );
    });

    test('nulo, vacío, JSON roto o que no es objeto dan el inicial', () {
      for (final source in [null, '', '{roto', '[1, 2]', '"texto"', '42']) {
        expect(
          CatalogQueryCodec.decode(source),
          CatalogQuery.initial,
          reason: '$source',
        );
      }
    });

    test('valores desconocidos vuelven al defecto sin perder el resto', () {
      final query = CatalogQueryCodec.decode(
        '{"v": 99, "search": "pika", "types": [13, "fuego", -1, 2.5, null], '
        '"generation": "uno", "sort": "weight", "direction": "sideways"}',
      );

      expect(query.searchText, 'pika');
      expect(query.typeIds, {13});
      expect(query.generationId, isNull);
      expect(query.sortField, CatalogSortField.dexNumber);
      expect(query.sortDirection, SortDirection.ascending);
    });

    test('campos de otro tipo vuelven al defecto', () {
      final query = CatalogQueryCodec.decode(
        '{"search": 7, "types": "10", "generation": 0, "sort": 1}',
      );

      expect(query, CatalogQuery.initial);
    });

    test('lo decodificado es inmodificable', () {
      final query = CatalogQueryCodec.decode(CatalogQueryCodec.encode(_full));

      expect(() => query.typeIds.add(1), throwsUnsupportedError);
    });
  });

  group('CatalogPreferencesRepositoryImpl', () {
    test('sin nada guardado carga la consulta inicial', () async {
      SharedPreferences.setMockInitialValues({});
      final repository = CatalogPreferencesRepositoryImpl(
        SharedPreferences.getInstance(),
      );

      expect(await repository.loadCatalogQuery(), CatalogQuery.initial);
    });

    test('lo guardado se recupera en la sesión siguiente', () async {
      SharedPreferences.setMockInitialValues({});
      await CatalogPreferencesRepositoryImpl(SharedPreferences.getInstance())
          .saveCatalogQuery(_full);

      final stored = (await SharedPreferences.getInstance()).getString(_key);
      // Otra sesión: arranca con lo que quedó en disco.
      SharedPreferences.setMockInitialValues({_key: stored!});
      final next = CatalogPreferencesRepositoryImpl(
        SharedPreferences.getInstance(),
      );

      expect(await next.loadCatalogQuery(), _full);
    });

    test('un valor guardado con otro tipo carga la consulta inicial', () async {
      SharedPreferences.setMockInitialValues({_key: 42});
      final repository = CatalogPreferencesRepositoryImpl(
        SharedPreferences.getInstance(),
      );

      expect(await repository.loadCatalogQuery(), CatalogQuery.initial);
    });

    test('si no se pueden abrir las preferencias, carga el inicial', () async {
      final repository = CatalogPreferencesRepositoryImpl(
        Future.error(Exception('sin disco')),
      );

      expect(await repository.loadCatalogQuery(), CatalogQuery.initial);
    });

    test('un fallo al guardar termina con StorageFailure', () {
      final repository = CatalogPreferencesRepositoryImpl(
        Future.error(Exception('sin disco')),
      );

      expect(
        repository.saveCatalogQuery(_full),
        throwsA(isA<StorageFailure>()),
      );
    });
  });
}
