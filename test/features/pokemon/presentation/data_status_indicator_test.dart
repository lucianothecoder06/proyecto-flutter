import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/connectivity/connectivity_monitor.dart';
import 'package:pokedex/core/connectivity/connectivity_providers.dart';
import 'package:pokedex/core/connectivity/connectivity_status.dart';
import 'package:pokedex/features/pokemon/data/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/sync_status.dart';
import 'package:pokedex/features/pokemon/domain/failures/failure.dart';
import 'package:pokedex/features/pokemon/presentation/providers/data_status_provider.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/data_status_indicator.dart';

import 'catalog_page_test.dart';

/// Monitor falso: la prueba decide qué estado de conectividad se publica y
/// cuenta las comprobaciones pedidas.
class FakeMonitor extends Fake implements ConnectivityMonitor {
  final controller = StreamController<ConnectivityStatus>.broadcast();
  var refreshes = 0;

  @override
  Stream<ConnectivityStatus> get status => controller.stream;

  @override
  Future<void> refresh() async => refreshes++;
}

/// Streams y futures de los providers se resuelven en microtareas; unos
/// pocos frames bastan para que todo llegue al widget.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump();
  }
}

void main() {
  late FakePokemonRepository repository;
  late FakeMonitor monitor;

  setUp(() {
    repository = FakePokemonRepository();
    monitor = FakeMonitor();
  });
  tearDown(() {
    repository.controller.close();
    repository.syncStatus.close();
    monitor.controller.close();
  });

  /// Monta el indicador solo. Al observar `catalogSyncProvider` lanza la
  /// descarga; salvo que la prueba quiera verla en curso ([syncing]), se da
  /// por terminada para ver el estado de la conexión.
  Future<void> pumpIndicator(
    WidgetTester tester, {
    bool syncing = false,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pokemonRepositoryProvider.overrideWithValue(repository),
          connectivityMonitorProvider.overrideWithValue(monitor),
        ],
        child: const MaterialApp(home: Scaffold(body: DataStatusIndicator())),
      ),
    );
    if (!syncing) {
      repository.completeSync();
      await settle(tester);
    }
  }

  Future<void> connectivity(WidgetTester tester, ConnectivityStatus s) async {
    monitor.controller.add(s);
    await settle(tester);
  }

  Future<void> emit(WidgetTester tester, SyncStatus status) async {
    repository.syncStatus.add(status);
    await settle(tester);
  }

  final yesterday = DateTime.now().subtract(const Duration(hours: 26));
  final saved = SyncStatus(
    lastCompletedAt: yesterday,
    savedCount: 1351,
    totalCount: 1351,
  );

  testWidgets('sin primer health check: comprobando', (tester) async {
    await pumpIndicator(tester);

    expect(find.text('Comprobando conexión…'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_queue), findsOneWidget);
  });

  testWidgets('en línea con datos guardados: icono, texto y vigencia', (
    tester,
  ) async {
    await pumpIndicator(tester);
    await connectivity(tester, ConnectivityStatus.online);
    await emit(tester, saved);

    expect(find.byIcon(Icons.cloud_done), findsOneWidget);
    expect(find.text('En línea'), findsOneWidget);
    expect(find.text('Datos del teléfono · actualizados ayer'), findsOneWidget);
  });

  testWidgets('sin red: lo dice y sigue indicando de cuándo son los datos', (
    tester,
  ) async {
    await pumpIndicator(tester);
    await connectivity(tester, ConnectivityStatus.offline);
    await emit(tester, saved);

    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
    expect(find.text('Sin conexión'), findsOneWidget);
    expect(find.textContaining('actualizados ayer'), findsOneWidget);
  });

  testWidgets('con red pero sin PokeAPI', (tester) async {
    await pumpIndicator(tester);
    await connectivity(tester, ConnectivityStatus.serviceUnavailable);
    await emit(tester, SyncStatus.never);

    expect(find.text('PokeAPI no responde'), findsOneWidget);
    expect(find.text('Sin datos guardados todavía'), findsOneWidget);
  });

  testWidgets('durante la descarga muestra el progreso', (tester) async {
    await pumpIndicator(tester, syncing: true);
    await connectivity(tester, ConnectivityStatus.online);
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

  testWidgets('si la descarga falla, pide al monitor comprobar ya', (
    tester,
  ) async {
    await pumpIndicator(tester, syncing: true);
    await settle(tester);
    expect(monitor.refreshes, 0);

    repository.failSync(const NetworkFailure('sin red'));
    await settle(tester);

    expect(monitor.refreshes, 1);
  });

  testWidgets('se lee como una sola etiqueta Semantics (IND-01)', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpIndicator(tester);
    await connectivity(tester, ConnectivityStatus.offline);
    await emit(tester, saved);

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
          state: IndicatorState.offline,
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
