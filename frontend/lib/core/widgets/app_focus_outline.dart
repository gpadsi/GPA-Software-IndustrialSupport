import 'package:flutter/material.dart';

import '../design_system/colors.dart';

/// El único foco de teclado de la app: 2 px de blanco pegados al control y
/// 2 px del color de acción por fuera. La separación blanca lo hace visible
/// también sobre el color de marca y sobre el menú oscuro. No cambia el
/// tamaño ni el área de activación del control.
class AppFocusRing extends CustomPainter {
  const AppFocusRing({
    required this.ring,
    required this.gap,
    this.radius = 8,
    this.inset = false,
  });

  /// Pinta el anillo con los colores de [colors].
  factory AppFocusRing.of(
    AppColors colors, {
    double radius = 8,
    bool inset = false,
  }) => AppFocusRing(
    ring: colors.action,
    gap: colors.focusGap,
    radius: radius,
    inset: inset,
  );

  final Color ring;
  final Color gap;
  final double radius;

  /// Dibuja el anillo por dentro del control, para filas y celdas que llegan
  /// al borde de su contenedor y lo verían recortado por fuera.
  final bool inset;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    if (inset) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(3), Radius.circular(radius)),
        pen..color = gap,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(1), Radius.circular(radius)),
        pen..color = ring,
      );
      return;
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(1), Radius.circular(radius + 1)),
      pen..color = gap,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(3), Radius.circular(radius + 3)),
      pen..color = ring,
    );
  }

  @override
  bool shouldRepaint(covariant AppFocusRing oldDelegate) =>
      oldDelegate.ring != ring ||
      oldDelegate.gap != gap ||
      oldDelegate.radius != radius ||
      oldDelegate.inset != inset;

  // Igualdad por valor: un borde de campo con anillo y uno sin él no son el
  // mismo borde (ver AppFieldBorder).
  @override
  bool operator ==(Object other) =>
      other is AppFocusRing &&
      other.ring == ring &&
      other.gap == gap &&
      other.radius == radius &&
      other.inset == inset;

  @override
  int get hashCode => Object.hash(ring, gap, radius, inset);
}

/// Envuelve [child] con el anillo de foco mientras [focused].
class AppFocusRingBox extends StatelessWidget {
  const AppFocusRingBox({
    super.key,
    required this.focused,
    required this.child,
    this.radius = 8,
    this.inset = false,
  });
  final bool focused;
  final Widget child;
  final double radius;
  final bool inset;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: focused
        ? AppFocusRing.of(context.colors, radius: radius, inset: inset)
        : null,
    child: child,
  );
}
