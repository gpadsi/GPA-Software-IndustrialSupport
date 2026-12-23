import 'package:dio/dio.dart';

/// El código propio que manda el servidor (`{detail, code}`), si lo hay.
String? apiErrorCode(Object error) {
  final data = error is DioException ? error.response?.data : null;
  return data is Map && data['code'] is String ? data['code'] as String : null;
}

/// El mensaje para la persona: el del servidor cuando trae uno en español, o
/// uno general.
String apiErrorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      if (data['detail'] is String) return data['detail'] as String;
      // Validación: {campo: [mensajes]}
      final messages = [
        for (final value in data.values)
          if (value is List) ...value.whereType<String>(),
      ];
      if (messages.isNotEmpty) return messages.join(' ');
    }
    if (error.response == null) {
      return 'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.';
    }
  }
  return 'No pudimos completar la solicitud. Inténtalo de nuevo.';
}
