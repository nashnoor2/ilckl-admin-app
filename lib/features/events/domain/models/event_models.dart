class EventGroup {
  const EventGroup({
    required this.id,
    required this.name,
    this.color,
    this.description,
  });

  final String id;
  final String name;
  final String? color;
  final String? description;

  factory EventGroup.fromJson(Map<String, dynamic> json) {
    return EventGroup(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['label'] ?? 'Group').toString(),
      color: json['color']?.toString(),
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (color != null) 'color': color,
        if (description != null) 'description': description,
      };
}

class DetEvent {
  const DetEvent({
    required this.id,
    required this.slug,
    required this.title,
    this.eventDate,
    this.startTime,
    this.endTime,
    this.venue,
    required this.phase,
    this.groups = const [],
  });

  final String id;
  final String slug;
  final String title;
  final String? eventDate;
  final String? startTime;
  final String? endTime;
  final String? venue;
  final String phase; // 'before' | 'during' | 'after'
  final List<EventGroup> groups;

  bool get isEventDay => phase.toLowerCase() == 'during';

  /// Prefer immutable event UUID over slug for `/api/v1/events/{idOrSlug}/*`
  /// so backend `event_id` checks match consistently on `v1.*` QR scans.
  String get routeKey => id.isNotEmpty ? id : slug;

  factory DetEvent.fromJson(Map<String, dynamic> json) {
    final rawGroups = json['groups'];
    final groups = rawGroups is List
        ? rawGroups
            .whereType<Map>()
            .map((e) => EventGroup.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <EventGroup>[];

    return DetEvent(
      id: (json['id'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled Event').toString(),
      eventDate: json['event_date']?.toString(),
      startTime: json['start_time']?.toString(),
      endTime: json['end_time']?.toString(),
      venue: json['venue']?.toString(),
      phase: (json['phase'] ?? 'before').toString(),
      groups: groups,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'title': title,
        'event_date': eventDate,
        'start_time': startTime,
        'end_time': endTime,
        'venue': venue,
        'phase': phase,
        'groups': groups.map((g) => g.toJson()).toList(),
      };
}

class EventsListResult {
  const EventsListResult({
    required this.events,
    this.isFromCache = false,
    this.cachedAt,
  });

  final List<DetEvent> events;
  final bool isFromCache;
  final DateTime? cachedAt;
}
