import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';
import 'package:pokedex/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex/features/pokemon/presentation/pages/catalog_page.dart';

/// Repositorio falso: cada llamada a [watchCatalog] cuenta y devuelve un
/// stream que la prueba controla.
class FakePokemonRepository implements PokemonRepository {
  final controller = StreamController<List<Pokemon>>.broadcast();
  var watchCalls = 0;

  @override
  Stream<List<Pokemon>> watchCatalog() {
    watchCalls++;
    return controller.stream;
  }

  @override
  Future<Pokemon> getPokemon(int id) => throw UnimplementedError();

  @override
  Future<void> syncCatalog() => throw UnimplementedError();

  @override
  Future<bool> isServiceAvailable() async => true;
}

Pokemon pokemon(int dex, String name) => Pokemon(
  id: dex,
  name: name,
  dexNumber: dex,
  generationId: 1,
  types: const [PokemonType(id: 12, name: 'grass')],
);

void main() {
  late FakePokemonRepository repository;

  setUp(() => repository = FakePokemonRepository());
  tearDown(() => repository.controller.close());

  Future<void> pumpPage(WidgetTester tester) => tester.pumpWidget(
    ProviderScope(
      overrides: [pokemonRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(home: CatalogPage()),
    ),
  );

  testWidgets('muestra un indicador mientras carga', (tester) async {
    await pumpPage(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('muestra el estado vacío si no hay Pokémon', (tester) async {
    await pumpPage(tester);
    repository.controller.add([]);
    await tester.pump();

    expect(find.text('Aún no hay Pokémon'), findsOneWidget);
  });

  testWidgets('pinta el catálogo con ListView.builder', (tester) async {
    await pumpPage(tester);
    repository.controller.add([pokemon(1, 'bulbasaur'), pokemon(2, 'ivysaur')]);
    await tester.pump();

    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Bulbasaur'), findsOneWidget);
    expect(find.text('#0002'), findsOneWidget);
  });

  testWidgets('solo construye las filas visibles (RNF-REN-01)', (tester) async {
    await pumpPage(tester);
    repository.controller.add([
      for (var i = 1; i <= 1000; i++) pokemon(i, 'pokemon$i'),
    ]);
    await tester.pump();

    expect(find.text('Pokemon1'), findsOneWidget);
    expect(find.text('Pokemon1000'), findsNothing);
  });

  testWidgets('el error muestra un mensaje y «Reintentar» vuelve a pedir', (
    tester,
  ) async {
    await pumpPage(tester);
    repository.controller.addError(const NetworkFailure('timeout'));
    await tester.pump();

    expect(find.text('No se pudo cargar el catálogo'), findsOneWidget);
    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
    expect(repository.watchCalls, 1);

    await tester.tap(find.text('Reintentar'));
    await tester.pump();
    repository.controller.add([pokemon(1, 'bulbasaur')]);
    await tester.pump();

    expect(repository.watchCalls, 2);
    expect(find.text('Bulbasaur'), findsOneWidget);
  });
}
