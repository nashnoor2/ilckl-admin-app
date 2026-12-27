/// Server-verified signed-in user and role from `GET /api/v1/me`.
class DetEventUser {
  const DetEventUser({
    required this.provider,
    required this.userId,
    this.email,
    this.displayName,
    required this.role,
  });

  final String provider; // 'supabase' | 'clerk'
  final String userId;
  final String? email;
  final String? displayName;
  final String role; // 'admin' | 'staff' | 'member' | 'participant'

  bool get isAdmin => role.trim().toLowerCase() == 'admin';
  bool get isStaff => role.trim().toLowerCase() == 'staff';
  bool get isStaffOrAdmin => isAdmin || isStaff;

  String get displayRole {
    final lower = role.trim().toLowerCase();
    return lower.isEmpty ? 'member' : lower;
  }

  factory DetEventUser.fromJson(Map<String, dynamic> json) {
    final inner = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final userObj = inner['user'] is Map
        ? Map<String, dynamic>.from(inner['user'] as Map)
        : inner;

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
      email: (inner['email'] ?? userObj['email'])?.toString(),
      displayName: (inner['display_name'] ??
              inner['full_name'] ??
              inner['name'] ??
              userObj['display_name'] ??
              userObj['full_name'] ??
              userObj['name'])
          ?.toString(),
      role: rawRole.isEmpty ? 'member' : rawRole,
    );
  }
}
