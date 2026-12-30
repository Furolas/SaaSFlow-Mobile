import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'http/api_models.dart';

class TokenStore {
  const TokenStore();
  static const _storage = FlutterSecureStorage();
  static const _key = 'saasflow.accessToken';
  Future<String?> read() => _storage.read(key: _key);
  Future<void> write(String token) => _storage.write(key: _key, value: token);
  Future<void> delete() => _storage.delete(key: _key);
}

// Local expiry is a preflight check. The API verifies signature and revocation.
DateTime tokenExpiry(String token) {
  final parts = token.split('.');
  if (parts.length != 3 || parts.any((part) => part.isEmpty)) {
    throw const FormatException();
  }
  final claims = requiredValue<JsonObject>(
    jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))),
  );
  final seconds = requiredValue<int>(claims['exp']);
  if (seconds <= 0 || seconds > 8640000000000) throw const FormatException();
  return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
}
