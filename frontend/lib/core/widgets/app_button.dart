import 'package:flutter/material.dart';

import '../design_system/colors.dart';
import '../design_system/spacing.dart';
import 'app_focus_outline.dart';
import 'app_icon.dart';

/// Las cuatro variantes de botón de la app, todas de 48 px:
/// - [primary]: relleno de acción y texto blanco. Una por pantalla.
/// - [secondary]: blanco con borde y texto de acción.
/// - [text]: enlace con texto en color de acción.
/// - [destructive]: como el secundario, con ícono de advertencia y un verbo
///   con su objeto («Rechazar vale»); siempre lleva confirmación.
enum AppButtonVariant { primary, secondary, text, destructive }

/// Botón único de la app. El relleno y el borde se invierten al pasar el
/// cursor o presionar. El foco lleva 2 px de blanco y 2 px de acción.
/// Deshabilitado, el texto y el ícono van en gris. Las variantes con borde
/// llevan contorno gris continuo y candado. Si se indica un motivo, va debajo.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.iconAfter = false,
    this.isLoading = false,
    this.focusNode,
    this.autofocus = false,
    this.disabledReason,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  /// El ícono va después del texto (una flecha que indica a dónde lleva).
  final bool iconAfter;
  final bool isLoading;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Por qué no se puede usar todavía; se muestra debajo mientras está
  /// deshabilitado.
  final String? disabledReason;

  /// Ocupa todo el ancho disponible.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = Theme.of(context).textTheme;
    final link = variant == AppButtonVariant.text;
    final disabled = onPressed == null && !isLoading;
    bool active(Set<WidgetState> states) =>
        !isLoading &&
        (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed));
    // Principal relleno; secundario y destructivo con borde. Encima se
    // invierten.
    bool filled(Set<WidgetState> states) =>
        !link && (variant == AppButtonVariant.primary) != active(states);

    Color foreground(Set<WidgetState> states) {
      if (disabled) return colors.textMuted;
      if (link) return colors.action;
      return filled(states) ? colors.onAction : colors.action;
    }

    Color background(Set<WidgetState> states) {
      if (link) return Colors.transparent;
      if (disabled) return colors.background;
      return filled(states) ? colors.action : colors.surface;
    }

    final shownIcon = disabled && !link
        ? Icons.lock_outline
        : variant == AppButtonVariant.destructive
        ? Icons.warning_amber_rounded
        : icon;
    final radius = context.shape.button;
    final button = TextButton(
      clipBehavior: Clip.none,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: isLoading ? null : onPressed,
      style: ButtonStyle(
        backgroundBuilder: (context, states, child) => CustomPaint(
          foregroundPainter: states.contains(WidgetState.focused)
              ? AppFocusRing.of(colors, radius: radius)
              : null,
          child: child,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(foreground),
        iconColor: WidgetStateProperty.resolveWith(foreground),
        backgroundColor: WidgetStateProperty.resolveWith(background),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
        animationDuration: Duration.zero,
        elevation: const WidgetStatePropertyAll(0),
        minimumSize: const WidgetStatePropertyAll(
          Size(AppSpacing.controlHeight, AppSpacing.controlHeight),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: link ? AppSpacing.sm : AppSpacing.mdl,
            vertical: AppSpacing.smd,
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
        ),
        side: WidgetStatePropertyAll(
          link
              ? BorderSide.none
              : BorderSide(
                  color: disabled ? colors.textMuted : colors.action,
                  width: 2,
                ),
        ),
        textStyle: WidgetStatePropertyAll(type.labelLarge),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        // Con iconAfter la fila se acomoda de derecha a izquierda y el ícono
        // queda al final; el texto conserva su propia dirección.
        textDirection: iconAfter ? TextDirection.rtl : null,
        children: [
          if (isLoading) ...[
            _Progress(primary: variant == AppButtonVariant.primary),
            const SizedBox(width: AppSpacing.sm),
          ] else if (shownIcon != null) ...[
            AppIcon(shownIcon, size: 18),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
    final semantic = Semantics(liveRegion: isLoading, child: button);
    final reason = disabledReason;
    if (!disabled || reason == null) return semantic;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        semantic,
        const SizedBox(height: AppSpacing.xsm),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            reason,
            style: type.bodySmall!.copyWith(color: colors.textMuted),
          ),
        ),
      ],
    );
  }
}

/// Procesando: un indicador del color del texto del botón, sin pista de
/// fondo; con «reducir movimiento», un reloj de arena quieto.
class _Progress extends StatelessWidget {
  const _Progress({required this.primary});
  final bool primary;
  @override
  Widget build(BuildContext context) {
    final color = primary ? context.colors.onAction : context.colors.action;
    return SizedBox.square(
      dimension: 16,
      child: MediaQuery.disableAnimationsOf(context)
          ? AppIcon(Icons.hourglass_empty_rounded, size: 16, color: color)
          : Semantics(
              label: 'Procesando',
              child: CircularProgressIndicator(strokeWidth: 2, color: color),
            ),
    );
  }
}
