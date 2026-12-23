import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_error.dart';
import 'session_service.dart';

/// La cuenta en sesión, con su rol y unidad en Soporte.
class SessionUser {
  SessionUser.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = '${json['first_name']} ${json['last_name']}'.trim(),
      role = json['role'] as String,
      roleName = json['role_name'] as String,
      unitName = (json['business_unit'] as Map?)?['name'] as String?;

  final String id;
  final String name;
  final String role;
  final String roleName;

  /// Null solo en un Administrador sin unidad.
  final String? unitName;
}

enum SessionStatus {
  restoring,
  signedOut,
  mustChangePassword,
  signedIn,
  unavailable,
}

class SessionState {
  const SessionState(this.status, {this.user, this.message, this.busy = false});
  final SessionStatus status;
  final SessionUser? user;

  /// Por qué no se pudo entrar o continuar.
  final String? message;
  final bool busy;
}

final sessionServiceProvider = Provider((ref) => SessionService());

final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

class SessionController extends Notifier<SessionState> {
  SessionService get _service => ref.read(sessionServiceProvider);

  @override
  SessionState build() {
    ref.watch(sessionServiceProvider).onExpired = () =>
        state = const SessionState(
          SessionStatus.signedOut,
          message: 'Tu sesión terminó. Inicia sesión nuevamente.',
        );
    Future.microtask(restore);
    return const SessionState(SessionStatus.restoring);
  }

  Future<void> restore() async {
    state = const SessionState(SessionStatus.restoring);
    if (await _service.restore()) {
      await _enter();
    } else {
      state = const SessionState(SessionStatus.signedOut);
    }
  }

  Future<void> login(String username, String password) async {
    state = const SessionState(SessionStatus.signedOut, busy: true);
    try {
      await _service.login(username.trim(), password);
    } on Object catch (error) {
      final response = error is DioException ? error.response : null;
      state = SessionState(
        SessionStatus.signedOut,
        message: switch (response?.statusCode) {
          401 =>
            'El usuario o la contraseña son incorrectos. Inténtalo de nuevo.',
          null =>
            'No se pudo validar tu cuenta. Intenta de nuevo en unos minutos.',
          _ => apiErrorMessage(error),
        },
      );
      return;
    }
    await _enter();
  }

  /// Con la sesión de Capital Humano abierta, pide la cuenta a Soporte.
  Future<void> _enter() async {
    try {
      final user = SessionUser.fromJson(await _service.me());
      state = SessionState(SessionStatus.signedIn, user: user);
    } on Object catch (error) {
      final message = apiErrorMessage(error);
      switch (apiErrorCode(error)) {
        case 'cambio_de_contrasena_requerido':
          state = const SessionState(SessionStatus.mustChangePassword);
        case 'sin_acceso':
          await _service.logout();
          state = SessionState(SessionStatus.signedOut, message: message);
        default:
          // Si la sesión ya terminó (onExpired), se queda en la entrada.
          if (state.status == SessionStatus.signedOut && !state.busy) return;
          state = SessionState(SessionStatus.unavailable, message: message);
      }
    }
  }

  /// Devuelve el error, o null si se cambió.
  Future<String?> changePassword(String current, String next) async {
    state = const SessionState(SessionStatus.mustChangePassword, busy: true);
    try {
      await _service.changePassword(current, next);
    } on Object catch (error) {
      if (state.status == SessionStatus.mustChangePassword) {
        state = const SessionState(SessionStatus.mustChangePassword);
      }
      return apiErrorMessage(error);
    }
    await _enter();
    return null;
  }

  Future<void> logout() async {
    await _service.logout();
    state = const SessionState(SessionStatus.signedOut);
  }
}
