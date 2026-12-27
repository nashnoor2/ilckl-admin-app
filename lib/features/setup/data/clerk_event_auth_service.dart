import 'package:clerk_auth/clerk_auth.dart' as clerk;

import '../../../core/storage/clerk_secure_persistor.dart';

/// Extracts a human-readable message from [clerk.ClerkError], avoiding the raw
/// `'{arg} (ERROR RECEIVED FROM SERVER)'` template stored in [error.message].
String formatClerkError(clerk.ClerkError error) {
  final arg = error.argument?.trim();
  if (arg != null && arg.isNotEmpty) {
    return arg;
  }
  return error.toString();
}

class ClerkAuthSnapshot {
  const ClerkAuthSnapshot({
    required this.isSignedIn,
    this.email,
    this.fullName,
    this.userId,
  });

  final bool isSignedIn;
  final String? email;
  final String? fullName;
  final String? userId;
}

/// Manages Clerk Email OTP (`email_code`) authentication and automatic
/// short-lived session JWT retrieval/refresh for `det-event`.
class ClerkEventAuthService {
  ClerkEventAuthService(this._persistor);

  final clerk.Persistor _persistor;
  clerk.Auth? _auth;
  String? _initializedKey;

  Future<clerk.Auth> _ensureInitialized(String publishableKey) async {
    final trimmed = publishableKey.trim();
    if (_auth != null && _initializedKey == trimmed) {
      return _auth!;
    }

    _auth?.terminate();
    final auth = clerk.Auth(
      config: clerk.AuthConfig(
        publishableKey: trimmed,
        persistor: _persistor,
        sessionTokenPolling: false,
        httpConnectionTimeout: const Duration(seconds: 5),
        telemetryPeriod: Duration.zero,
        clientRefreshPeriod: Duration.zero,
      ),
    );
    await auth.initialize();
    _auth = auth;
    _initializedKey = trimmed;
    return auth;
  }

  /// Matches `clerk_auth`'s internal `_kClientKey = r'$client'`.
  static const String clientPersistorKey = r'$client';

  /// Fast check before hitting Clerk network endpoints on app startup.
  /// Checks the in-memory session first to avoid racing `clerk_auth`'s
  /// unawaited persistor write immediately after sign-in.
  Future<bool> hasPersistedClient() async {
    if (_auth?.user != null) return true;
    final cached = await _persistor.read<Object?>(clientPersistorKey);
    return cached != null;
  }

  Future<ClerkAuthSnapshot> currentSnapshot(String publishableKey) async {
    final auth = await _ensureInitialized(publishableKey);
    final user = auth.user;
    if (user == null) {
      return const ClerkAuthSnapshot(isSignedIn: false);
    }
    return ClerkAuthSnapshot(
      isSignedIn: true,
      userId: user.id,
      email: user.email,
      fullName: user.name.trim().isEmpty ? null : user.name.trim(),
    );
  }

  Future<void> sendEmailCode({
    required String publishableKey,
    required String email,
    bool resetExisting = false,
  }) async {
    final auth = await _ensureInitialized(publishableKey);
    if (resetExisting) {
      await auth.resetClient();
    }
    await auth.attemptSignIn(
      strategy: clerk.Strategy.emailCode,
      identifier: email.trim().toLowerCase(),
    );
  }

  Future<ClerkAuthSnapshot> verifyEmailCode({
    required String publishableKey,
    required String email,
    required String code,
  }) async {
    final auth = await _ensureInitialized(publishableKey);
    await auth.attemptSignIn(
      strategy: clerk.Strategy.emailCode,
      identifier: email.trim().toLowerCase(),
      code: code.trim(),
    );
    final user = auth.user;
    if (user == null) {
      throw const clerk.ClerkError(
        code: clerk.ClerkErrorCode.noSessionTokenRetrieved,
        message: 'Verification incomplete. Please double-check the code and retry.',
      );
    }
    return ClerkAuthSnapshot(
      isSignedIn: true,
      userId: user.id,
      email: user.email,
      fullName: user.name.trim().isEmpty ? null : user.name.trim(),
    );
  }

  /// Returns a fresh Clerk session JWT (refreshed automatically if expired).
  Future<String?> getSessionJwt(String publishableKey) async {
    final auth = await _ensureInitialized(publishableKey);
    if (auth.user == null) return null;
    try {
      final token = await auth.sessionToken();
      return token.jwt;
    } catch (_) {
      return null;
    }
  }

  Future<void> signOut(String publishableKey) async {
    final auth = await _ensureInitialized(publishableKey);
    await auth.signOut();
    await _persistor.delete(clientPersistorKey);
  }

  void dispose() {
    _auth?.terminate();
    _auth = null;
    _initializedKey = null;
  }

  static ClerkEventAuthService createDefault() {
    return ClerkEventAuthService(ClerkSecurePersistor());
  }
}
