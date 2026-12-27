import '../../../events/domain/models/event_models.dart';

enum RosterStatusFilter {
  all('all'),
  checkedIn('checked_in'),
  registered('registered'),
  preReg('pre_reg'),
  walkIn('walk_in');

  const RosterStatusFilter(this.apiValue);
  final String apiValue;
}

class RegistrationSummary {
  const RegistrationSummary({
    required this.total,
    required this.checkedIn,
    required this.pending,
    required this.preReg,
    required this.walkIn,
  });

  final int total;
  final int checkedIn;
  final int pending;
  final int preReg;
  final int walkIn;

  factory RegistrationSummary.fromJson(Map<String, dynamic> json) {
    int readInt(String key) => (json[key] as num?)?.toInt() ?? 0;
    return RegistrationSummary(
      total: readInt('total'),
      checkedIn: readInt('checked_in'),
      pending: readInt('pending'),
      preReg: readInt('pre_reg'),
      walkIn: readInt('walk_in'),
    );
  }

  Map<String, dynamic> toJson() => {
        'total': total,
        'checked_in': checkedIn,
        'pending': pending,
        'pre_reg': preReg,
        'walk_in': walkIn,
      };
}

class Registration {
  const Registration({
    required this.id,
    this.eventId,
    required this.ticketCode,
    required this.fullName,
    this.email,
    this.phone,
    this.organization,
    this.roleTitle,
    this.source,
    required this.status,
    this.groupId,
    this.deskNote,
    this.accessibilityNeeds,
    this.dietaryRequirements,
    this.checkedInAt,
    this.qrPayload,
  });

  final String id;
  final String? eventId;
  final String ticketCode;
  final String fullName;
  final String? email;
  final String? phone;
  final String? organization;
  final String? roleTitle;
  final String? source; // 'pre_reg' | 'walk_in'
  final String status; // 'checked_in' | 'registered' | ...
  final String? groupId;
  final String? deskNote;
  final String? accessibilityNeeds;
  final String? dietaryRequirements;
  final DateTime? checkedInAt;
  final String? qrPayload;

  bool get isCheckedIn =>
      status.toLowerCase() == 'checked_in' || checkedInAt != null;

  bool get hasAccommodationAlert =>
      (accessibilityNeeds != null && accessibilityNeeds!.trim().isNotEmpty);

  bool get hasDietaryAlert =>
      (dietaryRequirements != null && dietaryRequirements!.trim().isNotEmpty);

  bool get hasAnyAlert => hasAccommodationAlert || hasDietaryAlert;

  factory Registration.fromJson(Map<String, dynamic> json) {
    final checkedInRaw = json['checked_in_at']?.toString();
    return Registration(
      id: (json['id'] ?? '').toString(),
      eventId: json['event_id']?.toString(),
      ticketCode: (json['ticket_code'] ?? '').toString(),
      fullName: (json['full_name'] ?? 'Participant').toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      organization: json['organization']?.toString(),
      roleTitle: json['role_title']?.toString(),
      source: json['source']?.toString(),
      status: (json['status'] ?? 'registered').toString(),
      groupId: json['group_id']?.toString(),
      deskNote: json['desk_note']?.toString(),
      accessibilityNeeds: json['accessibility_needs']?.toString(),
      dietaryRequirements: json['dietary_requirements']?.toString(),
      checkedInAt: checkedInRaw == null ? null : DateTime.tryParse(checkedInRaw),
      qrPayload: json['qr_payload']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'event_id': eventId,
        'ticket_code': ticketCode,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'organization': organization,
        'role_title': roleTitle,
        'source': source,
        'status': status,
        'group_id': groupId,
        'desk_note': deskNote,
        'accessibility_needs': accessibilityNeeds,
        'dietary_requirements': dietaryRequirements,
        'checked_in_at': checkedInAt?.toUtc().toIso8601String(),
        if (qrPayload != null) 'qr_payload': qrPayload,
      };
}

class RosterPage {
  const RosterPage({
    this.event,
    required this.groups,
    required this.summary,
    required this.data,
    required this.page,
    required this.perPage,
    required this.total,
    required this.hasMore,
    this.isFromCache = false,
    this.cachedAt,
  });

  final DetEvent? event;
  final List<EventGroup> groups;
  final RegistrationSummary summary;
  final List<Registration> data;
  final int page;
  final int perPage;
  final int total;
  final bool hasMore;
  final bool isFromCache;
  final DateTime? cachedAt;
}

class WalkInRequest {
  const WalkInRequest({
    required this.fullName,
    required this.email,
    required this.phone,
    this.organization,
    this.roleTitle,
    this.accessibilityNeeds,
    this.dietaryRequirements,
    this.groupId,
    this.deskNote,
    this.checkInNow = true,
  });

  final String fullName;
  final String email;
  final String phone;
  final String? organization;
  final String? roleTitle;
  final String? accessibilityNeeds;
  final String? dietaryRequirements;
  final String? groupId;
  final String? deskNote;
  final bool checkInNow;

  Map<String, dynamic> toJson() {
    String? clean(String? v) {
      final t = v?.trim();
      return (t == null || t.isEmpty) ? null : t;
    }

    return {
      'full_name': fullName.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      if (clean(organization) != null) 'organization': clean(organization),
      if (clean(roleTitle) != null) 'role_title': clean(roleTitle),
      if (clean(accessibilityNeeds) != null)
        'accessibility_needs': clean(accessibilityNeeds),
      if (clean(dietaryRequirements) != null)
        'dietary_requirements': clean(dietaryRequirements),
      if (clean(groupId) != null) 'group_id': clean(groupId),
      if (clean(deskNote) != null) 'desk_note': clean(deskNote),
      'check_in_now': checkInNow,
    };
  }
}
