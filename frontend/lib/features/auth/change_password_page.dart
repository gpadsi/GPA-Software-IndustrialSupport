import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/session_controller.dart';
import '../../core/design_system/spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_notice.dart';
import '../../core/widgets/app_text_field.dart';
import 'auth_frame.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});
  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirmation = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (ref.read(sessionProvider).busy) return;
    final error = _current.text.isEmpty || _next.text.isEmpty
        ? 'Escribe tu contraseña actual y una nueva.'
        : _next.text != _confirmation.text
        ? 'La confirmación no coincide con la contraseña nueva.'
        : null;
    setState(() => _error = error);
    if (error != null) return;
    final failure = await ref
        .read(sessionProvider.notifier)
        .changePassword(_current.text, _next.text);
    if (mounted) setState(() => _error = failure);
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(sessionProvider.select((s) => s.busy));
    return AuthFrame(
      title: 'Cambia tu contraseña',
      subtitle: 'Tienes un cambio pendiente. Al guardarla cambia también en Capital Humano. No puede ser tu RFC.',
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            AppTextField(
              label: 'Contraseña actual',
              controller: _current,
              obscureText: true,
              enabled: !busy,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.next,
            ),
            AppTextField(
              label: 'Contraseña nueva',
              controller: _next,
              obscureText: true,
              enabled: !busy,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
            ),
            AppTextField(
              label: 'Confirmar contraseña nueva',
              controller: _confirmation,
              obscureText: true,
              enabled: !busy,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
            ),
            if (_error case final error?) AppNotice(message: error),
            AppButton(
              label: 'Guardar contraseña',
              isLoading: busy,
              onPressed: _save,
              expand: true,
            ),
            AppButton(
              label: 'Cerrar sesión',
              variant: AppButtonVariant.text,
              onPressed: busy
                  ? null
                  : ref.read(sessionProvider.notifier).logout,
            ),
          ],
        ),
      ),
    );
  }
}
