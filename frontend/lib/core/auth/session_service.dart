import 'package:dio/dio.dart';

import 'token_store.dart';

const _soporteUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8001/api/soporte',
);
const _cchhUrl = String.fromEnvironment(
  'CCHH_API_BASE_URL',
  defaultValue: 'http://localhost:8000/api/v1',
);

/// Sesión con la cuenta de Capital Humano. Allá se entra, se renueva y se
/// cambia la contraseña; [api] es la de Soporte y usa el mismo token.
class SessionService {
  SessionService({
    this.store = const TokenStore(),
    HttpClientAdapter? adapter,
  }) {
    for (final dio in [api, _cchh, _login]) {
      if (adapter != null) dio.httpClientAdapter = adapter;
    }
    api.interceptors.add(_interceptor(api));
    _cchh.interceptors.add(_interceptor(_cchh));
  }

  static Dio _client(String baseUrl) => Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  final TokenStore store;
  final Dio api = _client(_soporteUrl);
  final Dio _cchh = _client(_cchhUrl);

  /// Sin token ni renovación: solo entrar y renovar.
  final Dio _login = _client(_cchhUrl);
  Tokens? _tokens;
  Future<void>? _refreshing;

  /// La sesión terminó sin que la persona lo pidiera.
  void Function()? onExpired;

  /// Hay una sesión guardada en este navegador.
  Future<bool> restore() async => (_tokens = await store.read()) != null;

  Future<void> login(String username, String password) async {
    final response = await _login.post<Map<String, dynamic>>(
      '/auth/login/',
      data: {'username': username, 'password': password},
    );
    await _save(response.data!);
  }

  Future<Map<String, dynamic>> me() async =>
      (await api.get<Map<String, dynamic>>('/yo/')).data!;

  Future<void> changePassword(String current, String next) => _cchh.post<void>(
    '/users/me/cambiar-contrasena/',
    data: {'contrasena_actual': current, 'contrasena_nueva': next},
  );

  Future<void> logout() async {
    _tokens = null;
    await store.clear();
  }

  Future<void> _save(Map<String, dynamic> json) async {
    final tokens = (
      access: json['access'] as String,
      refresh: json['refresh'] as String? ?? _tokens!.refresh,
    );
    _tokens = tokens;
    await store.write(tokens);
  }

  /// Renueva la sesión. Cada renovación invalida el token anterior, así que
  /// primero se revisa si otra pestaña ya la renovó.
  Future<void> _renew() async {
    final current = _tokens!;
    final saved = await store.read();
    if (saved == null ||
        tokenUserId(saved.access) != tokenUserId(current.access)) {
      // En otra pestaña se cerró la sesión o entró otra persona.
      _tokens = null;
      onExpired?.call();
      throw StateError('Sesión terminada en otra pestaña');
    }
    if (saved.refresh != current.refresh) {
      _tokens = saved;
      return;
    }
    try {
      final response = await _login.post<Map<String, dynamic>>(
        '/auth/refresh/',
        data: {'refresh': current.refresh},
      );
      // Si se cerró la sesión mientras tanto, no se revive.
      if (_tokens == current) await _save(response.data!);
    } on DioException catch (error) {
      // Solo el rechazo termina la sesión; una falla de red no.
      if (error.response?.statusCode == 401) {
        await logout();
        onExpired?.call();
      }
      rethrow;
    }
  }

  InterceptorsWrapper _interceptor(Dio dio) => InterceptorsWrapper(
    onRequest: (options, handler) {
      if (_tokens case final tokens?) {
        options.headers['Authorization'] = 'Bearer ${tokens.access}';
      }
      handler.next(options);
    },
    onError: (error, handler) async {
      final request = error.requestOptions;
      if (error.response?.statusCode != 401 ||
          _tokens == null ||
          request.extra['retried'] == true) {
        return handler.next(error);
      }
      try {
        // Varias respuestas 401 a la vez comparten una sola renovación.
        if (request.headers['Authorization'] == 'Bearer ${_tokens!.access}') {
          await (_refreshing ??= _renew().whenComplete(
            () => _refreshing = null,
          ));
        }
        request.extra['retried'] = true;
        handler.resolve(await dio.fetch<dynamic>(request));
      } on DioException catch (failure) {
        handler.next(failure);
      } on Object {
        handler.next(error);
      }
    },
  );
}
