import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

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
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});
