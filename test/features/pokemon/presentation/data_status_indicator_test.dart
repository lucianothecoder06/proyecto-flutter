import 'dart:async';

import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/sync_status.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';
import 'package:pokedex/features/pokemon/presentation/providers/data_status_provider.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/data_status_indicator.dart';

import 'catalog_page_test.dart';

/// Streams y futures de los providers se resuelven en microtareas; unos
/// pocos frames bastan para que todo llegue al widget.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump();
  }
}

void main() {
  late FakePokemonRepository repository;

  setUp(() => repository = FakePokemonRepository());
  tearDown(() {
    repository.controller.close();
    repository.syncStatus.close();
  });

  /// Monta el indicador solo. Al observar [catalogSyncProvider] lanza la
  /// descarga; salvo que la prueba quiera verla en curso ([syncing]), se da
  /// por terminada para ver el estado de la conexión.
  Future<void> pumpIndicator(
    WidgetTester tester, {
    bool syncing = false,
    List<Override> overrides = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pokemonRepositoryProvider.overrideWithValue(repository),
          ...overrides,
        ],
        child: const MaterialApp(home: Scaffold(body: DataStatusIndicator())),
      ),
    );
    if (!syncing) {
      repository.completeSync();
      await settle(tester);
    }
  }

  /// Emite un estado guardado y deja que llegue hasta el widget.
  Future<void> emit(WidgetTester tester, SyncStatus status) async {
    repository.syncStatus.add(status);
    await settle(tester);
  }

  final yesterday = DateTime.now().subtract(const Duration(hours: 26));

  testWidgets('mientras no responde el health check: comprobando', (
    tester,
  ) async {
    // Health check que nunca responde.
    await pumpIndicator(
      tester,
      overrides: [
        serviceAvailableProvider.overrideWith(
          (ref) => Completer<bool>().future,
        ),
      ],
    );

    expect(find.text('Comprobando conexión…'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_queue), findsOneWidget);
  });

  testWidgets('en línea con datos guardados: icono, texto y vigencia', (
    tester,
  ) async {
    await pumpIndicator(tester);
    await emit(
      tester,
      SyncStatus(
        lastCompletedAt: yesterday,
        savedCount: 1351,
        totalCount: 1351,
      ),
    );

    expect(find.byIcon(Icons.cloud_done), findsOneWidget);
    expect(find.text('En línea'), findsOneWidget);
    expect(find.text('Datos del teléfono · actualizados ayer'), findsOneWidget);
  });

  testWidgets('sin red: lo dice y sigue indicando de cuándo son los datos', (
    tester,
  ) async {
    repository.available = false;
    await pumpIndicator(tester);
    await emit(
      tester,
      SyncStatus(
        lastCompletedAt: yesterday,
        savedCount: 1351,
        totalCount: 1351,
      ),
    );

    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
    expect(find.text('Sin conexión'), findsOneWidget);
    expect(find.textContaining('actualizados ayer'), findsOneWidget);
  });

  testWidgets('sin red ni datos guardados', (tester) async {
    repository.available = false;
    await pumpIndicator(tester);
    await emit(tester, SyncStatus.never);

    expect(find.text('Sin datos guardados todavía'), findsOneWidget);
  });

  testWidgets('durante la descarga muestra el progreso', (tester) async {
    await pumpIndicator(tester, syncing: true);
    await emit(
      tester,
      const SyncStatus(savedCount: 300, totalCount: 1351, isIncomplete: true),
    );

    expect(find.text('Sincronizando con PokeAPI'), findsOneWidget);
    expect(
      find.text('Descargando de PokeAPI · 300 de 1351 guardados'),
      findsOneWidget,
    );
  });

  testWidgets('si la descarga falla, vuelve a comprobar la conexión', (
    tester,
  ) async {
    await pumpIndicator(tester, syncing: true);
    await settle(tester);
    final checks = repository.healthChecks;

    repository.available = false;
    repository.failSync(const NetworkFailure('sin red'));
    await settle(tester);

    expect(repository.healthChecks, greaterThan(checks));
    expect(find.text('Sin conexión'), findsOneWidget);
  });

  testWidgets('repite el health check cada intervalo', (tester) async {
    await pumpIndicator(tester);
    await tester.pump();
    expect(find.text('En línea'), findsOneWidget);

    repository.available = false;
    await tester.pump(const Duration(seconds: 20));
    await settle(tester);

    expect(find.text('Sin conexión'), findsOneWidget);
  });

  testWidgets('se lee como una sola etiqueta Semantics (IND-01)', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    repository.available = false;
    await pumpIndicator(tester);
    await emit(
      tester,
      SyncStatus(
        lastCompletedAt: yesterday,
        savedCount: 1351,
        totalCount: 1351,
      ),
    );

    expect(
      tester.getSemantics(find.byType(DataStatusIndicator)),
      matchesSemantics(
        label: 'Sin conexión. Datos del teléfono · actualizados ayer',
        isLiveRegion: true,
      ),
    );
    semantics.dispose();
  });

  group('relativeTime', () {
    final now = DateTime(2026, 11, 11, 12);

    test('textos por rango', () {
      String ago(Duration d) => relativeTime(now.subtract(d), now);

      expect(ago(const Duration(seconds: 30)), 'hace un momento');
      expect(ago(const Duration(minutes: 5)), 'hace 5 min');
      expect(ago(const Duration(hours: 3)), 'hace 3 h');
      expect(ago(const Duration(hours: 30)), 'ayer');
      expect(ago(const Duration(days: 4)), 'hace 4 días');
    });
  });

  test(
    'con una pasada completa, un corte posterior no la marca incompleta',
    () {
      final line = originAndValidity(
        DataStatus(
          connection: ConnectionState.offline,
          sync: SyncStatus(
            lastCompletedAt: DateTime(2026, 11, 11, 11, 55),
            savedCount: 200,
            totalCount: 1351,
          ),
        ),
        DateTime(2026, 11, 11, 12),
      );

      expect(line, 'Datos del teléfono · actualizados hace 5 min');
    },
  );
}
