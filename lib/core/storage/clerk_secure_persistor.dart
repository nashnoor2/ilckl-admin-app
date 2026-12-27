import 'dart:async';
import 'dart:convert';

import 'package:clerk_auth/clerk_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted `clerk_auth` [Persistor] backed by Android Keystore / iOS Keychain.
class ClerkSecurePersistor implements Persistor {
  ClerkSecurePersistor([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  final FlutterSecureStorage _storage;
  static const String _prefix = 'clerk_auth_';

  @override
  Future<void> initialize() async {}

  @override
  void terminate() {}

  @override
  FutureOr<T?> read<T>(String key) async {
    final raw = await _storage.read(key: '$_prefix$key');
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is T) return decoded;
    } catch (_) {
      if (T == String) return raw as T;
    }
    return null;
  }

  @override
  FutureOr<void> write<T>(String key, T value) async {
    await _storage.write(
      key: '$_prefix$key',
      value: jsonEncode(value),
    );
  }

  @override
  FutureOr<void> delete(String key) async {
    await _storage.delete(key: '$_prefix$key');
  }
}
