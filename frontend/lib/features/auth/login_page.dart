import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/session_controller.dart';
import '../../core/design_system/colors.dart';
import '../../core/design_system/spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_notice.dart';
import '../../core/widgets/app_text_field.dart';
import 'auth_frame.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _visible = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (ref.read(sessionProvider).busy || !_form.currentState!.validate()) {
      return;
    }
    await ref
        .read(sessionProvider.notifier)
        .login(_username.text, _password.text);
    TextInput.finishAutofillContext(shouldSave: false);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    return AuthFrame(
      title: 'Iniciar sesión',
      subtitle: 'Usa tu usuario y contraseña de Capital Humano.',
      child: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUnfocus,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.mdl,
            children: [
              AppTextField(
                label: 'Usuario',
                controller: _username,
                autofocus: true,
                isRequired: true,
                enabled: !session.busy,
                autofillHints: const [AutofillHints.username],
                textInputAction: TextInputAction.next,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Escribe tu usuario.'
                    : null,
              ),
              AppTextField(
                label: 'Contraseña',
                controller: _password,
                isRequired: true,
                enabled: !session.busy,
                obscureText: !_visible,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: (value) => value == null || value.isEmpty
                    ? 'Escribe tu contraseña.'
                    : null,
                suffixIcon: IconButton(
                  tooltip: _visible
                      ? 'Ocultar contraseña'
                      : 'Mostrar contraseña',
                  onPressed: () => setState(() => _visible = !_visible),
                  icon: AppIcon(
                    _visible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              if (session.message case final message?)
                AppNotice(message: message),
              AppButton(
                label: 'Entrar',
                onPressed: _submit,
                isLoading: session.busy,
                expand: true,
              ),
              Text(
                '¿No puedes entrar? Pide a Capital Humano que revise tu cuenta o tu acceso a Soporte Técnico.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.colors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
