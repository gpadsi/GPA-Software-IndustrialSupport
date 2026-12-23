import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Los tokens que entrega Capital Humano.
typedef Tokens = ({String access, String refresh});

/// La cuenta a la que pertenece un token.
String? tokenUserId(String access) {
  try {
    final payload = base64Url.normalize(access.split('.')[1]);
    final claims = jsonDecode(utf8.decode(base64Url.decode(payload))) as Map;
    return claims['user_id'] as String?;
  } on Object {
    return null;
  }
}

class TokenStore {
  const TokenStore();
  static const _storage = FlutterSecureStorage();
  // Propia: en el servidor comparte dominio, y almacenamiento, con Capital Humano.
  static const _key = 'gpa_soporte_session';

  Future<Tokens?> read() async {
    final saved = await _storage.read(key: _key);
    if (saved == null) return null;
    try {
      final json = jsonDecode(saved) as Map<String, dynamic>;
      return (
        access: json['access'] as String,
        refresh: json['refresh'] as String,
      );
    } on Object {
      await clear();
      return null;
    }
  }

  Future<void> write(Tokens tokens) => _storage.write(
    key: _key,
    value: jsonEncode({'access': tokens.access, 'refresh': tokens.refresh}),
  );

  Future<void> clear() => _storage.delete(key: _key);
}
