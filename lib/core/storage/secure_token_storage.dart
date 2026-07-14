import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureTokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _accessTokenKey = 'access_token';
  final FlutterSecureStorage _storage;

  Future<String?> readToken() => _storage.read(key: _accessTokenKey);
  Future<void> saveToken(String token) =>
      _storage.write(key: _accessTokenKey, value: token);
  Future<void> deleteToken() => _storage.delete(key: _accessTokenKey);
}
