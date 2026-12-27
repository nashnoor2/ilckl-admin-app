import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted token storage backed by Android Keystore / iOS Keychain.
class SecureTokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  final FlutterSecureStorage _storage;

  static const String _keyDetEventToken = 'det_event_token';
  static const String _keyIlcklAccessToken = 'ilckl_access_token';
  static const String _keyIlcklRefreshToken = 'ilckl_refresh_token';
  static const String _keyIlcklExpiresAt = 'ilckl_token_expires_at';

  Future<String?> readDetEventToken() => _storage.read(key: _keyDetEventToken);

  Future<void> writeDetEventToken(String token) =>
      _storage.write(key: _keyDetEventToken, value: token.trim());

  Future<void> clearDetEventToken() => _storage.delete(key: _keyDetEventToken);

  Future<({String? accessToken, String? refreshToken, DateTime? expiresAt})>
      readIlcklTokens() async {
    final access = await _storage.read(key: _keyIlcklAccessToken);
    final refresh = await _storage.read(key: _keyIlcklRefreshToken);
    final expRaw = await _storage.read(key: _keyIlcklExpiresAt);
    final exp = expRaw == null ? null : DateTime.tryParse(expRaw);
    return (accessToken: access, refreshToken: refresh, expiresAt: exp);
  }

  Future<void> writeIlcklTokens({
    required String accessToken,
    required String refreshToken,
    required int expiresInSeconds,
  }) async {
    final expiresAt = DateTime.now().toUtc().add(Duration(seconds: expiresInSeconds));
    await Future.wait([
      _storage.write(key: _keyIlcklAccessToken, value: accessToken),
      _storage.write(key: _keyIlcklRefreshToken, value: refreshToken),
      _storage.write(key: _keyIlcklExpiresAt, value: expiresAt.toIso8601String()),
    ]);
  }

  Future<void> clearIlcklTokens() async {
    await Future.wait([
      _storage.delete(key: _keyIlcklAccessToken),
      _storage.delete(key: _keyIlcklRefreshToken),
      _storage.delete(key: _keyIlcklExpiresAt),
    ]);
  }
}
