import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_providers.dart';
import '../../../../core/connectivity/connectivity_status.dart';
import '../../data/pokemon_providers.dart';

/// Cada cuánto se revisa el catálogo mientras la API está disponible (OF-20).
const catalogIntegrityInterval = Duration(minutes: 15);

/// Dispara la revisión del catálogo en los momentos que no dependen de una
/// pantalla (OF-20): al iniciar, al recuperar la conexión con la API
/// disponible y cada [catalogIntegrityInterval] mientras esté disponible. La
/// apertura de una ficha la dispara el repositorio.
///
/// Los fallos no se muestran: si la API no responde, los datos locales se
/// quedan como están (OF-04) y la siguiente revisión lo intenta de nuevo.
///
/// Se lee una vez al arrancar (en `main`), no en `createAppContainer`, para
/// que las pruebas no abran temporizadores.
final catalogIntegrityWatcherProvider = Provider<void>((ref) {
  final integrity = ref.watch(catalogIntegrityProvider);

  void check() =>
      unawaited(integrity.check().then<void>((_) {}, onError: (Object _) {}));

  ref.listen(connectivityStatusProvider, (previous, next) {
    final wasOnline = previous?.value == ConnectivityStatus.online;
    if (next.value == ConnectivityStatus.online && !wasOnline) check();
  });

  final timer = Timer.periodic(catalogIntegrityInterval, (_) {
    if (ref.read(connectivityStatusProvider).value ==
        ConnectivityStatus.online) {
      check();
    }
  });
  ref.onDispose(timer.cancel);

  check();
});
