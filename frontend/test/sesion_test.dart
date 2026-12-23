import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soporte_front/core/auth/session_service.dart';
import 'package:soporte_front/core/auth/session_controller.dart';
import 'package:soporte_front/core/auth/token_store.dart';
import 'package:soporte_front/main.dart';

class MemoryStore implements TokenStore {
  Tokens? value;
  @override
  Future<Tokens?> read() async => value;
  @override
  Future<void> write(Tokens tokens) async => value = tokens;
  @override
  Future<void> clear() async => value = null;
}

/// Responde como Capital Humano y Soporte, según la ruta.
class Servers implements HttpClientAdapter {
  final calls = <String>[];
  final routes = <String, (int, Object) Function(RequestOptions)>{
    '/auth/login/': (_) => (200, {'access': 'a1', 'refresh': 'r1'}),
    '/yo/': (_) => (200, ana),
  };
  static const ana = {
    'id': '1',
    'first_name': 'Ana',
    'last_name': 'Prueba',
    'role': 'technician',
    'role_name': 'Técnico',
    'business_unit': {'code': 'TS', 'name': 'Technical Services'},
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    calls.add(options.path);
    final (status, body) = routes[options.path]!(options);
    if (status == 0) {
      throw DioException.connectionError(requestOptions: options, reason: '');
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Servers servers;
  late MemoryStore store;
  late SessionService service;

  setUp(() {
    servers = Servers();
    store = MemoryStore();
    service = SessionService(store: store, adapter: servers);
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800); // celular
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionServiceProvider.overrideWithValue(service)],
        child: const SoporteApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> login(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), 'ana');
    await tester.enterText(find.byType(TextField).at(1), 'clave');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
  }

  testWidgets('ST-1.CA1/CA6: entra y ve su nombre, rol y unidad', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe tu usuario.'), findsOneWidget);
    expect(servers.calls, isEmpty);
    await login(tester);
    expect(find.text('Ana Prueba'), findsOneWidget);
    expect(find.text('Técnico · Technical Services'), findsOneWidget);
    expect(store.value?.refresh, 'r1');
  });

  testWidgets('ST-1.CA2: sin acceso no entra ni guarda la sesión', (
    tester,
  ) async {
    servers.routes['/yo/'] = (_) =>
        (403, {'detail': 'Tu cuenta no tiene acceso', 'code': 'sin_acceso'});
    await open(tester);
    await login(tester);
    expect(find.text('Tu cuenta no tiene acceso'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
    expect(store.value, isNull);
  });

  testWidgets('ST-1.CA3: credenciales incorrectas, bloqueo y sin respuesta', (
    tester,
  ) async {
    await open(tester);
    for (final (status, body, text) in [
      (401, {'detail': 'x'}, 'El usuario o la contraseña son incorrectos'),
      (
        403,
        {'detail': 'Cuenta bloqueada temporalmente. Intenta en 15 minutos.'},
        'Intenta en 15 minutos',
      ),
      (0, <String, String>{}, 'No se pudo validar tu cuenta'),
    ]) {
      servers.routes['/auth/login/'] = (_) => (status, body);
      await login(tester);
      expect(find.textContaining(text), findsOneWidget);
    }
  });

  testWidgets('ST-1.CA4: no continúa hasta cambiar la contraseña', (
    tester,
  ) async {
    var pending = true;
    servers.routes['/yo/'] = (_) => pending
        ? (403, {'detail': '', 'code': 'cambio_de_contrasena_requerido'})
        : (200, Servers.ana);
    await open(tester);
    await login(tester);
    expect(find.text('Cambia tu contraseña'), findsOneWidget);

    Future<void> save(String next, String confirmation) async {
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'clave');
      await tester.enterText(fields.at(1), next);
      await tester.enterText(fields.at(2), confirmation);
      await tester.ensureVisible(find.text('Guardar contraseña'));
      await tester.tap(find.text('Guardar contraseña'));
      await tester.pumpAndSettle();
    }

    await save('nueva', 'otra');
    expect(find.textContaining('no coincide'), findsOneWidget);
    servers.routes['/users/me/cambiar-contrasena/'] = (_) => (
      400,
      {
        'contrasena_nueva': ['No puede ser tu RFC.'],
      },
    );
    await save('nueva', 'nueva');
    expect(find.text('No puede ser tu RFC.'), findsOneWidget);
    servers.routes['/users/me/cambiar-contrasena/'] = (_) {
      pending = false;
      return (200, {});
    };
    await save('nueva', 'nueva');
    expect(find.text('Ana Prueba'), findsOneWidget);
  });

  testWidgets('ST-1.CA5: al cerrar sesión vuelve a pedir credenciales', (
    tester,
  ) async {
    store.value = (access: 'a1', refresh: 'r1');
    await open(tester);
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar'), findsOneWidget);
    expect(store.value, isNull);
  });

  testWidgets('si el servidor no responde, conserva la sesión y reintenta', (
    tester,
  ) async {
    store.value = (access: 'a1', refresh: 'r1');
    servers.routes['/yo/'] = (_) => (503, {'detail': 'Sin servicio'});
    await open(tester);
    expect(find.text('Sin servicio'), findsOneWidget);
    servers.routes['/yo/'] = (_) => (200, Servers.ana);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Prueba'), findsOneWidget);
  });

  group('ST-1.CA5: renovación', () {
    setUp(() async {
      store.value = (access: 'viejo', refresh: 'r1');
      await service.restore();
      servers.routes['/yo/'] = (request) =>
          request.headers['Authorization'] == 'Bearer nuevo'
          ? (200, Servers.ana)
          : (401, {});
      servers.routes['/auth/refresh/'] = (_) =>
          (200, {'access': 'nuevo', 'refresh': 'r2'});
    });

    test('se renueva sola, una vez para varias peticiones', () async {
      await Future.wait([service.me(), service.me(), service.me()]);
      expect(servers.calls.where((c) => c == '/auth/refresh/'), hasLength(1));
      expect(store.value, (access: 'nuevo', refresh: 'r2'));
    });

    test('usa la que ya renovó otra pestaña', () async {
      store.value = (access: 'nuevo', refresh: 'r2');
      await service.me();
      expect(servers.calls, isNot(contains('/auth/refresh/')));
    });

    test('si se rechaza, termina; si falla la red, se conserva', () async {
      var expired = false;
      service.onExpired = () => expired = true;
      servers.routes['/auth/refresh/'] = (_) => (0, {});
      await expectLater(service.me(), throwsA(isA<DioException>()));
      expect((expired, store.value?.refresh), (false, 'r1'));
      servers.routes['/auth/refresh/'] = (_) => (401, {});
      await expectLater(service.me(), throwsA(isA<DioException>()));
      expect((expired, store.value), (true, null));
    });

    test('si entró otra persona en otra pestaña, no toma su sesión', () async {
      String token(String id) =>
          'x.${base64Url.encode(utf8.encode('{"user_id":"$id"}'))}.x';
      store.value = (access: token('ana'), refresh: 'r1');
      await service.restore();
      store.value = (access: token('luis'), refresh: 'r9');
      await expectLater(service.me(), throwsA(isA<DioException>()));
      expect(store.value?.refresh, 'r9');
    });
  });
}
