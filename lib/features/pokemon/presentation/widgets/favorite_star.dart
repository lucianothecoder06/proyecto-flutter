import 'dart:async';

import 'package:flutter/material.dart';

import 'motion.dart';

/// Color de la estrella llena. En claro, un ámbar oscuro: el dorado de antes
/// quedaba en 1,8:1 sobre el fondo y los iconos piden al menos 3:1
/// (RNF-ACC, WCAG 1.4.11). En oscuro el dorado sí contrasta.
Color favoriteStarColor(ColorScheme colors) =>
    colors.brightness == Brightness.light
    ? const Color(0xFFA66F00)
    : const Color(0xFFF2B01E);

/// Estrella de favorito con su microinteracción (RF-COM-03): al marcarse da
/// un salto corto y cambia de icono con un fundido; al quitarse solo hace el
/// fundido. El salto sale cuando cambia [isFavorite], es decir, cuando la
/// base confirma el cambio: si guardar falla, no finge haberse marcado.
class FavoriteStarIcon extends StatefulWidget {
  const FavoriteStarIcon({
    required this.isFavorite,
    this.emptyColor,
    super.key,
  });

  final bool isFavorite;

  /// Color de la estrella vacía; por defecto, el del icono.
  final Color? emptyColor;

  @override
  State<FavoriteStarIcon> createState() => _FavoriteStarIconState();
}

class _FavoriteStarIconState extends State<FavoriteStarIcon>
    with SingleTickerProviderStateMixin {
  late final _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );

  /// 1 → 1,35 → 1: un salto corto, sin rebote largo.
  late final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.35), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.35, end: 1), weight: 60),
  ]).animate(CurvedAnimation(parent: _bounce, curve: Curves.easeOut));

  @override
  void didUpdateWidget(covariant FavoriteStarIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isFavorite &&
        widget.isFavorite &&
        !Motion.reduced(context)) {
      unawaited(_bounce.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ScaleTransition(
      scale: _scale,
      child: AnimatedSwitcher(
        duration: Motion.of(context, Motion.short),
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: Icon(
          widget.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
          key: ValueKey(widget.isFavorite),
          color: widget.isFavorite
              ? favoriteStarColor(colors)
              : widget.emptyColor,
        ),
      ),
    );
  }
}
