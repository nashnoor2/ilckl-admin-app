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
    required this.preRegOpen,
    required this.walkInOpen,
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
  final bool preRegOpen;
  final bool walkInOpen;
  final List<EventGroup> groups;

  bool get isEventDay => phase.toLowerCase() == 'during';
  String get routeKey => slug.isNotEmpty ? slug : id;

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
      preRegOpen: json['pre_reg_open'] == true,
      walkInOpen: json['walk_in_open'] == true,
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
        'pre_reg_open': preRegOpen,
        'walk_in_open': walkInOpen,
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

class EventStats {
  const EventStats({required this.raw});

  final Map<String, dynamic> raw;

  Map<String, dynamic> get metrics {
    final inner = raw['data'];
    if (inner is Map<String, dynamic>) return inner;
    if (inner is Map) return Map<String, dynamic>.from(inner);
    return raw;
  }

  List<MapEntry<String, String>> get scalarEntries {
    final entries = <MapEntry<String, String>>[];
    void walk(Map<String, dynamic> map, {String prefix = ''}) {
      for (final entry in map.entries) {
        final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
        final val = entry.value;
        if (val is num || val is String || val is bool) {
          entries.add(MapEntry(key, val.toString()));
        } else if (val is Map) {
          walk(Map<String, dynamic>.from(val), prefix: key);
        }
      }
    }

    walk(metrics);
    return entries;
  }
}

class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.action,
    this.actor,
    this.target,
    this.summary,
    this.createdAt,
  });

  final String id;
  final String action;
  final String? actor;
  final String? target;
  final String? summary;
  final DateTime? createdAt;

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) {
    final actorRaw = json['actor'] ?? json['user_email'] ?? json['actor_name'];
    final actor = actorRaw is Map
        ? (actorRaw['email'] ?? actorRaw['name'] ?? actorRaw['id'])?.toString()
        : actorRaw?.toString();
    final targetRaw = json['entity_id'] ?? json['target'] ?? json['resource_id'];
    final meta = json['details'] ?? json['metadata'] ?? json['message'];
    final createdRaw = json['created_at'] ?? json['timestamp'];

    return AuditLogEntry(
      id: (json['id'] ?? '').toString(),
      action: (json['action'] ?? json['event'] ?? 'event').toString(),
      actor: actor,
      target: targetRaw?.toString(),
      summary: meta?.toString(),
      createdAt: createdRaw == null ? null : DateTime.tryParse(createdRaw.toString()),
    );
  }
}
