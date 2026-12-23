import 'package:dio/dio.dart';

/// Se cambia por entorno con --dart-define=API_BASE_URL=...
final api = Dio(
  BaseOptions(
    baseUrl: const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:8001/api/soporte',
    ),
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
  ),
);
