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

/// Resolves the shared active event used by both Scanner and Check-Ins:
/// selected -> persisted lastEventId -> Event Day (during) -> upcoming (before) -> first.
DetEvent? resolveActiveEvent(
  List<DetEvent> events, {
  required DetEvent? selected,
  required String? lastEventId,
}) {
  if (events.isEmpty) return null;
  if (selected != null) {
    for (final e in events) {
      if (e.id == selected.id || e.routeKey == selected.routeKey) return e;
    }
  }
  if (lastEventId != null && lastEventId.isNotEmpty) {
    for (final e in events) {
      if (e.routeKey == lastEventId ||
          e.id == lastEventId ||
          e.slug == lastEventId) {
        return e;
      }
    }
  }
  for (final e in events) {
    if (e.isEventDay) return e;
  }
  for (final e in events) {
    if (e.phase.toLowerCase() == 'before') return e;
  }
  return events.first;
}
