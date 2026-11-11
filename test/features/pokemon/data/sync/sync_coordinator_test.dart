import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/remote/dtos/catalog_page_dto.dart';
import 'package:pokedex/features/pokemon/data/remote/pokemon_remote_data_source.dart';
import 'package:pokedex/features/pokemon/data/sync/sync_coordinator.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';

/// PokeAPI falsa con [total] Pokémon. Cada uno tiene tipo `normal`, salvo
/// que [typesFor] diga otra cosa.
class FakeRemote implements PokemonRemoteDataSource {
  FakeRemote(this.total);

  int total;
  final requests = <int>[];

  /// Si devuelve un Failure para un offset, esa página falla.
  Failure? Function(int offset)? failAt;

  /// Si se completa desde fuera, las peticiones esperan a este Completer.
  Completer<void>? gate;

  List<PokemonTypeSlotDto> Function(int id) typesFor = (_) => const [
    PokemonTypeSlotDto(slot: 1, typeId: 1, typeName: 'normal'),
  ];

  @override
  Future<CatalogPageDto> fetchCatalogPage({
    required int limit,
    required int offset,
  }) async {
    requests.add(offset);
    await gate?.future;
    final failure = failAt?.call(offset);
    if (failure != null) throw failure;

    final end = (offset + limit).clamp(0, total);
    return CatalogPageDto(
      totalCount: total,
      pokemon: [
        for (var id = offset + 1; id <= end; id++)
          PokemonDto(
            id: id,
            name: 'pokemon-$id',
            speciesId: id,
            isDefault: true,
            generationId: 1,
            types: typesFor(id),
          ),
      ],
    );
  }

  @override
  Future<bool> checkHealth() async => true;

  @override
  String get endpoint => 'fake';
}

void main() {
  late AppDatabase db;
  late FakeRemote remote;
  late SyncCoordinator sync;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    remote = FakeRemote(250);
    sync = SyncCoordinator(database: db, remote: remote);
  });

  tearDown(() => db.close());

  Future<int> count(TableInfo<Table, Object?> table) async {
    final c = countAll();
    final row = await (db.selectOnly(table)..addColumns([c])).getSingle();
    return row.read(c)!;
  }

  Future<SyncMetadataRow> metadata() =>
      db.select(db.syncMetadataEntries).getSingle();

  test('descarga todas las páginas de 100 y marca el final', () async {
    await sync.syncCatalog();

    expect(remote.requests, [0, 100, 200]);
    expect(await count(db.pokemonEntries), 250);
    expect(await count(db.pokemonTypeEntries), 250);
    expect(await count(db.typeEntries), 1);

    final meta = await metadata();
    expect(meta.resource, SyncCoordinator.catalogResource);
    expect(meta.cursorOffset, 250);
    expect(meta.totalCount, 250);
    expect(meta.startedAt, isNotNull);
    expect(meta.completedAt, isNotNull);
  });

  test('sincronizar 3 veces no duplica filas (upsert por id)', () async {
    await sync.syncCatalog();
    await sync.syncCatalog();
    await sync.syncCatalog();

    expect(await count(db.pokemonEntries), 250);
    expect(await count(db.pokemonTypeEntries), 250);
    // Cada sincronización completa vuelve a empezar desde 0.
    expect(remote.requests, [0, 100, 200, 0, 100, 200, 0, 100, 200]);
  });

  test('una página que falla no deja nada a medias', () async {
    remote.failAt = (offset) =>
        offset == 200 ? const NetworkFailure('sin conexión') : null;

    await expectLater(sync.syncCatalog(), throwsA(isA<NetworkFailure>()));

    // Las dos primeras páginas quedaron completas y el cursor apunta a la 3.
    expect(await count(db.pokemonEntries), 200);
    final meta = await metadata();
    expect(meta.cursorOffset, 200);
    expect(meta.completedAt, isNull);
    expect(sync.isSyncing, isFalse);
  });

  test(
    'tras un corte, la siguiente sincronización sigue desde el cursor',
    () async {
      remote.failAt = (offset) =>
          offset == 200 ? const NetworkFailure('sin conexión') : null;
      await expectLater(sync.syncCatalog(), throwsA(isA<Failure>()));

      remote
        ..failAt = null
        ..requests.clear();
      await sync.syncCatalog();

      expect(remote.requests, [200]);
      expect(await count(db.pokemonEntries), 250);
      expect((await metadata()).completedAt, isNotNull);
    },
  );

  group('reanudar desde cursor_offset (PS-07)', () {
    Failure? Function(int) cut(int at) =>
        (offset) => offset == at ? const NetworkFailure('corte') : null;

    test('tras cerrar y reabrir la app, sigue desde el cursor', () async {
      remote.failAt = cut(100);
      await expectLater(sync.syncCatalog(), throwsA(isA<NetworkFailure>()));

      // «Reiniciar la app»: otra instancia del coordinador, misma base.
      final afterRestart = SyncCoordinator(database: db, remote: remote);
      remote
        ..failAt = null
        ..requests.clear();
      await afterRestart.syncCatalog();

      expect(remote.requests, [100, 200]);
      expect(await count(db.pokemonEntries), 250);
    });

    test('al reanudar conserva el startedAt original', () async {
      remote.failAt = cut(200);
      await expectLater(sync.syncCatalog(), throwsA(isA<Failure>()));
      final before = await metadata();

      remote.failAt = null;
      await sync.syncCatalog();
      final after = await metadata();

      expect(after.startedAt, before.startedAt);
      expect(after.completedAt, isNotNull);
    });

    test('varios cortes seguidos no repiten páginas ya guardadas', () async {
      for (final at in [100, 200]) {
        remote.failAt = cut(at);
        await expectLater(sync.syncCatalog(), throwsA(isA<Failure>()));
      }
      remote.failAt = null;
      await sync.syncCatalog();

      // 0 ok, 100 falla · 100 ok, 200 falla · 200 ok.
      expect(remote.requests, [0, 100, 100, 200, 200]);
      expect(await count(db.pokemonEntries), 250);
    });

    test('corte después de la última página: solo marca el final', () async {
      await db
          .into(db.syncMetadataEntries)
          .insert(
            SyncMetadataEntriesCompanion.insert(
              resource: SyncCoordinator.catalogResource,
              cursorOffset: const Value(250),
              totalCount: const Value(250),
              startedAt: Value(DateTime(2026, 11, 1)),
            ),
          );

      await sync.syncCatalog();

      expect(remote.requests, isEmpty);
      expect((await metadata()).completedAt, isNotNull);
    });

    test('una pasada completa empieza de 0 con startedAt nuevo', () async {
      await sync.syncCatalog();
      final first = await metadata();

      remote.requests.clear();
      await sync.syncCatalog();
      final second = await metadata();

      expect(remote.requests.first, 0);
      expect(second.startedAt!.isBefore(first.startedAt!), isFalse);
      expect(second.completedAt, isNotNull);
    });
  });

  test('una pasada nueva cortada conserva la fecha de la anterior', () async {
    await sync.syncCatalog();
    final completed = (await metadata()).completedAt;
    // Drift guarda segundos: la segunda pasada debe empezar en otro segundo.
    await Future<void>.delayed(const Duration(milliseconds: 1100));

    remote
      ..failAt = ((offset) => offset == 100 ? const NetworkFailure('x') : null)
      ..requests.clear();
    await expectLater(sync.syncCatalog(), throwsA(isA<NetworkFailure>()));
    final meta = await metadata();

    expect(meta.completedAt, completed);
    expect(meta.startedAt!.isAfter(meta.completedAt!), isTrue);

    // Al volver la red, retoma la pasada cortada en vez de empezar de 0.
    remote
      ..failAt = null
      ..requests.clear();
    await sync.syncCatalog();
    expect(remote.requests, [100, 200]);
  });

  test('si cambian los tipos de un Pokémon, no quedan slots viejos', () async {
    remote.typesFor = (_) => const [
      PokemonTypeSlotDto(slot: 1, typeId: 12, typeName: 'grass'),
      PokemonTypeSlotDto(slot: 2, typeId: 4, typeName: 'poison'),
    ];
    await sync.syncCatalog();
    expect(await count(db.pokemonTypeEntries), 500);

    remote.typesFor = (_) => const [
      PokemonTypeSlotDto(slot: 1, typeId: 12, typeName: 'grass'),
    ];
    await sync.syncCatalog();

    expect(await count(db.pokemonTypeEntries), 250);
  });

  test('un error de Drift llega como StorageFailure', () async {
    // Sin la tabla pokemon_type, guardar la primera página falla en SQLite.
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await db.customStatement('DROP TABLE pokemon_type');

    await expectLater(sync.syncCatalog(), throwsA(isA<StorageFailure>()));
    expect(await count(db.pokemonEntries), 0);
  });

  group('single-flight (RNF-RES-03)', () {
    test('una segunda llamada recibe el mismo Future', () async {
      remote.gate = Completer<void>();

      final first = sync.syncCatalog();
      final second = sync.syncCatalog();

      expect(second, same(first));
      expect(sync.isSyncing, isTrue);

      remote.gate!.complete();
      await Future.wait([first, second]);

      expect(remote.requests, [0, 100, 200]);
      expect(sync.isSyncing, isFalse);
    });

    test('al terminar, la siguiente llamada lanza una nueva', () async {
      final first = sync.syncCatalog();
      await first;

      final second = sync.syncCatalog();
      expect(second, isNot(same(first)));
      await second;
    });

    test('si falla, todos los que esperaban reciben el error', () async {
      remote
        ..gate = Completer<void>()
        ..failAt = (_) => const ServerFailure('HTTP 503', statusCode: 503);

      final first = sync.syncCatalog();
      final second = sync.syncCatalog();
      remote.gate!.complete();

      await expectLater(first, throwsA(isA<ServerFailure>()));
      await expectLater(second, throwsA(isA<ServerFailure>()));
      expect(remote.requests, [0]);
    });
  });
}
