import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StoredSupabaseTokens {
  const StoredSupabaseTokens({
    this.accessToken,
    this.refreshToken,
    this.expiresAt,
    this.email,
  });

  final String? accessToken;
  final String? refreshToken;
  final DateTime? expiresAt;
  final String? email;

  bool get hasAccessToken => accessToken != null && accessToken!.isNotEmpty;
}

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

  static const String _keyAccessToken = 'ilckl_access_token';
  static const String _keyRefreshToken = 'ilckl_refresh_token';
  static const String _keyExpiresAt = 'ilckl_token_expires_at';
  static const String _keyEmail = 'ilckl_user_email';

  Future<StoredSupabaseTokens> readSupabaseTokens() async {
    final results = await Future.wait([
      _storage.read(key: _keyAccessToken),
      _storage.read(key: _keyRefreshToken),
      _storage.read(key: _keyExpiresAt),
      _storage.read(key: _keyEmail),
    ]);
    return StoredSupabaseTokens(
      accessToken: results[0],
      refreshToken: results[1],
      expiresAt: results[2] == null ? null : DateTime.tryParse(results[2]!),
      email: results[3],
    );
  }

  Future<void> writeSupabaseTokens({
    required String accessToken,
    required String refreshToken,
    required int expiresInSeconds,
    String? email,
  }) async {
    final expiresAt =
        DateTime.now().toUtc().add(Duration(seconds: expiresInSeconds));
    await Future.wait([
      _storage.write(key: _keyAccessToken, value: accessToken),
      _storage.write(key: _keyRefreshToken, value: refreshToken),
      _storage.write(key: _keyExpiresAt, value: expiresAt.toIso8601String()),
      if (email != null && email.isNotEmpty)
        _storage.write(key: _keyEmail, value: email),
    ]);
  }

  Future<void> clearSupabaseTokens() async {
    await Future.wait([
      _storage.delete(key: _keyAccessToken),
      _storage.delete(key: _keyRefreshToken),
      _storage.delete(key: _keyExpiresAt),
      _storage.delete(key: _keyEmail),
      // Remove legacy UUID key if upgrading from v1.x.
      _storage.delete(key: 'ilckl_user_id'),
    ]);
  }
}
