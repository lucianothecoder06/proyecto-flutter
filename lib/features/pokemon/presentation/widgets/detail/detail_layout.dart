import 'package:flutter/widgets.dart';

/// [base] escalado con la letra del sistema, hasta 1,75 veces: con letra
/// grande los textos de ancho fijo se partían o se cortaban.
double scaledWidth(TextScaler scaler, double base) =>
    scaler.scale(base).clamp(base, base * 1.75);
