import 'package:flutter/material.dart';

import '../design_system/colors.dart';
import '../design_system/spacing.dart';
import '../design_system/typography.dart';
import 'app_focus_outline.dart';
import 'app_icon.dart';

/// Etiqueta exterior compartida por texto, fecha y selectores con búsqueda:
/// la etiqueta, si es obligatorio u opcional y la ayuda (formato esperado)
/// van arriba del campo, a la vista antes de escribir; el error, debajo.
class AppFieldFrame extends StatelessWidget {
  const AppFieldFrame({
    super.key,
    required this.label,
    required this.child,
    this.isRequired = false,
    this.enabled = true,
    this.helper,
  });
  final String label;
  final Widget child;
  final bool isRequired, enabled;

  /// Qué escribir o qué formato se espera, antes del campo.
  final String? helper;

  static const _optional = ' (opcional)';

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    final optional = label.endsWith(_optional);
    final text = optional
        ? label.substring(0, label.length - _optional.length)
        : label;
    final marker = isRequired
        ? 'Obligatorio'
        : optional
        ? 'Opcional'
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(text, style: type.labelMedium)),
              if (marker != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Text(
                  marker,
                  style: type.labelMedium!.copyWith(
                    fontWeight: AppTypography.regular,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(helper!, style: type.bodySmall),
        ],
        const SizedBox(height: AppSpacing.xsm),
        Semantics(
          label: [
            text,
            if (marker != null) marker.toLowerCase(),
            if (helper != null) helper,
          ].join(', '),
          child: child,
        ),
      ],
    );
  }
}

/// Error de un campo: ícono, texto que dice cómo corregir y aviso al lector
/// de pantalla.
class AppFieldError extends StatelessWidget {
  const AppFieldError(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xsm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: AppIcon(
              Icons.cancel_outlined,
              size: 16,
              color: context.colors.error,
            ),
          ),
          const SizedBox(width: AppSpacing.xsm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 13,
                height: 18 / 13,
                fontWeight: AppTypography.medium,
                color: context.colors.error,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Borde de los campos: 1 px de acción; con foco suma el anillo único de la
/// app por fuera (2 px de blanco y 2 px de acción). El anillo pertenece al
/// borde: nunca rodea la etiqueta, la ayuda ni el error.
class AppFieldBorder extends OutlineInputBorder {
  const AppFieldBorder({
    super.borderSide,
    super.borderRadius,
    super.gapPadding,
    this.focusRing,
  });
  final AppFocusRing? focusRing;

  @override
  AppFieldBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
    AppFocusRing? focusRing,
  }) => AppFieldBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
    gapPadding: gapPadding ?? this.gapPadding,
    focusRing: focusRing ?? this.focusRing,
  );

  // OutlineInputBorder compara solo trazo, radio y separación: sin incluir el
  // anillo, el borde con foco «sería igual» al normal y el campo nunca lo
  // pintaría.
  @override
  bool operator ==(Object other) =>
      other is AppFieldBorder && super == other && other.focusRing == focusRing;

  @override
  int get hashCode => Object.hash(super.hashCode, focusRing);

  // Sin mezclas de color: el borde cambia de golpe al enfocar o al fallar.
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      t < .5 && a != null ? a : this;

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      t < .5 || b == null ? this : b;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    super.paint(
      canvas,
      rect,
      gapStart: gapStart,
      gapExtent: gapExtent,
      gapPercentage: gapPercentage,
      textDirection: textDirection,
    );
    final ring = focusRing;
    if (ring == null) return;
    canvas.save();
    canvas.translate(rect.left, rect.top);
    ring.paint(canvas, rect.size);
    canvas.restore();
  }
}
