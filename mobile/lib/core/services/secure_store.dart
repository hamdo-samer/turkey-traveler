import 'package:flutter_secure_storage/flutter_secure_storage.dart';
class SecureStore {
  SecureStore._();
  static const _storage = FlutterSecureStorage();
  static const accessTokenKey = 'access_token';
  static const refreshTokenKey = 'refresh_token';
  static Future<String?> accessToken() => _storage.read(key: accessTokenKey);
  static Future<void> saveTokens(String access, String refresh) async {
    await _storage.write(key: accessTokenKey, value: access);
    await _storage.write(key: refreshTokenKey, value: refresh);
  }
  static Future<String?> refreshToken() => _storage.read(key: refreshTokenKey);
  static Future<void> clear() async => _storage.deleteAll();
}
