import 'package:flutter/material.dart';

import 'shape.dart';

/// Paleta restringida de una apariencia. Cada color tiene un solo trabajo:
/// la acción marca lo que se toca, la marca es identidad (logo, títulos,
/// íconos que informan, indicadores), los neutros organizan superficies y
/// texto, y los tres estados solo aparecen en etiquetas y mensajes de solo
/// lectura, con ícono y texto. Sin transparencias ni tonos intermedios.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.action,
    required this.brand,
    required this.dark,
    required this.light,
    required this.white,
    required this.muted,
    required this.success,
    required this.warning,
    required this.error,
    required this.menuBackground,
    required this.menuForeground,
    required this.menuIcon,
    required this.menuGroup,
    required this.menuActiveBackground,
    required this.menuActiveForeground,
    required this.menuLine,
  });

  /// «Claro», la apariencia predeterminada: menú blanco y acción índigo.
  static const claro = AppColors(
    action: Color(0xFF4338A6),
    brand: Color(0xFF9A2522),
    dark: Color(0xFF1C1B22),
    light: Color(0xFFF2F0EC),
    white: Color(0xFFFFFFFF),
    muted: Color(0xFF4A4640),
    success: Color(0xFF1E7A3E),
    warning: Color(0xFF995700),
    error: Color(0xFFC42B1C),
    menuBackground: Color(0xFFFFFFFF),
    menuForeground: Color(0xFF4338A6),
    menuIcon: Color(0xFF4338A6),
    menuGroup: Color(0xFF1C1B22),
    menuActiveBackground: Color(0xFF4338A6),
    menuActiveForeground: Color(0xFFFFFFFF),
    menuLine: Color(0xFFF2F0EC),
  );

  /// «Grafito»: menú oscuro, acción azul y la marca en el gris de GPA. Sobre
  /// el oscuro el azul solo pasa como ícono (3:1), así que el texto del menú
  /// va en blanco.
  static const grafito = AppColors(
    action: Color(0xFF3064C4),
    brand: Color(0xFF676767),
    dark: Color(0xFF16191D),
    light: Color(0xFFEEF0F3),
    white: Color(0xFFFFFFFF),
    muted: Color(0xFF59626C),
    success: Color(0xFF1E7A3E),
    warning: Color(0xFF995700),
    error: Color(0xFFB42318),
    menuBackground: Color(0xFF16191D),
    menuForeground: Color(0xFFFFFFFF),
    menuIcon: Color(0xFF3064C4),
    menuGroup: Color(0xFFFFFFFF),
    menuActiveBackground: Color(0xFF3064C4),
    menuActiveForeground: Color(0xFFFFFFFF),
    menuLine: Color(0xFF59626C),
  );

  /// «Rojo GPA»: la barra lateral en el rojo de GPA y el resto como «Claro».
  /// Ningún color de acción pasa 3:1 sobre el rojo: la barra va en blanco y
  /// el destino actual se invierte a blanco con texto de acción.
  static const rojoGpa = AppColors(
    action: Color(0xFF4338A6),
    brand: Color(0xFF9A2522),
    dark: Color(0xFF1C1B22),
    light: Color(0xFFF2F0EC),
    white: Color(0xFFFFFFFF),
    muted: Color(0xFF4A4640),
    success: Color(0xFF1E7A3E),
    warning: Color(0xFF995700),
    error: Color(0xFFC42B1C),
    menuBackground: Color(0xFF9A2522),
    menuForeground: Color(0xFFFFFFFF),
    menuIcon: Color(0xFFFFFFFF),
    menuGroup: Color(0xFFFFFFFF),
    menuActiveBackground: Color(0xFFFFFFFF),
    menuActiveForeground: Color(0xFF4338A6),
    menuLine: Color(0xFF9A2522),
  );

  final Color action;
  final Color brand;
  final Color dark;
  final Color light;
  final Color white;
  final Color muted;
  final Color success;
  final Color warning;
  final Color error;
  final Color menuBackground;
  final Color menuForeground;
  final Color menuIcon;
  final Color menuGroup;
  final Color menuActiveBackground;
  final Color menuActiveForeground;
  final Color menuLine;

  // Papeles: nombres por función que salen de la misma paleta.
  Color get onAction => white;
  Color get onBrand => white;
  Color get text => dark;
  Color get textMuted => muted;
  Color get background => light;
  Color get surface => white;
  Color get line => light;
  Color get focusGap => white;

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>() ?? claro;

  @override
  AppColors copyWith({
    Color? action,
    Color? brand,
    Color? dark,
    Color? light,
    Color? white,
    Color? muted,
    Color? success,
    Color? warning,
    Color? error,
    Color? menuBackground,
    Color? menuForeground,
    Color? menuIcon,
    Color? menuGroup,
    Color? menuActiveBackground,
    Color? menuActiveForeground,
    Color? menuLine,
  }) => AppColors(
    action: action ?? this.action,
    brand: brand ?? this.brand,
    dark: dark ?? this.dark,
    light: light ?? this.light,
    white: white ?? this.white,
    muted: muted ?? this.muted,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    error: error ?? this.error,
    menuBackground: menuBackground ?? this.menuBackground,
    menuForeground: menuForeground ?? this.menuForeground,
    menuIcon: menuIcon ?? this.menuIcon,
    menuGroup: menuGroup ?? this.menuGroup,
    menuActiveBackground: menuActiveBackground ?? this.menuActiveBackground,
    menuActiveForeground: menuActiveForeground ?? this.menuActiveForeground,
    menuLine: menuLine ?? this.menuLine,
  );

  /// Sin mezclas: cambiar de apariencia cambia de golpe, nunca pasa por un
  /// tono intermedio.
  @override
  AppColors lerp(AppColors? other, double t) =>
      other == null || t < .5 ? this : other;
}

extension AppThemeContext on BuildContext {
  AppColors get colors => AppColors.of(this);
  AppShape get shape => AppShape.of(this);
}
