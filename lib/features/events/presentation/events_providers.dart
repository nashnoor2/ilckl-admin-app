import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/events_repository.dart';
import '../domain/models/event_models.dart';

final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  return EventsRepository(
    dio: ref.watch(detEventDioProvider),
    cacheStore: ref.watch(jsonCacheStoreProvider),
  );
});

final eventsControllerProvider =
    AsyncNotifierProvider<EventsController, EventsListResult>(
  EventsController.new,
);

class EventsController extends AsyncNotifier<EventsListResult> {
  @override
  Future<EventsListResult> build() {
    return ref.watch(eventsRepositoryProvider).fetchEvents();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(eventsRepositoryProvider).fetchEvents(),
    );
  }
}

final selectedEventProvider =
    NotifierProvider<SelectedEventNotifier, DetEvent?>(
  SelectedEventNotifier.new,
);

class SelectedEventNotifier extends Notifier<DetEvent?> {
  @override
  DetEvent? build() => null;

  void select(DetEvent event) {
    state = event;
    ref.read(appSettingsProvider.notifier).setLastEventId(event.routeKey);
  }

  void clear() => state = null;
}

final eventDetailProvider =
    FutureProvider.family<DetEvent, String>((ref, idOrSlug) {
  return ref.watch(eventsRepositoryProvider).fetchEvent(idOrSlug);
});

final eventStatsProvider =
    FutureProvider.family<EventStats, String>((ref, idOrSlug) {
  return ref.watch(eventsRepositoryProvider).fetchStats(idOrSlug);
});

final auditLogsProvider =
    FutureProvider.family<List<AuditLogEntry>, String?>((ref, eventId) {
  return ref.watch(eventsRepositoryProvider).fetchAuditLogs(eventId: eventId);
});
