import '../../../core/network/api_exception.dart';
import '../domain/models/member_models.dart';

class MemberDirectoryPage {
  const MemberDirectoryPage({
    required this.data,
    required this.page,
    required this.total,
    this.isDebugPreview = false,
  });

  final List<Member> data;
  final int page;
  final int total;
  final bool isDebugPreview;
}

/// Typed interface ready to wire directly to upcoming `ilckl-admin`
/// `/api/v1/admin/*` endpoints once deployed on the Laravel backend.
abstract class MemberAdminRepository {
  bool get isAvailable;

  Future<MemberDirectoryPage> listMembers({
    String? search,
    MembershipStatus? status,
    int page = 1,
  });

  Future<Member> approveMember(String id);
  Future<Member> rejectMember(String id, {String? reason});
  Future<Member> updateMemberStatus(String id, MembershipStatus status);
}

/// Default release implementation: never fabricates member records.
class PendingMemberAdminRepository implements MemberAdminRepository {
  const PendingMemberAdminRepository();

  @override
  bool get isAvailable => false;

  @override
  Future<MemberDirectoryPage> listMembers({
    String? search,
    MembershipStatus? status,
    int page = 1,
  }) async {
    throw const AdminApiUnavailableException();
  }

  @override
  Future<Member> approveMember(String id) async {
    throw const AdminApiUnavailableException();
  }

  @override
  Future<Member> rejectMember(String id, {String? reason}) async {
    throw const AdminApiUnavailableException();
  }

  @override
  Future<Member> updateMemberStatus(String id, MembershipStatus status) async {
    throw const AdminApiUnavailableException();
  }
}

/// Debug-only simulated repository toggled from Settings in `kDebugMode`.
class FakeMemberAdminRepository implements MemberAdminRepository {
  FakeMemberAdminRepository() : _members = _seedMembers();

  final List<Member> _members;

  @override
  bool get isAvailable => true;

  static List<Member> _seedMembers() {
    const ordinary = MembershipType(
      id: 1,
      name: 'Ahli Biasa',
      code: 'AB',
      fee: 20.0,
      description: 'Ordinary member',
    );
    return const [
      Member(
        id: 'mock-001',
        fullName: 'Ahmad bin Ali',
        email: 'ahmad@example.com',
        phoneNumber: '0123456789',
        icNumber: '900101101234',
        okuCategory: OkuCategory.physical,
        membershipStatus: MembershipStatus.pending,
        membershipType: ordinary,
        gender: Gender.male,
        nationality: 'Malaysian',
      ),
      Member(
        id: 'mock-002',
        membershipNo: 'ILCKL-2026-000102',
        fullName: 'Nur Aina binti Hassan',
        email: 'aina@example.com',
        phoneNumber: '0192233445',
        okuCategory: OkuCategory.vision,
        membershipStatus: MembershipStatus.active,
        membershipType: ordinary,
        registrationDate: '2026-03-10',
        expiryDate: '2027-03-10',
        gender: Gender.female,
        nationality: 'Malaysian',
      ),
      Member(
        id: 'mock-003',
        membershipNo: 'ILCKL-2025-000048',
        fullName: 'Kumar a/l Subramaniam',
        email: 'kumar@example.com',
        okuCategory: OkuCategory.hearing,
        membershipStatus: MembershipStatus.expired,
        membershipType: ordinary,
        registrationDate: '2025-01-15',
        expiryDate: '2026-01-15',
        isExpired: true,
        gender: Gender.male,
        nationality: 'Malaysian',
      ),
    ];
  }

  @override
  Future<MemberDirectoryPage> listMembers({
    String? search,
    MembershipStatus? status,
    int page = 1,
  }) async {
    final q = (search ?? '').trim().toLowerCase();
    final filtered = _members.where((m) {
      if (status != null && m.membershipStatus != status) return false;
      if (q.isEmpty) return true;
      return m.fullName.toLowerCase().contains(q) ||
          m.email.toLowerCase().contains(q) ||
          (m.membershipNo ?? '').toLowerCase().contains(q);
    }).toList();
    return MemberDirectoryPage(
      data: filtered,
      page: page,
      total: filtered.length,
      isDebugPreview: true,
    );
  }

  @override
  Future<Member> approveMember(String id) {
    return updateMemberStatus(id, MembershipStatus.active);
  }

  @override
  Future<Member> rejectMember(String id, {String? reason}) {
    return updateMemberStatus(id, MembershipStatus.rejected);
  }

  @override
  Future<Member> updateMemberStatus(String id, MembershipStatus status) async {
    final idx = _members.indexWhere((m) => m.id == id);
    if (idx == -1) throw const NotFoundException('Member not found.');
    final current = _members[idx];
    final updated = current.copyWith(
      membershipStatus: status,
      membershipNo: status == MembershipStatus.active &&
              (current.membershipNo ?? '').isEmpty
          ? 'ILCKL-2026-MOCK${idx + 1}'
          : current.membershipNo,
    );
    _members[idx] = updated;
    return updated;
  }
}
