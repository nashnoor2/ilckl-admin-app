/// Signed-in DET Event user and server-verified role from `GET /api/v1/me`.
///
/// Matches the updated `det-event` dual-auth contract:
/// ```json
/// {
///   "data": {
///     "provider": "supabase",
///     "user_id": "<supabase-sub-uuid>",
///     "clerk_user_id": null,
///     "supabase_user_id": "<supabase-sub-uuid>",
///     "email": "user@ilckl.org",
///     "display_name": "Full Name",
///     "role": "admin",
///     "role_source": "supabase_sync",
///     "supabase_admin_level": 2,
///     "is_supabase_admin": true
///   }
/// }
/// ```
class DetEventUser {
  const DetEventUser({
    required this.provider,
    required this.userId,
    this.clerkUserId,
    this.supabaseUserId,
    this.email,
    this.displayName,
    required this.role,
    this.roleSource,
    this.supabaseAdminLevel,
    this.isSupabaseAdmin = false,
  });

  final String provider; // 'supabase' | 'clerk'
  final String userId;
  final String? clerkUserId;
  final String? supabaseUserId;
  final String? email;
  final String? displayName;
  final String role; // 'admin' | 'staff' | 'member' | 'participant'
  final String? roleSource; // 'local' | 'supabase_sync' | 'env'
  final int? supabaseAdminLevel; // 1 | 2 | 3 | null
  final bool isSupabaseAdmin;

  /// Always trusts the server's resolved `role` (respecting local overrides
  /// and demotions away from `is_admin ∈ {1, 2, 3}`).
  bool get isAdmin => role.trim().toLowerCase() == 'admin';
  bool get isStaff => role.trim().toLowerCase() == 'staff';
  bool get isStaffOrAdmin => isAdmin || isStaff;

  bool get isMemberOrParticipant {
    final lower = role.trim().toLowerCase();
    return lower == 'member' || lower == 'participant';
  }

  /// Preserves `"member"` distinctly from `"participant"`.
  String get displayRole {
    final lower = role.trim().toLowerCase();
    if (lower.isEmpty) return 'member';
    return lower;
  }

  String get displayAdminBadge {
    if (isAdmin && supabaseAdminLevel != null) {
      return 'admin · L$supabaseAdminLevel';
    }
    return displayRole;
  }

  factory DetEventUser.fromJson(Map<String, dynamic> json) {
    final inner = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final userObj = inner['user'] is Map
        ? Map<String, dynamic>.from(inner['user'] as Map)
        : inner;

    int? parseAdminLevel(dynamic raw) {
      if (raw == null) return null;
      final parsed = raw is num ? raw.toInt() : int.tryParse(raw.toString().trim());
      if (parsed == 1 || parsed == 2 || parsed == 3) return parsed;
      return null;
    }

    final supabaseId = inner['supabase_user_id']?.toString().trim();
    final clerkId = inner['clerk_user_id']?.toString().trim();
    final rawUserId =
        (inner['user_id'] ?? userObj['id'] ?? inner['id'] ?? supabaseId ?? clerkId ?? '')
            .toString()
            .trim();
    final rawRole = (inner['role'] ?? userObj['role'] ?? 'member').toString().trim();

    return DetEventUser(
      provider: (inner['provider'] ??
              (supabaseId != null && supabaseId.isNotEmpty ? 'supabase' : 'clerk'))
          .toString()
          .trim()
          .toLowerCase(),
      userId: rawUserId,
      clerkUserId: (clerkId == null || clerkId.isEmpty) ? null : clerkId,
      supabaseUserId: (supabaseId == null || supabaseId.isEmpty) ? null : supabaseId,
      email: (inner['email'] ?? userObj['email'])?.toString(),
      displayName: (inner['display_name'] ??
              inner['full_name'] ??
              inner['name'] ??
              userObj['display_name'] ??
              userObj['full_name'] ??
              userObj['name'])
          ?.toString(),
      role: rawRole.isEmpty ? 'member' : rawRole,
      roleSource: inner['role_source']?.toString().trim(),
      supabaseAdminLevel: parseAdminLevel(inner['supabase_admin_level']),
      isSupabaseAdmin: inner['is_supabase_admin'] == true,
    );
  }
}
