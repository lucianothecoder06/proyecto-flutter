import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/pokemon.dart';
import '../providers/catalog_provider.dart';
import '../providers/data_status_provider.dart';
import '../widgets/catalog_states.dart';
import '../widgets/pokemon_tile.dart';

/// Lista del catálogo completo ordenada por número de Pokédex.
///
/// Combina dos fuentes: lo que ya hay en la base local ([catalogProvider]) y
/// la descarga en curso ([catalogSyncProvider]). Así la lista aparece en
/// cuanto llega la primera página, y un fallo de red solo tapa la pantalla
/// si no hay nada guardado que mostrar.
class CatalogPage extends ConsumerWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final sync = ref.watch(catalogSyncProvider);
    final isIncomplete =
        ref.watch(syncStatusProvider).value?.isIncomplete ?? true;

    void retrySync() => ref.invalidate(catalogSyncProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pokédex')),
      body: switch (catalog) {
        AsyncData(:final value) when value.isEmpty => switch (sync) {
          // Al reintentar, Riverpod conserva el error anterior mientras
          // recarga; la recarga manda para que el error no se quede pegado.
          AsyncValue(isLoading: true) => const CatalogLoading(
            message: 'Descargando el catálogo…',
          ),
          AsyncError(:final error) => CatalogError(
            error: error,
            onRetry: retrySync,
          ),
          _ => const CatalogEmpty(),
        },
        AsyncData(:final value) => Column(
          children: [
            // Quedaron páginas guardadas pero la descarga se cortó: se sigue
            // mostrando lo que hay y se ofrece retomarla.
            if (sync case AsyncError(:final error, isLoading: false))
              CatalogSyncErrorBanner(
                error: error,
                onRetry: retrySync,
                isIncomplete: isIncomplete,
              ),
            Expanded(child: _CatalogList(pokemon: value)),
          ],
        ),
        AsyncError(:final error, isLoading: false) => CatalogError(
          error: error,
          onRetry: () => ref.invalidate(catalogProvider),
        ),
        _ => const CatalogLoading(),
      },
    );
  }
}

class _CatalogList extends StatelessWidget {
  const _CatalogList({required this.pokemon});

  final List<Pokemon> pokemon;

  @override
  Widget build(BuildContext context) {
    // RNF-REN-01: ListView.builder solo construye las filas visibles, y con
    // `itemExtent` fijo no tiene que medir cada una al hacer scroll.
    return ListView.builder(
      itemCount: pokemon.length,
      itemExtent: PokemonTile.height,
      itemBuilder: (context, index) => PokemonTile(pokemon: pokemon[index]),
    );
  }
}
