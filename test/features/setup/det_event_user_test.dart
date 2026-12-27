import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/features/setup/domain/det_event_user.dart';

void main() {
  test('parses exact updated Supabase GET /api/v1/me admin payload', () {
    final user = DetEventUser.fromJson({
      'data': {
        'provider': 'supabase',
        'user_id': 'sub-uuid-1',
        'clerk_user_id': null,
        'supabase_user_id': 'sub-uuid-1',
        'email': 'user@ilckl.org',
        'display_name': 'Full Name',
        'role': 'admin',
        'role_source': 'supabase_sync',
        'supabase_admin_level': 2,
        'is_supabase_admin': true,
      },
    });
    expect(user.provider, 'supabase');
    expect(user.userId, 'sub-uuid-1');
    expect(user.supabaseUserId, 'sub-uuid-1');
    expect(user.displayName, 'Full Name');
    expect(user.roleSource, 'supabase_sync');
    expect(user.supabaseAdminLevel, 2);
    expect(user.isSupabaseAdmin, isTrue);
    expect(user.isAdmin, isTrue);
    expect(user.isStaffOrAdmin, isTrue);
    expect(user.displayAdminBadge, 'admin · L2');
  });

  test('parses string supabase_admin_level and respects server role demotion', () {
    final demoted = DetEventUser.fromJson({
      'data': {
        'provider': 'supabase',
        'user_id': 'sub-uuid-2',
        'supabase_user_id': 'sub-uuid-2',
        'email': 'former@ilckl.org',
        'role': 'member',
        'role_source': 'local',
        'supabase_admin_level': '3',
        'is_supabase_admin': false,
      },
    });
    expect(demoted.supabaseAdminLevel, 3);
    expect(demoted.isAdmin, isFalse);
    expect(demoted.isStaffOrAdmin, isFalse);
    expect(demoted.isMemberOrParticipant, isTrue);
    expect(demoted.displayRole, 'member');
  });

  test('keeps participant role distinct from member', () {
    final participant = DetEventUser.fromJson({
      'data': {
        'provider': 'clerk',
        'user_id': 'user_clerk_9',
        'clerk_user_id': 'user_clerk_9',
        'email': 'guest@example.com',
        'role': 'participant',
      },
    });
    expect(participant.isMemberOrParticipant, isTrue);
    expect(participant.displayRole, 'participant');
    expect(participant.isStaffOrAdmin, isFalse);
  });

  test('recognizes staff manual override', () {
    final staff = DetEventUser.fromJson({
      'data': {
        'provider': 'supabase',
        'user_id': 'sub-uuid-3',
        'role': 'staff',
        'role_source': 'local',
      },
    });
    expect(staff.isStaff, isTrue);
    expect(staff.isAdmin, isFalse);
    expect(staff.isStaffOrAdmin, isTrue);
  });
}
