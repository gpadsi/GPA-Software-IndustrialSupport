import 'package:flutter/material.dart';

/// Movimiento de la app: corto, con propósito y nunca por fundido (no hay
/// transparencias). Lo que entra lo hace por desplazamiento o recorte. Con
/// «reducir movimiento» del sistema nada se anima (ver [duration]).
///
/// - [interaction] (120 ms): respuesta a un toque o foco.
/// - [content] (160 ms): abrir o cerrar una sección dentro de la página.
/// - [dialog] (160 ms): una ventana entra desde un poco más abajo.
/// - [page] (200 ms): contraer o expandir la barra lateral.
abstract final class AppMotion {
  static const curve = Curves.easeOutCubic;
  static const interaction = Duration(milliseconds: 120);
  static const content = Duration(milliseconds: 160);
  static const dialog = Duration(milliseconds: 160);
  static const page = Duration(milliseconds: 200);
  static Duration duration(BuildContext context, Duration value) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : value;
}

/// Cambiar de página no se anima: la página nueva aparece completa, sin
/// encimarse con la anterior.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
