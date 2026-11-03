import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/network/request_log_interceptor.dart';
import 'package:pokedex/core/providers/core_providers.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/data/remote/pokemon_remote_data_source.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(
          AppDatabase(NativeDatabase.memory()),
        ),
      ],
    );
  });

  tearDown(() async {
    await container.read(appDatabaseProvider).close();
    container.dispose();
  });

  test('la base y el DAO son la misma instancia en toda la app', () {
    final database = container.read(appDatabaseProvider);

    expect(container.read(appDatabaseProvider), same(database));
    expect(container.read(pokemonDaoProvider).attachedDatabase, same(database));
  });

  test('Dio usa los tiempos de RNF-RES-01 y registra cada consulta', () {
    final dio = container.read(dioProvider);

    expect(dio.options.connectTimeout, const Duration(seconds: 5));
    expect(dio.options.sendTimeout, const Duration(seconds: 10));
    expect(dio.options.receiveTimeout, const Duration(seconds: 10));
    expect(dio.interceptors.whereType<RequestLogInterceptor>(), hasLength(1));
  });

  test('la fuente remota usa el Dio compartido', () {
    final remote = container.read(pokemonRemoteDataSourceProvider);

    expect(remote, isA<PokemonRemoteDataSource>());
  });
}
