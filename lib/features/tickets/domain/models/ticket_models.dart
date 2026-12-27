/// Participant event ticket returned by `GET /api/v1/me/tickets`.
class EventTicket {
  const EventTicket({
    required this.id,
    this.eventId,
    required this.eventTitle,
    this.eventDate,
    this.startTime,
    this.endTime,
    this.venue,
    this.eventPhase,
    required this.ticketCode,
    this.qrPayload,
    required this.status,
    this.source,
    this.checkedInAt,
    this.groupName,
    this.accessibilityNeeds,
    this.dietaryRequirements,
  });

  final String id;
  final String? eventId;
  final String eventTitle;
  final String? eventDate;
  final String? startTime;
  final String? endTime;
  final String? venue;
  final String? eventPhase;
  final String ticketCode;
  final String? qrPayload;
  final String status;
  final String? source;
  final DateTime? checkedInAt;
  final String? groupName;
  final String? accessibilityNeeds;
  final String? dietaryRequirements;

  bool get isCheckedIn =>
      status.toLowerCase() == 'checked_in' || checkedInAt != null;

  /// Prefers signed opaque `v1.*` payload, falling back to `PAR-XXXXXX`.
  String get qrData =>
      (qrPayload != null && qrPayload!.trim().isNotEmpty)
          ? qrPayload!.trim()
          : ticketCode;

  factory EventTicket.fromJson(Map<String, dynamic> json) {
    final eventObj = json['event'] is Map
        ? Map<String, dynamic>.from(json['event'] as Map)
        : const <String, dynamic>{};
    final groupObj = json['group'] is Map
        ? Map<String, dynamic>.from(json['group'] as Map)
        : const <String, dynamic>{};

    final checkedInRaw = json['checked_in_at']?.toString();

    return EventTicket(
      id: (json['id'] ?? '').toString(),
      eventId: (json['event_id'] ?? eventObj['id'])?.toString(),
      eventTitle: (eventObj['title'] ??
              json['event_title'] ??
              json['title'] ??
              'DET Event')
          .toString(),
      eventDate: (eventObj['event_date'] ?? json['event_date'])?.toString(),
      startTime: (eventObj['start_time'] ?? json['start_time'])?.toString(),
      endTime: (eventObj['end_time'] ?? json['end_time'])?.toString(),
      venue: (eventObj['venue'] ?? json['venue'])?.toString(),
      eventPhase: (eventObj['phase'] ?? json['phase'])?.toString(),
      ticketCode: (json['ticket_code'] ?? '').toString(),
      qrPayload: json['qr_payload']?.toString(),
      status: (json['status'] ?? 'registered').toString(),
      source: json['source']?.toString(),
      checkedInAt:
          checkedInRaw == null ? null : DateTime.tryParse(checkedInRaw),
      groupName: (groupObj['name'] ?? json['group_name'])?.toString(),
      accessibilityNeeds: json['accessibility_needs']?.toString(),
      dietaryRequirements: json['dietary_requirements']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'event_id': eventId,
        'event_title': eventTitle,
        'event_date': eventDate,
        'start_time': startTime,
        'end_time': endTime,
        'venue': venue,
        'phase': eventPhase,
        'ticket_code': ticketCode,
        'qr_payload': qrPayload,
        'status': status,
        'source': source,
        'checked_in_at': checkedInAt?.toUtc().toIso8601String(),
        'group_name': groupName,
        'accessibility_needs': accessibilityNeeds,
        'dietary_requirements': dietaryRequirements,
      };
}

class TicketsResult {
  const TicketsResult({
    required this.tickets,
    this.isFromCache = false,
    this.cachedAt,
  });

  final List<EventTicket> tickets;
  final bool isFromCache;
  final DateTime? cachedAt;
}
