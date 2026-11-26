import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../network/request_log_interceptor.dart';
import '../network/simulated_outage.dart';

/// Única instancia de la base local en toda la app (RNF-MAN-03). Se cierra
/// cuando se destruye el `ProviderScope`.
///
/// En pruebas se sobrescribe con una base en memoria:
/// `appDatabaseProvider.overrideWithValue(AppDatabase(NativeDatabase.memory()))`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

/// Cliente HTTP compartido. Sin `baseUrl`: cada fuente remota pasa su
/// endpoint completo, así `core/` no depende de ninguna feature.
///
/// Tiempos de RNF-RES-01: 5 s para conectar y 10 s para enviar o recibir.
/// Una página de 100 Pokémon tarda bastante menos; si se pasa, se trata como
/// fallo de red y entra el backoff.
final dioProvider = Provider<Dio>((ref) {
  final dio =
      Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 5),
            sendTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            contentType: Headers.jsonContentType,
            responseType: ResponseType.json,
          ),
        )
        ..interceptors.addAll([
          // PA-08: el interruptor de Ajustes corta aquí todas las peticiones.
          SimulatedOutageInterceptor(
            () => ref.read(simulatedApiOutageProvider),
          ),
          RequestLogInterceptor(),
        ]);
  ref.onDispose(dio.close);
  return dio;
});
