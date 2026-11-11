/// Estado de conectividad de la app tal como lo muestra el indicador
/// (IND-02).
///
/// No es lo mismo que «hay Wi-Fi»: [online] exige además que PokeAPI
/// responda al health check.
///
/// El estado «sincronizando» no vive aquí: sale del `SyncCoordinator`, no de
/// la red, y se combinará con este en la tarea del indicador de 4 estados.
enum ConnectivityStatus {
  /// Hay red y PokeAPI responde.
  online,

  /// El sistema no reporta ninguna interfaz de red.
  offline,

  /// Hay red, pero PokeAPI no responde (caída, tiempo agotado, portal
  /// cautivo…).
  serviceUnavailable,
}
