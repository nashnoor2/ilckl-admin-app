/// Active authentication provider for `det-event` (`events.ilckl.org.my/api/v1`).
///
/// Mutually exclusive per device:
/// - [supabaseJwt]: Unified ILCKL Supabase login (primary — also authenticates
///   against `admin.ilckl.org.my/api/v1`).
/// - [clerkJwt]: Clerk Email OTP login (secondary — `det-event` only).
enum EventAuthMode {
  supabaseJwt,
  clerkJwt,
}

abstract class EventAuthProvider {
  EventAuthMode get mode;
  Future<String?> getBearerToken();
  Future<void> clear();
}
