import 'package:flutter/material.dart';

/// Animaciones de la app (RF-COM-02 · RF-COM-03).
///
/// Si el usuario pidió quitar las animaciones en el teléfono («Reducir
/// movimiento» en iOS, «Quitar animaciones» en Android), [MediaQuery] lo
/// dice con `disableAnimations` y las duraciones pasan a cero (RNF-ACC).
abstract final class Motion {
  /// Cambios cortos: icono que cambia, color que cambia.
  static const short = Duration(milliseconds: 200);

  /// Entradas: barras que se llenan, tarjeta que aparece.
  static const medium = Duration(milliseconds: 600);

  /// `true` si el sistema pide no animar.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], o cero si el sistema pide no animar.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}

/// Etiqueta de la animación Hero entre la fila del catálogo (o de
/// favoritos) y la cabecera de la ficha (RF-COM-02).
Object pokemonHeroTag(int pokemonId) => 'pokemon-image-$pokemonId';
