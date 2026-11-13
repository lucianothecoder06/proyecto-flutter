import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/favorites_providers.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_completeness.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/sync_status.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';
import 'package:pokedex/features/pokemon/domain/repositories/favorites_repository.dart';
import 'package:pokedex/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex/features/pokemon/presentation/pages/favorites_page.dart';
import 'package:pokedex/features/pokemon/presentation/pages/pokemon_detail_page.dart';

/// Solo la ficha; el resto del contrato no lo usan estas pantallas.
class FakeDetailRepository implements PokemonRepository {
  final detail = StreamController<PokemonDetail?>.broadcast();

  @override
  Stream<PokemonDetail?> watchPokemonDetail(int id) => detail.stream;

  @override
  Future<Pokemon> getPokemon(int id) async =>
      throw NotFoundFailure('No existe el Pokémon $id');

  @override
  Stream<List<Pokemon>> watchCatalog() => throw UnimplementedError();

  @override
  Stream<List<Pokemon>> watchFilteredCatalog(CatalogQuery query) =>
      throw UnimplementedError();

  @override
  Stream<CatalogCompleteness> watchCatalogCompleteness() =>
      throw UnimplementedError();

  @override
  Stream<SyncStatus> watchSyncStatus() => throw UnimplementedError();

  @override
  Future<void> syncCatalog() => throw UnimplementedError();

  @override
  Future<void> refreshPokemonDetail(int id, {bool force = false}) =>
      throw UnimplementedError();

  @override
  Future<bool> isServiceAvailable() async => true;
}

class FakeFavorites implements FavoritesRepository {
  FakeFavorites([this.list = const []]);

  final List<Pokemon> list;

  @override
  Stream<List<Pokemon>> watchFavorites() => Stream.value(list);

  @override
  Stream<Set<int>> watchFavoriteIds() =>
      Stream.value({for (final p in list) p.id});

  @override
  Stream<bool> watchIsFavorite(int pokemonId) =>
      Stream.value(list.any((p) => p.id == pokemonId));

  @override
  Future<bool> toggleFavorite(int pokemonId) async => true;

  @override
  Future<void> addFavorite(int pokemonId) async {}

  @override
  Future<void> removeFavorite(int pokemonId) async {}
}

const bulbasaur = Pokemon(
  id: 1,
  name: 'bulbasaur',
  dexNumber: 1,
  generationId: 1,
  types: [
    PokemonType(id: 12, name: 'grass'),
    PokemonType(id: 4, name: 'poison'),
  ],
);

void main() {
  late FakeDetailRepository repository;

  setUp(() => repository = FakeDetailRepository());
  tearDown(() => repository.detail.close());

  Future<void> pumpDetail(WidgetTester tester) => tester.pumpWidget(
    ProviderScope(
      overrides: [
        pokemonRepositoryProvider.overrideWithValue(repository),
        favoritesRepositoryProvider.overrideWithValue(FakeFavorites()),
      ],
      child: const MaterialApp(home: PokemonDetailPage(pokemonId: 1)),
    ),
  );

  group('ficha (RF-DET)', () {
    testWidgets('con solo el catálogo pinta la cabecera y avisa la descarga', (
      tester,
    ) async {
      await pumpDetail(tester);
      repository.detail.add(const PokemonDetail(pokemon: bulbasaur));
      await tester.pump();

      expect(find.text('#0001'), findsOneWidget);
      expect(find.text('Planta'), findsOneWidget);
      expect(find.text('Veneno'), findsOneWidget);
      expect(find.text('Descargando la ficha completa…'), findsOneWidget);
    });

    testWidgets('con la ficha completa muestra datos, stats y habilidades', (
      tester,
    ) async {
      // Pantalla alta: la lista es perezosa y no construye lo que no se ve.
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpDetail(tester);
      repository.detail.add(
        PokemonDetail(
          pokemon: bulbasaur,
          height: 7,
          weight: 69,
          stats: const [
            PokemonStat(id: 1, name: 'hp', baseStat: 45, effort: 0),
            PokemonStat(id: 6, name: 'speed', baseStat: 45, effort: 0),
          ],
          abilities: const [
            PokemonAbility(
              id: 34,
              name: 'chlorophyll',
              spanishName: 'Clorofila',
              slot: 3,
              isHidden: true,
            ),
          ],
          fetchedAt: DateTime(2026, 11, 13),
        ),
      );
      await tester.pump();

      expect(find.text('0,7 m'), findsOneWidget);
      expect(find.text('6,9 kg'), findsOneWidget);
      expect(find.text('Estadísticas base'), findsOneWidget);
      expect(find.text('PS'), findsOneWidget);
      expect(find.text('Velocidad'), findsOneWidget);
      expect(find.text('Clorofila'), findsOneWidget);
      expect(find.text('Oculta'), findsOneWidget);
    });

    testWidgets('si falla sin ficha guardada ofrece reintentar', (
      tester,
    ) async {
      await pumpDetail(tester);
      repository.detail.addError(const NetworkFailure('sin conexión'));
      await tester.pump();

      expect(find.text('No se pudo cargar la ficha'), findsOneWidget);
      expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });
  });

  group('favoritos (RF-FAV-04)', () {
    Future<void> pumpFavorites(WidgetTester tester, List<Pokemon> list) =>
        tester.pumpWidget(
          ProviderScope(
            overrides: [
              // El icono de conexión de la AppBar lee la sincronización.
              pokemonRepositoryProvider.overrideWithValue(repository),
              favoritesRepositoryProvider.overrideWithValue(
                FakeFavorites(list),
              ),
            ],
            child: const MaterialApp(home: FavoritesPage()),
          ),
        );

    testWidgets('sin favoritos explica cómo agregarlos', (tester) async {
      await pumpFavorites(tester, const []);
      await tester.pump();

      expect(find.text('Aún no tienes favoritos'), findsOneWidget);
    });

    testWidgets('lista los favoritos con la estrella llena', (tester) async {
      await pumpFavorites(tester, const [bulbasaur]);
      await tester.pump();

      expect(find.text('Bulbasaur'), findsOneWidget);
      expect(find.byTooltip('Quitar Bulbasaur de favoritos'), findsOneWidget);
    });
  });
}
