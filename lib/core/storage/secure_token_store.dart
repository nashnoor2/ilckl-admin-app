import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../utils/jwt_utils.dart';

class StoredIlcklTokens {
  const StoredIlcklTokens({
    this.accessToken,
    this.refreshToken,
    this.expiresAt,
    this.userId,
    this.email,
  });

  final String? accessToken;
  final String? refreshToken;
  final DateTime? expiresAt;
  final String? userId;
  final String? email;

  /// Returns stored Supabase Auth UUID (`user.id`), falling back to the JWT
  /// `sub` claim strictly for UI display/copy convenience.
  String? get resolvedUserId =>
      (userId != null && userId!.isNotEmpty)
          ? userId
          : JwtUtils.extractSub(accessToken);

  String? get resolvedEmail =>
      (email != null && email!.isNotEmpty)
          ? email
          : JwtUtils.extractEmail(accessToken);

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

  static const String _keyIlcklAccessToken = 'ilckl_access_token';
  static const String _keyIlcklRefreshToken = 'ilckl_refresh_token';
  static const String _keyIlcklExpiresAt = 'ilckl_token_expires_at';
  static const String _keyIlcklUserId = 'ilckl_user_id';
  static const String _keyIlcklUserEmail = 'ilckl_user_email';

  Future<StoredIlcklTokens> readIlcklTokens() async {
    final results = await Future.wait([
      _storage.read(key: _keyIlcklAccessToken),
      _storage.read(key: _keyIlcklRefreshToken),
      _storage.read(key: _keyIlcklExpiresAt),
      _storage.read(key: _keyIlcklUserId),
      _storage.read(key: _keyIlcklUserEmail),
    ]);
    return StoredIlcklTokens(
      accessToken: results[0],
      refreshToken: results[1],
      expiresAt: results[2] == null ? null : DateTime.tryParse(results[2]!),
      userId: results[3],
      email: results[4],
    );
  }

  Future<void> writeIlcklTokens({
    required String accessToken,
    required String refreshToken,
    required int expiresInSeconds,
    String? userId,
    String? email,
  }) async {
    final expiresAt =
        DateTime.now().toUtc().add(Duration(seconds: expiresInSeconds));
    await Future.wait([
      _storage.write(key: _keyIlcklAccessToken, value: accessToken),
      _storage.write(key: _keyIlcklRefreshToken, value: refreshToken),
      _storage.write(
        key: _keyIlcklExpiresAt,
        value: expiresAt.toIso8601String(),
      ),
      if (userId != null && userId.isNotEmpty)
        _storage.write(key: _keyIlcklUserId, value: userId),
      if (email != null && email.isNotEmpty)
        _storage.write(key: _keyIlcklUserEmail, value: email),
    ]);
  }

  Future<void> clearIlcklTokens() async {
    await Future.wait([
      _storage.delete(key: _keyIlcklAccessToken),
      _storage.delete(key: _keyIlcklRefreshToken),
      _storage.delete(key: _keyIlcklExpiresAt),
      _storage.delete(key: _keyIlcklUserId),
      _storage.delete(key: _keyIlcklUserEmail),
    ]);
  }
}
