import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Esquinas de controles, botones y tarjetas. Sin sombras: las superficies se
/// separan por su relleno sólido o por un borde.
@immutable
class AppShape extends ThemeExtension<AppShape> {
  const AppShape._(this.control, this.button, this.card);

  static const standard = AppShape._(8, 8, 12);
  final double control;
  final double button;
  final double card;

  static AppShape of(BuildContext context) =>
      Theme.of(context).extension<AppShape>() ?? standard;

  @override
  AppShape copyWith({double? control, double? button, double? card}) =>
      AppShape._(
        control ?? this.control,
        button ?? this.button,
        card ?? this.card,
      );

  @override
  AppShape lerp(AppShape? other, double t) {
    if (other == null) return this;
    return AppShape._(
      lerpDouble(control, other.control, t)!,
      lerpDouble(button, other.button, t)!,
      lerpDouble(card, other.card, t)!,
    );
  }
}
