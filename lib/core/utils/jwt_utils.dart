import 'dart:convert';

/// Display-only JWT payload helpers used solely as a fallback to surface the
/// signed-in user's Supabase Auth UUID (`sub`) for copy/paste UUID binding.
/// Never used for signature verification, trust, or authorization decisions.
class JwtUtils {
  JwtUtils._();

  static Map<String, dynamic>? decodePayloadUnsafe(String? jwt) {
    if (jwt == null || jwt.trim().isEmpty) return null;
    final parts = jwt.trim().split('.');
    if (parts.length != 3) return null;
    try {
      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(decoded);
      if (map is Map<String, dynamic>) return map;
      if (map is Map) return Map<String, dynamic>.from(map);
    } catch (_) {
      return null;
    }
    return null;
  }

  static String? extractSub(String? jwt) {
    final sub = decodePayloadUnsafe(jwt)?['sub']?.toString().trim();
    return (sub == null || sub.isEmpty) ? null : sub;
  }

  static String? extractEmail(String? jwt) {
    final email = decodePayloadUnsafe(jwt)?['email']?.toString().trim();
    return (email == null || email.isEmpty) ? null : email;
  }
}
