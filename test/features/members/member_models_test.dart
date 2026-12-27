import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/features/members/domain/models/member_models.dart';

void main() {
  test('Member.fromJson parses nested membership_type object', () {
    final member = Member.fromJson({
      'id': 'uuid-1',
      'membership_no': 'ILCKL-2026-123456',
      'full_name': 'Ahmad bin Ali',
      'email': 'ahmad@example.com',
      'oku_category': 'PHYSICAL',
      'membership_status': 'Active',
      'membership_type': {
        'id': 1,
        'name': 'Ahli Biasa',
        'code': 'AB',
        'fee': 20.0,
        'description': 'Ordinary member',
      },
      'is_expired': false,
    });

    expect(member.membershipType, isNotNull);
    expect(member.membershipType!.name, 'Ahli Biasa');
    expect(member.membershipType!.fee, 20.0);
    expect(member.okuCategory, OkuCategory.physical);
    expect(member.canViewDigitalCard, isTrue);
  });

  test('MembershipCard.fromJson parses plain string membership_type', () {
    final card = MembershipCard.fromJson({
      'membership_no': 'ILCKL-2026-123456',
      'full_name': 'Ahmad bin Ali',
      'oku_category': 'PHYSICAL',
      'membership_type': 'Ahli Biasa',
      'membership_status': 'Active',
      'registration_date': '2026-09-07',
      'expiry_date': '2027-09-07',
      'is_active': true,
      'is_expired': false,
      'profile_photo': null,
    });

    expect(card.membershipTypeName, 'Ahli Biasa');
    expect(card.isActive, isTrue);
    expect(card.membershipNo, 'ILCKL-2026-123456');
  });

  test('Pending member cannot view digital card', () {
    final pending = Member.fromJson({
      'id': 'uuid-2',
      'full_name': 'Pending User',
      'email': 'pending@example.com',
      'membership_status': 'Pending',
      'membership_type': null,
    });
    expect(pending.canViewDigitalCard, isFalse);
  });
}
