import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/features/setup/domain/det_event_user.dart';

void main() {
  test('parses Supabase GET /api/v1/me admin payload', () {
    final user = DetEventUser.fromJson({
      'data': {
        'provider': 'supabase',
        'user_id': 'sub-uuid-1',
        'clerk_user_id': null,
        'supabase_user_id': 'sub-uuid-1',
        'email': 'user@ilckl.org',
        'display_name': 'Full Name',
        'role': 'admin',
      },
    });
    expect(user.provider, 'supabase');
    expect(user.userId, 'sub-uuid-1');
    expect(user.email, 'user@ilckl.org');
    expect(user.displayName, 'Full Name');
    expect(user.isAdmin, isTrue);
    expect(user.isStaff, isFalse);
    expect(user.isStaffOrAdmin, isTrue);
    expect(user.displayRole, 'admin');
  });

  test('respects member role', () {
    final member = DetEventUser.fromJson({
      'data': {
        'provider': 'supabase',
        'user_id': 'sub-uuid-2',
        'email': 'former@ilckl.org',
        'role': 'member',
      },
    });
    expect(member.isAdmin, isFalse);
    expect(member.isStaffOrAdmin, isFalse);
    expect(member.displayRole, 'member');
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
    expect(participant.displayRole, 'participant');
    expect(participant.isStaffOrAdmin, isFalse);
  });

  test('recognizes staff role', () {
    final staff = DetEventUser.fromJson({
      'data': {
        'provider': 'supabase',
        'user_id': 'sub-uuid-3',
        'role': 'staff',
      },
    });
    expect(staff.isStaff, isTrue);
    expect(staff.isAdmin, isFalse);
    expect(staff.isStaffOrAdmin, isTrue);
  });
}
