import 'dart:developer' as developer;

import 'package:dio/dio.dart';

/// Registra cada petición HTTP con su duración y resultado (RNF-RES-01).
///
/// Si el cuerpo es una consulta GraphQL, usa `operationName` para que el log
/// diga qué consulta se hizo (`CatalogPage`, `Health`…) y no solo la URL.
///
/// [log] se puede sustituir en pruebas; por defecto usa `dart:developer`,
/// que aparece en DevTools y no ensucia la consola en release.
class RequestLogInterceptor extends Interceptor {
  RequestLogInterceptor({void Function(String message)? log})
    : _log = log ?? _developerLog;

  final void Function(String message) _log;

  static const _startKey = 'request_log_start';

  static void _developerLog(String message) =>
      developer.log(message, name: 'http');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _log(
      '${_label(response.requestOptions)} → ${response.statusCode} '
      'en ${_elapsed(response.requestOptions)} ms',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode;
    _log(
      '${_label(err.requestOptions)} ✗ ${err.type.name}'
      '${status != null ? ' $status' : ''} '
      'en ${_elapsed(err.requestOptions)} ms',
    );
    handler.next(err);
  }

  static String _label(RequestOptions options) {
    final data = options.data;
    final operation = data is Map ? data['operationName'] : null;
    final target = operation is String ? operation : options.uri.toString();
    return '${options.method} $target';
  }

  static int _elapsed(RequestOptions options) {
    final start = options.extra[_startKey];
    if (start is! DateTime) return 0;
    return DateTime.now().difference(start).inMilliseconds;
  }
}
