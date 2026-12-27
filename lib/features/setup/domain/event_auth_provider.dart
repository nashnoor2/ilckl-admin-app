import '../../../core/storage/secure_token_store.dart';

enum EventAuthMode {
  apiKey,
  /// Reserved extension point for future Clerk session JWT support.
  clerkJwt,
}

/// Auth abstraction for `det-event` so Clerk JWT can replace or sit alongside
/// revocable `detevt_*` API keys without modifying feature repositories.
abstract class EventAuthProvider {
  EventAuthMode get mode;
  Future<String?> getBearerToken();
  Future<void> clear();
}

class ApiKeyEventAuthProvider implements EventAuthProvider {
  ApiKeyEventAuthProvider(this._tokenStore);

  final SecureTokenStore _tokenStore;

  @override
  EventAuthMode get mode => EventAuthMode.apiKey;

  @override
  Future<String?> getBearerToken() => _tokenStore.readDetEventToken();

  Future<void> saveApiKey(String key) => _tokenStore.writeDetEventToken(key);

  @override
  Future<void> clear() => _tokenStore.clearDetEventToken();
}
