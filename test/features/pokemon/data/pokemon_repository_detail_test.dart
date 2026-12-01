import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/pokemon_repository_impl.dart';
import 'package:pokedex/features/pokemon/data/remote/dtos/pokemon_detail_dto.dart';
import 'package:pokedex/features/pokemon/data/sync/sync_coordinator.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';

import 'remote/pokemon_detail_dto_test.dart'
    show loadDetailFixture, loadMoveDetailsFixture;
import 'sync/sync_coordinator_test.dart' show FakeRemote;

/// Ficha bajo demanda (RF-DET): base en memoria y PokeAPI falsa que responde
/// con las fixtures reales de Eevee (133) y Tauros (128).
void main() {
  late AppDatabase db;
  late FakeRemote remote;
  late PokemonRepositoryImpl repository;
  late DateTime now;

  final fixtures = <int, PokemonDetailDto>{
    133: loadDetailFixture('pokemon_detail_eevee'),
    128: loadDetailFixture('pokemon_detail_tauros'),
  };

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 11, 8, 12);
    remote = FakeRemote(150)
      ..detailFor = (id) =>
          fixtures[id] ?? (throw NotFoundFailure('PokeAPI no tiene $id'));
    repository = PokemonRepositoryImpl(
      dao: db.pokemonDao,
      detailDao: db.pokemonDetailDao,
      remote: remote,
      sync: SyncCoordinator(database: db, remote: remote),
      now: () => now,
    );
  });

  tearDown(() => db.close());

  /// Primera emisión que cumple [test].
  Future<PokemonDetail?> firstWhere(
    int id,
    bool Function(PokemonDetail? d) test,
  ) => repository.watchPokemonDetail(id).firstWhere(test);

  bool downloaded(PokemonDetail? d) => d?.isDownloaded ?? false;

  /// Escucha la ficha con la descarga frenada en [FakeRemote.gate]: espera la
  /// primera emisión de la base, suelta la descarga y espera la ficha
  /// completa. Devuelve todas las emisiones en orden.
  Future<List<PokemonDetail?>> openHoldingDownload(int id) async {
    remote.gate = Completer<void>();
    final emissions = <PokemonDetail?>[];
    final done = Completer<void>();
    final sub = repository.watchPokemonDetail(id).listen((d) {
      emissions.add(d);
      if (emissions.length == 1) remote.gate!.complete();
      if (downloaded(d) && !done.isCompleted) done.complete();
    });
    await done.future;
    await sub.cancel();
    return emissions;
  }

  test('al abrir una ficha que no está, la descarga y la emite', () async {
    final emissions = await openHoldingDownload(133);

    // Primero nada (no estaba ni en el catálogo), luego la ficha completa.
    expect(emissions.first, isNull);
    final eevee = emissions.last!;
    expect(eevee.isDownloaded, isTrue);
    expect(eevee.pokemon.name, 'eevee');
    expect(eevee.stats, hasLength(6));
    expect(eevee.evolutionChain!.evolutionsOf(133), hasLength(8));
    expect(remote.detailRequests, [133]);
  });

  test(
    'con el Pokémon en el catálogo, emite primero solo la cabecera',
    () async {
      await repository.syncCatalog();

      final emissions = await openHoldingDownload(128);

      expect(emissions.first!.isDownloaded, isFalse);
      expect(emissions.first!.pokemon.name, 'pokemon-128');
      expect(emissions.first!.moves, isEmpty);
      expect(emissions.last!.isDownloaded, isTrue);
      // La descarga reemplaza los datos del catálogo por los reales.
      expect(emissions.last!.pokemon.name, 'tauros');
    },
  );

  test('la descarga trae los datos de batalla de los movimientos', () async {
    remote.moveDetails = loadMoveDetailsFixture('move_details_eevee');
    final detail = await firstWhere(133, downloaded);
    final tackle = detail!.moves.firstWhere((m) => m.name == 'tackle');
    expect(tackle.power, 40);
    expect(tackle.spanishName, 'Placaje');
  });

  test(
    'si fallan los datos de batalla, la ficha se guarda sin ellos',
    () async {
      remote.moveDetailsError = const NetworkFailure('sin red');
      final detail = await firstWhere(133, downloaded);
      expect(detail!.moves, isNotEmpty);
      expect(detail.moves.every((m) => !m.hasBattleData), isTrue);
    },
  );

  test('una ficha reciente no se vuelve a descargar', () async {
    await firstWhere(133, downloaded);
    now = now.add(const Duration(days: 6));

    final again = await firstWhere(133, downloaded);
    await pumpEventQueue();

    expect(again!.pokemon.name, 'eevee');
    expect(remote.detailRequests, [133]);
  });

  test('una ficha vieja se vuelve a descargar al abrirla', () async {
    await firstWhere(133, downloaded);
    now = now.add(const Duration(days: 8));

    final refreshed = await firstWhere(
      133,
      (d) => d?.fetchedAt == DateTime(2026, 11, 16, 12),
    );

    expect(refreshed!.isDownloaded, isTrue);
    expect(remote.detailRequests, [133, 133]);
  });

  test('sin red y sin ficha guardada, el stream emite NetworkFailure', () {
    remote.detailFor = (_) => throw const NetworkFailure('sin conexión');

    expect(
      repository.watchPokemonDetail(133),
      emitsThrough(emitsError(isA<NetworkFailure>())),
    );
  });

  test('sin red con una ficha vieja, la sigue mostrando sin error', () async {
    await firstWhere(133, downloaded);
    now = now.add(const Duration(days: 30));
    remote.detailFor = (_) => throw const NetworkFailure('sin conexión');

    final errors = <Object>[];
    final emissions = <PokemonDetail?>[];
    final sub = repository
        .watchPokemonDetail(133)
        .listen(emissions.add, onError: errors.add);
    // Se espera a que falle la descarga y a que el repositorio decida si
    // emite el error (lee la base antes de hacerlo).
    while (remote.detailRequests.length < 2) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sub.cancel();

    expect(errors, isEmpty);
    expect(emissions.last!.isDownloaded, isTrue);
    expect(remote.detailRequests, [133, 133]);
  });

  test('un id que PokeAPI no tiene emite NotFoundFailure', () {
    expect(
      repository.watchPokemonDetail(99999),
      emitsThrough(emitsError(isA<NotFoundFailure>())),
    );
  });

  test('refreshPokemonDetail con force descarga aunque sea reciente', () async {
    await repository.refreshPokemonDetail(128);
    await repository.refreshPokemonDetail(128);
    expect(remote.detailRequests, [128]);

    await repository.refreshPokemonDetail(128, force: true);
    expect(remote.detailRequests, [128, 128]);
  });

  test('dos aperturas a la vez hacen una sola descarga', () async {
    remote.gate = Completer<void>();

    final first = repository.refreshPokemonDetail(133);
    final second = repository.refreshPokemonDetail(133);
    remote.gate!.complete();
    await Future.wait([first, second]);

    expect(remote.detailRequests, [133]);
  });

  test('si falla el guardado llega StorageFailure y no queda nada', () async {
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await db.customStatement('DROP TABLE pokemon_ability');

    await expectLater(
      repository.refreshPokemonDetail(133),
      throwsA(isA<StorageFailure>()),
    );
    expect(await db.pokemonDetailDao.detailFetchedAt(133), isNull);
    expect(await db.select(db.pokemonStatEntries).get(), isEmpty);
  });

  test('un fallo de red en refresh llega como Failure del dominio', () {
    remote.detailFor = (_) => throw const ServerFailure('HTTP 503');

    expect(repository.refreshPokemonDetail(133), throwsA(isA<ServerFailure>()));
  });
}
