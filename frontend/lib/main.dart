import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/auth/session_controller.dart';
import 'core/design_system/spacing.dart';
import 'core/design_system/theme.dart';
import 'core/widgets/app_button.dart';
import 'core/widgets/app_notice.dart';
import 'features/auth/auth_frame.dart';
import 'features/auth/change_password_page.dart';
import 'features/auth/login_page.dart';
import 'features/tickets/home_page.dart';

void main() => runApp(const ProviderScope(child: SoporteApp()));

class SoporteApp extends ConsumerWidget {
  const SoporteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Soporte Técnico',
      theme: AppTheme.light,
      locale: const Locale('es', 'MX'),
      supportedLocales: const [Locale('es', 'MX')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: switch (session.status) {
        SessionStatus.restoring => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(semanticsLabel: 'Cargando'),
          ),
        ),
        SessionStatus.signedOut => const LoginPage(),
        SessionStatus.mustChangePassword => const ChangePasswordPage(),
        SessionStatus.signedIn => HomePage(user: session.user!),
        SessionStatus.unavailable => _Unavailable(message: session.message!),
      },
    );
  }
}

/// La sesión sigue guardada, pero un servidor no respondió.
class _Unavailable extends ConsumerWidget {
  const _Unavailable({required this.message});
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.read(sessionProvider.notifier);
    return AuthFrame(
      title: 'Sin conexión',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          AppNotice(message: message),
          AppButton(
            label: 'Reintentar',
            onPressed: session.restore,
            expand: true,
          ),
          AppButton(
            label: 'Cerrar sesión',
            variant: AppButtonVariant.text,
            onPressed: session.logout,
          ),
        ],
      ),
    );
  }
}
