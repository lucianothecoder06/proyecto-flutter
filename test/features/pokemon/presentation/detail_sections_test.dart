import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/favorites_providers.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/repositories/favorites_repository.dart';
import 'package:pokedex/features/pokemon/presentation/pages/pokemon_detail_page.dart';
import 'package:pokedex/features/pokemon/presentation/providers/share_provider.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/move_level_path.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/moves_section.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_sprite.dart';

import 'detail_and_favorites_pages_test.dart'
    show FakeDetailRepository, bulbasaur;

/// Favoritos en memoria que sí cambian al marcar, para ver la animación.
class ToggleFavorites implements FavoritesRepository {
  final _ids = <int>{};
  final _changes = StreamController<void>.broadcast();

  Stream<bool> _watch(int id) async* {
    yield _ids.contains(id);
    await for (final _ in _changes.stream) {
      yield _ids.contains(id);
    }
  }

  @override
  Stream<bool> watchIsFavorite(int pokemonId) => _watch(pokemonId);

  @override
  Future<bool> toggleFavorite(int pokemonId) async {
    final added = _ids.add(pokemonId);
    if (!added) _ids.remove(pokemonId);
    _changes.add(null);
    return added;
  }

  @override
  Stream<List<Pokemon>> watchFavorites() => const Stream.empty();

  @override
  Stream<Set<int>> watchFavoriteIds() => Stream.value(_ids);

  @override
  Future<void> addFavorite(int pokemonId) async {}

  @override
  Future<void> removeFavorite(int pokemonId) async {}
}

const _shinyArt = 'https://img/shiny/1.png';

PokemonDetail fullDetail({
  List<PokemonAbility> abilities = const [],
  List<PokemonMove> moves = const [],
}) => PokemonDetail(
  pokemon: const Pokemon(
    id: 1,
    name: 'bulbasaur',
    dexNumber: 1,
    generationId: 1,
    types: [
      PokemonType(id: 12, name: 'grass'),
      PokemonType(id: 4, name: 'poison'),
    ],
    artworkUrl: 'https://img/art/1.png',
    spriteUrl: 'https://img/sprite/1.png',
  ),
  height: 7,
  weight: 69,
  shinyArtworkUrl: _shinyArt,
  stats: const [
    PokemonStat(id: 1, name: 'hp', baseStat: 45, effort: 0),
    PokemonStat(id: 2, name: 'attack', baseStat: 49, effort: 0),
  ],
  abilities: abilities,
  moves: moves,
  eggGroups: const [
    EggGroup(id: 1, name: 'monster'),
    EggGroup(id: 7, name: 'plant'),
  ],
  fetchedAt: DateTime(2026, 11, 26),
);

PokemonMove move(String name, String method, int level) => PokemonMove(
  moveId: name.length,
  name: name,
  versionGroupId: 25,
  versionGroup: 'scarlet-violet',
  learnMethod: method,
  level: level,
);

void main() {
  late FakeDetailRepository repository;
  late List<String> shared;

  setUp(() {
    repository = FakeDetailRepository();
    shared = [];
  });
  tearDown(() => repository.close());

  Future<void> pumpDetail(
    WidgetTester tester,
    PokemonDetail detail, {
    FavoritesRepository? favorites,
  }) async {
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pokemonRepositoryProvider.overrideWithValue(repository),
          favoritesRepositoryProvider.overrideWithValue(
            favorites ?? ToggleFavorites(),
          ),
          shareTextProvider.overrideWithValue((text) async => shared.add(text)),
        ],
        child: const MaterialApp(home: PokemonDetailPage(pokemonId: 1)),
      ),
    );
    repository.detail.add(detail);
    await tester.pump();
  }

  Iterable<String?> spriteUrls(WidgetTester tester) => tester
      .widgetList<PokemonSprite>(find.byType(PokemonSprite))
      .map((s) => s.url);

  testWidgets('RF-DET-01: cabecera con artwork y el sprite de respaldo', (
    tester,
  ) async {
    await pumpDetail(tester, fullDetail());

    final header = tester.widget<PokemonSprite>(
      find.byType(PokemonSprite).first,
    );
    expect(header.url, 'https://img/art/1.png');
    expect(header.fallbackUrl, 'https://img/sprite/1.png');
    expect(find.text('#0001'), findsOneWidget);
    expect(find.text('Planta'), findsWidgets);
  });

  testWidgets(
    'RF-DET-02: cada estadística con valor y porcentaje, y el total',
    (tester) async {
      await pumpDetail(tester, fullDetail());

      expect(find.text('45'), findsOneWidget);
      expect(find.text('18 %'), findsOneWidget);
      expect(find.text('19 %'), findsOneWidget);
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('94'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Ataque 49, 19 % del máximo'),
        findsOneWidget,
      );
    },
  );

  testWidgets('RF-DET-03: «Oculta» y el efecto resumido a 160 caracteres', (
    tester,
  ) async {
    final longEffect = List.filled(40, 'efecto').join(' ');
    await pumpDetail(
      tester,
      fullDetail(
        abilities: [
          const PokemonAbility(
            id: 65,
            name: 'overgrow',
            spanishName: 'Espesura',
            slot: 1,
            isHidden: false,
            shortEffect: 'Potencia sus ataques de tipo Planta.',
            shortEffectLanguage: 'es',
          ),
          PokemonAbility(
            id: 34,
            name: 'chlorophyll',
            spanishName: 'Clorofila',
            slot: 3,
            isHidden: true,
            shortEffect: longEffect,
            shortEffectLanguage: 'en',
          ),
        ],
      ),
    );

    expect(find.text('Oculta'), findsOneWidget);
    expect(find.text('Potencia sus ataques de tipo Planta.'), findsOneWidget);
    final summary = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .firstWhere((t) => t.startsWith('efecto efecto'));
    expect(summary.length, inInclusiveRange(140, 160));
    expect(find.text('Descripción en inglés'), findsOneWidget);
  });

  testWidgets('RF-DET-05: filtro por método y orden por nombre', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      fullDetail(
        moves: [
          move('vine-whip', 'level-up', 9),
          move('tackle', 'level-up', 1),
          move('solar-beam', 'machine', 0),
        ],
      ),
    );

    List<String> listed() => tester
        .widgetList<MoveTile>(find.byType(MoveTile))
        .map((t) => t.move.name)
        .toList();

    expect(listed(), ['tackle', 'vine-whip', 'solar-beam']);
    expect(find.text('3 movimientos'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'MT'));
    await tester.pump();
    expect(listed(), ['solar-beam']);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Todos'));
    await tester.tap(find.text('Nombre'));
    await tester.pump();
    expect(listed(), ['solar-beam', 'tackle', 'vine-whip']);
  });

  testWidgets('RF-DET-05: la lista de movimientos es virtualizada', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      fullDetail(
        moves: [for (var i = 0; i < 500; i++) move('m$i', 'level-up', i)],
      ),
    );

    expect(find.byType(SliverPrototypeExtentList), findsOneWidget);
    expect(find.byType(MoveTile), findsWidgets);
    expect(
      tester.widgetList(find.byType(MoveTile)).length,
      lessThan(500),
      reason: 'solo se construyen las filas visibles',
    );
  });

  group('RF-DET-05: ruta por nivel y tarjetas de movimientos', () {
    PokemonMove battle(
      String name,
      int level, {
      String method = 'level-up',
      int? power,
      int? accuracy = 100,
    }) => PokemonMove(
      moveId: name.length,
      name: name,
      versionGroupId: 25,
      versionGroup: 'scarlet-violet',
      learnMethod: method,
      level: level,
      power: power,
      accuracy: accuracy,
      pp: 25,
      priority: 0,
      typeId: 12,
      damageClass: power == null ? 'status' : 'special',
      spanishName: name == 'vine-whip' ? 'Látigo Cepa' : null,
      flavorTextEs: 'Azota con lianas finas.',
    );

    final moves = [
      battle('tackle', 1, power: 40),
      battle('vine-whip', 9, power: 45),
      battle('solar-beam', 0, method: 'machine', power: 120),
    ];

    Map<String, bool> lockedByName(WidgetTester tester) => {
      for (final t in tester.widgetList<MoveTile>(find.byType(MoveTile)))
        t.move.name: isMoveLocked(t.move, t.trainerLevel),
    };

    testWidgets('empieza en nivel 1 y subirlo desbloquea movimientos', (
      tester,
    ) async {
      await pumpDetail(tester, fullDetail(moves: moves));

      expect(find.text('Nivel de tu Pokémon: 1'), findsOneWidget);
      expect(find.text('1 de 2 desbloqueados'), findsOneWidget);
      expect(find.text('Próximo: Látigo Cepa · ¡a 8 niveles!'), findsOneWidget);
      expect(lockedByName(tester), {
        'tackle': false,
        'vine-whip': true,
        // Las MT no dependen del nivel.
        'solar-beam': false,
      });

      await tester.drag(find.byType(Slider), const Offset(2000, 0));
      await tester.pumpAndSettle();

      expect(find.text('Nivel de tu Pokémon: 100'), findsOneWidget);
      expect(find.text('2 de 2 desbloqueados'), findsOneWidget);
      expect(find.text('¡Todos desbloqueados!'), findsOneWidget);
      expect(lockedByName(tester).values, everyElement(isFalse));
    });

    testWidgets('con el filtro MT no hay deslizador ni bloqueos', (
      tester,
    ) async {
      await pumpDetail(tester, fullDetail(moves: moves));
      await tester.tap(find.widgetWithText(ChoiceChip, 'MT'));
      await tester.pump();

      expect(find.byType(Slider), findsNothing);
      expect(lockedByName(tester), {'solar-beam': false});
    });

    testWidgets('la tarjeta muestra tipo, poder y precisión', (tester) async {
      await pumpDetail(tester, fullDetail(moves: moves));

      final tackle = find.widgetWithText(MoveTile, 'Tackle');
      expect(
        find.descendant(of: tackle, matching: find.text('Planta')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tackle, matching: find.text('Poder 40 · 100 %')),
        findsOneWidget,
      );
    });

    testWidgets('tocar una tarjeta abre la hoja con el detalle', (
      tester,
    ) async {
      await pumpDetail(tester, fullDetail(moves: moves));

      await tester.tap(find.widgetWithText(MoveTile, 'Látigo Cepa'));
      await tester.pumpAndSettle();

      final sheet = find.byType(MoveSheet);
      expect(sheet, findsOneWidget);
      for (final text in ['45', '100 %', '25', '0', 'Especial']) {
        expect(
          find.descendant(of: sheet, matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
      }
      expect(
        find.descendant(
          of: sheet,
          matching: find.text('Azota con lianas finas.'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('sin datos de batalla se ve como antes y la hoja lo dice', (
      tester,
    ) async {
      await pumpDetail(
        tester,
        fullDetail(moves: [move('tackle', 'level-up', 1)]),
      );

      expect(
        find.descendant(of: find.byType(MoveTile), matching: find.text('—')),
        findsOneWidget,
      );
      await tester.tap(find.byType(MoveTile));
      await tester.pumpAndSettle();
      expect(find.textContaining('Sin datos de batalla'), findsOneWidget);
    });

    testWidgets('RNF-ACC: con el texto al 200 % en un teléfono angosto no '
        'desborda', (tester) async {
      tester.view.physicalSize = const Size(320, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 2400),
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(
              body: ListView(
                children: [
                  MoveLevelPath(moves: moves, level: 1, onChanged: (_) {}),
                  for (final m in moves) MoveTile(move: m, trainerLevel: 1),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(MoveTile).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('RNF-ACC: el deslizador tiene área táctil de 48 dp', (
      tester,
    ) async {
      await pumpDetail(tester, fullDetail(moves: moves));
      expect(
        tester.getSize(find.byType(Slider)).height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getSize(find.byType(MoveTile).first).height,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('RNF-ACC: con «quitar animaciones» desbloquea sin animar', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpDetail(tester, fullDetail(moves: moves));

      await tester.drag(find.byType(Slider), const Offset(2000, 0));
      await tester.pump();
      expect(find.text('¡Todos desbloqueados!'), findsOneWidget);
      // Las animaciones propias de las tarjetas duran cero.
      for (final o in tester.widgetList<AnimatedOpacity>(
        find.descendant(
          of: find.byType(MoveTile),
          matching: find.byType(AnimatedOpacity),
        ),
      )) {
        expect(o.duration, Duration.zero);
      }
      for (final s in tester.widgetList<AnimatedSwitcher>(
        find.descendant(
          of: find.byType(MoveTile),
          matching: find.byType(AnimatedSwitcher),
        ),
      )) {
        expect(s.duration, Duration.zero);
      }
    });
  });

  testWidgets('RF-DET-07: altura, peso y grupos huevo en español', (
    tester,
  ) async {
    await pumpDetail(tester, fullDetail());

    expect(find.text('0,7 m'), findsOneWidget);
    expect(find.text('6,9 kg'), findsOneWidget);
    expect(find.text('Monstruo'), findsOneWidget);
    expect(find.text('Planta'), findsWidgets);
  });

  testWidgets('RF-DET-09: el interruptor shiny cambia la imagen', (
    tester,
  ) async {
    await pumpDetail(tester, fullDetail());

    expect(spriteUrls(tester).first, 'https://img/art/1.png');

    await tester.tap(find.byTooltip('Ver shiny'));
    await tester.pumpAndSettle();
    expect(spriteUrls(tester).first, _shinyArt);

    await tester.tap(find.byTooltip('Ver normal'));
    await tester.pumpAndSettle();
    expect(spriteUrls(tester).first, 'https://img/art/1.png');
  });

  testWidgets('RF-DET-09: sin imágenes shiny no hay interruptor', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      PokemonDetail(pokemon: bulbasaur, fetchedAt: DateTime(2026, 11, 26)),
    );

    expect(find.byTooltip('Ver shiny'), findsNothing);
  });

  testWidgets('RF-DET-10: favorito con animación al marcarlo', (tester) async {
    await pumpDetail(tester, fullDetail());

    await tester.tap(find.byTooltip('Agregar a favoritos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    final scale = tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byType(IconButton),
            matching: find.byType(ScaleTransition),
          ),
        )
        .scale
        .value;
    expect(scale, greaterThan(1), reason: 'la estrella da un salto');

    await tester.pumpAndSettle();
    expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);
  });

  testWidgets('RF-DET-10: compartir manda nombre, número, tipos y región', (
    tester,
  ) async {
    await pumpDetail(tester, fullDetail());

    await tester.tap(find.byTooltip('Compartir'));
    await tester.pump();

    expect(shared, hasLength(1));
    expect(shared.single, startsWith('Bulbasaur #0001 · Planta / Veneno'));
    expect(shared.single, contains('Total base: 94'));
    expect(shared.single, contains('Región: Kanto'));
  });

  testWidgets('RF-DET-10: región de origen y juegos', (tester) async {
    await pumpDetail(
      tester,
      fullDetail(moves: [move('tackle', 'level-up', 1)]),
    );

    expect(find.text('Debutó en Kanto · Generación I'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'Escarlata y Púrpura'), findsOneWidget);
  });
}
