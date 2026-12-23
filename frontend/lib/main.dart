import 'package:flutter/material.dart';

import 'core/design_system/colors.dart';
import 'core/design_system/spacing.dart';
import 'core/design_system/theme.dart';
import 'core/network/api.dart';

void main() => runApp(SoporteApp(comprobar: () => api.get<void>('/salud/')));

class SoporteApp extends StatelessWidget {
  const SoporteApp({super.key, required this.comprobar});

  /// Falla si el servidor no responde.
  final Future<void> Function() comprobar;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Soporte Técnico',
    theme: AppTheme.light,
    home: InicioPage(comprobar: comprobar),
  );
}

/// Pantalla provisional: comprueba la conexión. La reemplaza el inicio de
/// sesión (ST-1).
class InicioPage extends StatefulWidget {
  const InicioPage({super.key, required this.comprobar});
  final Future<void> Function() comprobar;

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  late Future<void> _estado = widget.comprobar();

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final colores = Theme.of(context).extension<AppColors>()!;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            spacing: AppSpacing.md,
            children: [
              Image.asset(
                'lib/core/design_system/company-logo.png',
                width: 200,
                semanticLabel: 'Grupo GPA',
              ),
              Text('Soporte Técnico', style: texto.headlineMedium),
              FutureBuilder(
                future: _estado,
                builder: (context, s) {
                  if (s.connectionState != ConnectionState.done) {
                    return const Text('Conectando con el servidor…');
                  }
                  if (!s.hasError) {
                    return const Text('Conectado con el servidor');
                  }
                  return Column(
                    spacing: AppSpacing.md,
                    children: [
                      Text(
                        'No se pudo conectar con el servidor.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colores.error),
                      ),
                      FilledButton(
                        onPressed: () => setState(() {
                          _estado = widget.comprobar();
                        }),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
