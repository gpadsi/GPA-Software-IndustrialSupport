import 'package:flutter/material.dart';

import '../design_system/colors.dart';
import '../design_system/spacing.dart';
import 'app_button.dart';
import 'app_icon.dart';

enum AppNoticeTone { error, warning, success, info }

/// Mensaje junto al contenido, sobre blanco: ícono y título en el color del
/// estado, texto en el de la página y borde de 2 px del estado. El
/// informativo lleva el ícono en color de marca y un borde claro. Con
/// [onRetry], un reintento que conserva lo que ya se ve.
class AppNotice extends StatelessWidget {
  const AppNotice({
    super.key,
    required this.message,
    this.title,
    this.onRetry,
    this.warning = false,
    this.tone,
    this.action,
  });

  final String message;
  final String? title;
  final VoidCallback? onRetry;

  /// Atajo de [AppNoticeTone.warning].
  final bool warning;
  final AppNoticeTone? tone;

  /// Un enlace o botón propio en lugar de «Reintentar».
  final Widget? action;

  AppNoticeTone get _tone =>
      tone ?? (warning ? AppNoticeTone.warning : AppNoticeTone.error);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (color, icon, border) = switch (_tone) {
      AppNoticeTone.error => (
        colors.error,
        Icons.cancel_outlined,
        colors.error,
      ),
      AppNoticeTone.warning => (
        colors.warning,
        Icons.warning_amber_rounded,
        colors.warning,
      ),
      AppNoticeTone.success => (
        colors.success,
        Icons.check_circle_outline,
        colors.success,
      ),
      AppNoticeTone.info => (colors.brand, Icons.info_outline, colors.line),
    };
    final trailing =
        action ??
        (onRetry == null
            ? null
            : AppButton(
                label: 'Reintentar',
                variant: AppButtonVariant.text,
                onPressed: onRetry,
              ));
    final type = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.smd,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: border, width: 2),
          borderRadius: BorderRadius.circular(context.shape.card),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 420;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: AppIcon(icon, size: 20, color: color),
                ),
                const SizedBox(width: AppSpacing.smd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null) ...[
                        Text(
                          title!,
                          style: type.titleSmall?.copyWith(
                            color: _tone == AppNoticeTone.info
                                ? colors.text
                                : color,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                      ],
                      Text(message, style: type.bodyMedium),
                      if (narrow && trailing != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        trailing,
                      ],
                    ],
                  ),
                ),
                if (!narrow && trailing != null) ...[
                  const SizedBox(width: AppSpacing.smd),
                  trailing,
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
