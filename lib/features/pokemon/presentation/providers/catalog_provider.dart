import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/pokemon_providers.dart';
import '../../domain/entities/pokemon.dart';

/// Catálogo que pinta [CatalogPage]. Sale de la base local, así que vuelve a
/// emitir solo cuando la sincronización guarda nuevas páginas.
///
/// Para reintentar tras un error basta con `ref.invalidate(catalogProvider)`.
/// Se apaga el reintento automático de Riverpod 3: sin él la pantalla se
/// quedaría cargando en vez de mostrar el error con «Reintentar».
final catalogProvider = StreamProvider<List<Pokemon>>(
  (ref) => ref.watch(pokemonRepositoryProvider).watchCatalog(),
  retry: (_, _) => null,
);
