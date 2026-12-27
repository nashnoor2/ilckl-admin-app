import '../../../events/domain/models/event_models.dart';

class RegistrationSummary {
  const RegistrationSummary({
    required this.total,
    required this.checkedIn,
  });

  final int total;
  final int checkedIn;

  factory RegistrationSummary.fromJson(Map<String, dynamic> json) {
    int readInt(String key) => (json[key] as num?)?.toInt() ?? 0;
    return RegistrationSummary(
      total: readInt('total'),
      checkedIn: readInt('checked_in'),
    );
  }

  Map<String, dynamic> toJson() => {
        'total': total,
        'checked_in': checkedIn,
      };
}

class Registration {
  const Registration({
    required this.id,
    this.eventId,
    required this.ticketCode,
    required this.fullName,
    this.email,
    this.organization,
    this.source,
    required this.status,
    this.groupId,
    this.deskNote,
    this.accessibilityNeeds,
    this.dietaryRequirements,
    this.checkedInAt,
  });

  final String id;
  final String? eventId;
  final String ticketCode;
  final String fullName;
  final String? email;
  final String? organization;
  final String? source; // 'pre_reg' | 'walk_in'
  final String status; // 'checked_in' | 'registered'
  final String? groupId;
  final String? deskNote;
  final String? accessibilityNeeds;
  final String? dietaryRequirements;
  final DateTime? checkedInAt;

  bool get isCheckedIn =>
      status.toLowerCase() == 'checked_in' || checkedInAt != null;

  bool get hasAccommodationAlert =>
      accessibilityNeeds != null && accessibilityNeeds!.trim().isNotEmpty;

  bool get hasDietaryAlert =>
      dietaryRequirements != null && dietaryRequirements!.trim().isNotEmpty;

  bool get hasAnyAlert => hasAccommodationAlert || hasDietaryAlert;

  factory Registration.fromJson(Map<String, dynamic> json) {
    final checkedInRaw = json['checked_in_at']?.toString();
    return Registration(
      id: (json['id'] ?? '').toString(),
      eventId: json['event_id']?.toString(),
      ticketCode: (json['ticket_code'] ?? '').toString(),
      fullName: (json['full_name'] ?? 'Participant').toString(),
      email: json['email']?.toString(),
      organization: json['organization']?.toString(),
      source: json['source']?.toString(),
      status: (json['status'] ?? 'registered').toString(),
      groupId: json['group_id']?.toString(),
      deskNote: json['desk_note']?.toString(),
      accessibilityNeeds: json['accessibility_needs']?.toString(),
      dietaryRequirements: json['dietary_requirements']?.toString(),
      checkedInAt:
          checkedInRaw == null ? null : DateTime.tryParse(checkedInRaw),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'event_id': eventId,
        'ticket_code': ticketCode,
        'full_name': fullName,
        'email': email,
        'organization': organization,
        'source': source,
        'status': status,
        'group_id': groupId,
        'desk_note': deskNote,
        'accessibility_needs': accessibilityNeeds,
        'dietary_requirements': dietaryRequirements,
        'checked_in_at': checkedInAt?.toUtc().toIso8601String(),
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
