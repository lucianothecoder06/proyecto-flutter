import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../features/pokemon/presentation/providers/catalog_provider.dart';

/// Contenedor de Riverpod de la app, con la sincronización ya en marcha.
///
/// OF-03 · PA-01: la descarga del catálogo se lanza aquí, antes de pintar
/// nada, pero sin `await`. `runApp` no espera a la red y la app abre de
/// inmediato con lo que haya en la base local; las páginas nuevas aparecen
/// solas en el catálogo conforme se guardan.
///
/// Se lee el provider en vez de su `.future`: así un fallo de red queda
/// guardado en [catalogSyncProvider] (la pantalla lo muestra con
/// «Reintentar») en lugar de escaparse como un error no capturado.
/// [CatalogPage] observa ese mismo provider, así que no lanza una segunda
/// descarga.
ProviderContainer createAppContainer({List<Override> overrides = const []}) {
  final container = ProviderContainer(overrides: overrides);
  container.read(catalogSyncProvider);
  return container;
}
