import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_sprite.dart';

/// Caché cuyas descargas controla la prueba.
class FakeCacheManager extends Fake implements BaseCacheManager {
  final controller = StreamController<FileResponse>();

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) => controller.stream;
}

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('sin URL pinta la silueta (PS-08)', (tester) async {
    await tester.pumpWidget(wrap(const PokemonSprite(url: null)));

    expect(find.byType(PokemonSilhouette), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('URL vacía también pinta la silueta', (tester) async {
    await tester.pumpWidget(wrap(const PokemonSprite(url: '')));

    expect(find.byType(PokemonSilhouette), findsOneWidget);
  });

  testWidgets('usa cached_network_image con la silueta mientras carga', (
    tester,
  ) async {
    final cache = FakeCacheManager();
    addTearDown(cache.controller.close);

    await tester.pumpWidget(
      wrap(PokemonSprite(url: 'https://x/1.png', cacheManager: cache)),
    );
    await tester.pump();

    expect(find.byType(CachedNetworkImage), findsOneWidget);
    expect(find.byType(PokemonSilhouette), findsOneWidget);
  });

  testWidgets('si falla la descarga se queda la silueta', (tester) async {
    final cache = FakeCacheManager();
    addTearDown(cache.controller.close);

    await tester.pumpWidget(
      wrap(PokemonSprite(url: 'https://x/404.png', cacheManager: cache)),
    );
    cache.controller.addError(const HttpExceptionWithStatus(404, 'Not found'));
    await tester.pumpAndSettle();

    expect(find.byType(PokemonSilhouette), findsOneWidget);
  });
}
