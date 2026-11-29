import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists access & refresh tokens securely using OS Keychain / Keystore.
class TokenStorage {
  TokenStorage._();

  static final TokenStorage instance = TokenStorage._();
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _accessKey = 'fc_access_token';
  static const _refreshKey = 'fc_refresh_token';

  /// Bypasses OS keychain channels when running in headless widget tests.
  static bool useMemoryOnly = false;
  static String? _memAccess;
  static String? _memRefresh;

  Future<String?> readAccessToken() async {
    if (useMemoryOnly) return _memAccess;
    try {
      return await _storage.read(key: _accessKey);
    } catch (_) {
      return _memAccess;
    }
  }

  Future<String?> readRefreshToken() async {
    if (useMemoryOnly) return _memRefresh;
    try {
      return await _storage.read(key: _refreshKey);
    } catch (_) {
      return _memRefresh;
    }
  }

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    _memAccess = accessToken;
    if (refreshToken != null) _memRefresh = refreshToken;
    if (useMemoryOnly) return;
    try {
      await _storage.write(key: _accessKey, value: accessToken);
      if (refreshToken != null) {
        await _storage.write(key: _refreshKey, value: refreshToken);
      }
    } catch (_) {}
  }

  Future<void> clear() async {
    _memAccess = null;
    _memRefresh = null;
    if (useMemoryOnly) return;
    try {
      await _storage.delete(key: _accessKey);
      await _storage.delete(key: _refreshKey);
    } catch (_) {}
  }
}
