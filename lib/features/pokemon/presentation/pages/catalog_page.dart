import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/catalog_provider.dart';
import '../widgets/catalog_states.dart';
import '../widgets/pokemon_tile.dart';

/// Lista del catálogo completo ordenada por número de Pokédex.
class CatalogPage extends ConsumerWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pokédex')),
      body: switch (catalog) {
        AsyncData(:final value) when value.isEmpty => const CatalogEmpty(),
        // RNF-REN-01: ListView.builder solo construye las filas visibles, y
        // con `itemExtent` fijo no tiene que medir cada una al hacer scroll.
        AsyncData(:final value) => ListView.builder(
          itemCount: value.length,
          itemExtent: PokemonTile.height,
          itemBuilder: (context, index) => PokemonTile(pokemon: value[index]),
        ),
        AsyncError(:final error) => CatalogError(
          error: error,
          onRetry: () => ref.invalidate(catalogProvider),
        ),
        _ => const CatalogLoading(),
      },
    );
  }
}
