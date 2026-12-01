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
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_sprite.dart';

/// Solo la ficha; el resto del contrato no lo usan estas pantallas.
class FakeDetailRepository implements PokemonRepository {
  final _details = <int, StreamController<PokemonDetail?>>{};

  /// Canal de la ficha de [id]: cada Pokémon (o variante) tiene el suyo.
  StreamController<PokemonDetail?> controllerFor(int id) =>
      _details.putIfAbsent(id, () => StreamController.broadcast());

  /// Atajo para la ficha del Pokémon 1, que es la de estas pruebas.
  StreamController<PokemonDetail?> get detail => controllerFor(1);

  Future<void> close() => Future.wait(_details.values.map((c) => c.close()));

  @override
  Stream<PokemonDetail?> watchPokemonDetail(int id) => controllerFor(id).stream;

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

  /// La descarga de la ficha que abre la pantalla; queda en curso salvo que
  /// la prueba la termine.
  final download = Completer<void>();

  @override
  Future<void> refreshPokemonDetail(int id, {bool force = false}) =>
      download.future;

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
  tearDown(() => repository.close());

  Future<void> pumpDetail(WidgetTester tester, {double textScale = 1}) =>
      tester.pumpWidget(
        ProviderScope(
          overrides: [
            pokemonRepositoryProvider.overrideWithValue(repository),
            favoritesRepositoryProvider.overrideWithValue(FakeFavorites()),
          ],
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: const PokemonDetailPage(pokemonId: 1),
          ),
        ),
      );

  /// Pantalla alta: la lista es perezosa y no construye lo que no se ve.
  void tallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Pokemon form(int id, String name) => Pokemon(
    id: id,
    name: name,
    dexNumber: 6,
    generationId: 1,
    types: const [PokemonType(id: 10, name: 'fire')],
  );

  PokemonMove move(String name, int versionGroupId, String versionGroup) =>
      PokemonMove(
        moveId: name.length,
        name: name,
        versionGroupId: versionGroupId,
        versionGroup: versionGroup,
        learnMethod: 'level-up',
        level: 1,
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

    for (final scale in [1.0, 2.0]) {
      testWidgets('variantes de nombre largo sin desbordar (letra x$scale)', (
        tester,
      ) async {
        tallScreen(tester);
        await pumpDetail(tester, textScale: scale);
        repository.detail.add(
          PokemonDetail(
            pokemon: form(6, 'charizard'),
            stats: const [
              PokemonStat(id: 2, name: 'defense', baseStat: 109, effort: 0),
            ],
            varieties: [
              form(6, 'charizard'),
              form(10034, 'charizard-mega-x'),
              form(10035, 'charizard-mega-y'),
              form(10196, 'charizard-gmax'),
            ],
            fetchedAt: DateTime(2026, 11, 16),
          ),
        );
        await tester.pump();

        // Un desborde haría fallar la prueba con su excepción.
        expect(find.text('Variantes'), findsOneWidget);
        expect(find.text('Charizard-mega-x'), findsOneWidget);
      });
    }

    testWidgets('los movimientos abren en el juego más reciente', (
      tester,
    ) async {
      tallScreen(tester);
      await pumpDetail(tester);
      repository.detail.add(
        PokemonDetail(
          pokemon: bulbasaur,
          moves: [
            move('tackle', 29, 'blue-japan'),
            move('vine-whip', 25, 'scarlet-violet'),
            move('growl', 1, 'red-blue'),
          ],
          fetchedAt: DateTime(2026, 11, 16),
        ),
      );
      await tester.pump();

      // Por id, «Blue japan» (29) salía primero aunque es de 1996. El nombre
      // del juego sale también en «Regiones y juegos»; aquí cuenta el del
      // selector de versión.
      expect(
        find.descendant(
          of: find.byType(DropdownButtonFormField<int>),
          matching: find.text('Escarlata y Púrpura'),
        ),
        findsOneWidget,
      );
      expect(find.text('Vine whip'), findsOneWidget);
      expect(find.text('Tackle'), findsNothing);
    });

    testWidgets('las condiciones de evolución por lugar salen una vez', (
      tester,
    ) async {
      tallScreen(tester);
      await pumpDetail(tester);
      repository.detail.add(
        PokemonDetail(
          pokemon: bulbasaur,
          evolutionChain: const EvolutionChain(
            id: 67,
            species: [
              EvolutionSpecies(speciesId: 1, name: 'bulbasaur'),
              EvolutionSpecies(
                speciesId: 470,
                name: 'leafeon',
                evolvesFromSpeciesId: 1,
                conditions: [
                  EvolutionCondition(
                    trigger: 'level-up',
                    location: 'eterna-forest',
                  ),
                  EvolutionCondition(
                    trigger: 'level-up',
                    location: 'pinwheel-forest',
                  ),
                  EvolutionCondition(trigger: 'use-item', item: 'leaf-stone'),
                ],
              ),
            ],
          ),
          fetchedAt: DateTime(2026, 11, 16),
        ),
      );
      await tester.pump();

      expect(
        find.text('Subir nivel · en un lugar concreto o Piedra Hoja'),
        findsOneWidget,
      );
    });

    testWidgets('sin evoluciones muestra «No evoluciona»', (tester) async {
      tallScreen(tester);
      await pumpDetail(tester);
      repository.detail.add(
        PokemonDetail(pokemon: bulbasaur, fetchedAt: DateTime(2026, 11, 13)),
      );
      await tester.pump();

      expect(find.text('Evolución'), findsOneWidget);
      expect(find.text('No evoluciona'), findsOneWidget);
    });

    testWidgets('elegir una variante cambia la ficha en la misma pantalla', (
      tester,
    ) async {
      tallScreen(tester);
      await pumpDetail(tester);
      const mega = Pokemon(
        id: 10033,
        name: 'venusaur-mega',
        dexNumber: 3,
        generationId: 1,
        types: [PokemonType(id: 10, name: 'fire')],
      );
      repository.detail.add(
        PokemonDetail(
          pokemon: bulbasaur,
          fetchedAt: DateTime(2026, 11, 13),
          varieties: const [bulbasaur, mega],
        ),
      );
      await tester.pump();
      expect(find.text('#0001'), findsOneWidget);

      await tester.tap(find.text('Venusaur-mega'));
      await tester.pump(); // la nueva variante empieza a escucharse
      repository
          .controllerFor(10033)
          .add(PokemonDetail(pokemon: mega, fetchedAt: DateTime(2026, 11, 13)));
      await tester.pump();

      expect(find.text('#0003'), findsOneWidget);
      expect(find.text('#0001'), findsNothing);
    });

    testWidgets('las formas se listan con su nombre', (tester) async {
      tallScreen(tester);
      await pumpDetail(tester);
      repository.detail.add(
        PokemonDetail(
          pokemon: bulbasaur,
          fetchedAt: DateTime(2026, 11, 13),
          forms: const [
            PokemonForm(
              id: 1,
              name: 'bulbasaur',
              isDefault: true,
              isMega: false,
              isBattleOnly: false,
            ),
            PokemonForm(
              id: 2,
              name: 'bulbasaur-b',
              formName: 'b',
              isDefault: false,
              isMega: false,
              isBattleOnly: false,
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('Formas'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
    });

    testWidgets(
      'elegir una forma cambia la imagen de la cabecera (RF-DET-08)',
      (tester) async {
        tallScreen(tester);
        await pumpDetail(tester);
        const formUrl = 'https://example.com/201-b.png';
        repository.detail.add(
          PokemonDetail(
            pokemon: bulbasaur,
            fetchedAt: DateTime(2026, 11, 13),
            forms: const [
              PokemonForm(
                id: 1,
                name: 'bulbasaur',
                isDefault: true,
                isMega: false,
                isBattleOnly: false,
              ),
              PokemonForm(
                id: 10001,
                name: 'bulbasaur-b',
                formName: 'b',
                isDefault: false,
                isMega: false,
                isBattleOnly: false,
                spriteUrl: formUrl,
              ),
            ],
          ),
        );
        await tester.pump();

        // La cabecera es el sprite de 200; los chips usan uno de 28.
        Finder header() =>
            find.byWidgetPredicate((w) => w is PokemonSprite && w.size == 200);
        expect(tester.widget<PokemonSprite>(header()).url, isNull);

        await tester.ensureVisible(find.text('B'));
        await tester.tap(find.text('B'));
        await tester.pump();

        expect(tester.widget<PokemonSprite>(header()).url, formUrl);
      },
    );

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
    Future<void> pumpFavorites(
      WidgetTester tester,
      List<Pokemon> list,
    ) => tester.pumpWidget(
      ProviderScope(
        overrides: [
          // El icono de conexión de la AppBar lee la sincronización.
          pokemonRepositoryProvider.overrideWithValue(repository),
          favoritesRepositoryProvider.overrideWithValue(FakeFavorites(list)),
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
