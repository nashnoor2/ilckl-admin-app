import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/features/events/domain/models/event_models.dart';
import 'package:ilckl_admin_app/features/events/presentation/events_providers.dart';

void main() {
  const briefing = DetEvent(
    id: '8660cd2b-f7bd-4108-afa9-5f93985c2652',
    slug: 'det-briefing-today',
    title: 'DET Executive Briefing',
    phase: 'after',
  );
  const workshop = DetEvent(
    id: '112a4ade-6bbe-4548-acd1-cf8b20b7afe9',
    slug: 'det-workshop-upcoming',
    title: 'DET Workshop',
    phase: 'before',
  );

  test('DetEvent.routeKey prefers immutable UUID id over slug', () {
    expect(briefing.routeKey, briefing.id);
    const slugOnly = DetEvent(
      id: '',
      slug: 'fallback-slug',
      title: 'Fallback',
      phase: 'before',
    );
    expect(slugOnly.routeKey, 'fallback-slug');
  });

  test('resolveActiveEvent matches legacy saved slug as well as UUID id', () {
    final resolved = resolveActiveEvent(
      [briefing, workshop],
      selected: null,
      lastEventId: 'det-workshop-upcoming',
    );
    expect(resolved?.id, workshop.id);

    final resolvedById = resolveActiveEvent(
      [briefing, workshop],
      selected: null,
      lastEventId: workshop.id,
    );
    expect(resolvedById?.id, workshop.id);
  });

  test('resolveActiveEvent prefers upcoming (before) over ended (after) events',
      () {
    final resolved = resolveActiveEvent(
      [briefing, workshop],
      selected: null,
      lastEventId: null,
    );
    expect(resolved?.id, workshop.id);
  });
}
