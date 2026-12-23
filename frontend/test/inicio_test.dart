import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soporte_front/main.dart';

void main() {
  testWidgets('ST-19.CA1: muestra que hay conexión', (tester) async {
    await tester.pumpWidget(SoporteApp(comprobar: () async {}));
    await tester.pumpAndSettle();
    expect(find.text('Conectado con el servidor'), findsOneWidget);
  });

  testWidgets('si falla, avisa y permite reintentar; cabe en celular', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var falla = true;
    await tester.pumpWidget(
      SoporteApp(comprobar: () async => falla ? throw Exception() : null),
    );
    await tester.pumpAndSettle();
    expect(find.text('No se pudo conectar con el servidor.'), findsOneWidget);
    falla = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Conectado con el servidor'), findsOneWidget);
  });
}
