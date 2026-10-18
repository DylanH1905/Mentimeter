
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _tokenKey = 'access_token';
  static const _expiresAtKey = 'access_token_expires_at';
  static const _themeModeKey = 'theme_mode';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveSession({
    required String token,
    required DateTime expiresAt,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(
      key: _expiresAtKey,
      value: expiresAt.toUtc().toIso8601String(),
    );
  }

  Future<String?> getToken() {
    return _storage.read(key: _tokenKey);
  }

  Future<DateTime?> getExpiresAt() async {
    final value = await _storage.read(key: _expiresAtKey);

    if (value == null) return null;

    return DateTime.tryParse(value);
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _expiresAtKey);
  }

  Future<String?> getThemeMode() => _storage.read(key: _themeModeKey);

  Future<void> saveThemeMode(String mode) =>
      _storage.write(key: _themeModeKey, value: mode);
}
