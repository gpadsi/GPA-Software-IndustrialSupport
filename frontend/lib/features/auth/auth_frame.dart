import 'package:flutter/material.dart';

import '../../core/design_system/colors.dart';
import '../../core/design_system/spacing.dart';

/// Marco de las pantallas previas a entrar: logo, título y una columna.
class AuthFrame extends StatelessWidget {
  const AuthFrame({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'lib/core/design_system/company-logo.png',
                    height: 104,
                    semanticLabel: 'Grupo GPA',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'SOPORTE TÉCNICO',
                    textAlign: TextAlign.center,
                    style: type.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: type.headlineMedium?.copyWith(
                        color: context.colors.brand,
                      ),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(subtitle!, style: type.bodyLarge),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
