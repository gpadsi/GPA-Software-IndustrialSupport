import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/session_controller.dart';
import '../../core/design_system/colors.dart';
import '../../core/design_system/spacing.dart';
import '../../core/widgets/app_button.dart';

/// Marco de la app con la cuenta en sesión. El listado llega con ST-5.
class HomePage extends ConsumerWidget {
  const HomePage({super.key, required this.user});
  final SessionUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = Theme.of(context).textTheme;
    final unit = user.unitName;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.smd,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(bottom: BorderSide(color: colors.line)),
              ),
              child: Row(
                spacing: AppSpacing.smd,
                children: [
                  Image.asset(
                    'lib/core/design_system/company-logo.png',
                    height: 44,
                    semanticLabel: 'Grupo GPA',
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: type.titleSmall),
                        Text(
                          [user.roleName, ?unit].join(' · '),
                          style: type.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppButton(
                    label: 'Cerrar sesión',
                    variant: AppButtonVariant.text,
                    onPressed: ref.read(sessionProvider.notifier).logout,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  Semantics(
                    header: true,
                    child: Text('Tickets', style: type.headlineMedium),
                  ),
                  Text(
                    unit == null
                        ? 'Aquí aparecerán los tickets de ambas unidades.'
                        : 'Aquí aparecerán los tickets de $unit.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
