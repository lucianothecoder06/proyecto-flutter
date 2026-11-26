import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Interruptor «Simular API caída» (Ajustes → Depuración, PA-08).
///
/// Mientras está encendido, toda petición a PokeAPI falla como si no hubiera
/// conexión con el servidor. Lo usan la sincronización y el health check, así
/// que el indicador pasa a «Servicio no disponible» sin tocar la red del
/// dispositivo. No se guarda: al reiniciar la app vuelve a apagado.
class SimulatedApiOutage extends Notifier<bool> {
  @override
  bool build() => false;

  void setDown({required bool down}) => state = down;
}

final simulatedApiOutageProvider = NotifierProvider<SimulatedApiOutage, bool>(
  SimulatedApiOutage.new,
);

/// Corta cada petición mientras [isDown] devuelva `true`. Va antes que el
/// resto de interceptores para que una petición simulada ni siquiera salga.
class SimulatedOutageInterceptor extends Interceptor {
  SimulatedOutageInterceptor(this.isDown);

  final bool Function() isDown;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (isDown()) {
      handler.reject(
        DioException.connectionError(
          requestOptions: options,
          reason: 'Simulación: API caída',
        ),
      );
      return;
    }
    handler.next(options);
  }
}
