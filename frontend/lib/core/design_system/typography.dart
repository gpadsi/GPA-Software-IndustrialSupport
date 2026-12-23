import 'package:flutter/material.dart';

import 'colors.dart';

/// Familias incluidas en la app; Manrope se reserva para la marca.
abstract final class AppFonts {
  static const manrope = 'Manrope';
  static const sans = 'IBM Plex Sans';
  static const mono = 'IBM Plex Mono';
}

abstract final class AppTypography {
  static const regular = FontWeight.w400;
  static const medium = FontWeight.w500;
  static const semibold = FontWeight.w600;
  static const tabularFigures = [FontFeature.tabularFigures()];

  static TextTheme textTheme(AppColors colors) {
    TextStyle style(
      double size,
      double lineHeight,
      FontWeight weight, {
      Color? color,
      double letterSpacing = 0,
    }) => TextStyle(
      fontFamily: AppFonts.sans,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      color: color ?? colors.text,
      letterSpacing: letterSpacing,
      fontFeatures: tabularFigures,
    );

    return TextTheme(
      displaySmall: style(48, 52, FontWeight.w300, letterSpacing: -1.2),
      headlineMedium: style(30, 38, semibold, letterSpacing: -.4),
      titleLarge: style(20, 28, semibold),
      titleMedium: style(16, 24, semibold),
      titleSmall: style(14, 20, semibold),
      bodyLarge: style(15, 23, regular),
      bodyMedium: style(14, 20, regular),
      bodySmall: style(12, 17, regular, color: colors.textMuted),
      labelLarge: style(15, 20, semibold),
      labelMedium: style(13, 18, medium),
      labelSmall: style(13, 18, medium, color: colors.textMuted),
    );
  }

  /// Etiqueta de grupo (menú lateral): monoespaciada, en mayúsculas.
  static TextStyle folio(BuildContext context) => TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 11,
    height: 16 / 11,
    fontWeight: medium,
    letterSpacing: 1.4,
    color: context.colors.text,
  );

  static TextStyle code(BuildContext context) => TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 13,
    height: 20 / 13,
    fontWeight: regular,
    color: context.colors.text,
    fontFeatures: tabularFigures,
  );
}
