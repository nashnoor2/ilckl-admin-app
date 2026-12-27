import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/empty_error_state.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../setup/presentation/event_access_gate.dart';
import '../domain/models/event_models.dart';
import 'event_workspace_screen.dart';
import 'events_providers.dart';

class EventsHubScreen extends ConsumerWidget {
  const EventsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final eventsAsync = ref.watch(eventsControllerProvider);
    final selected = ref.watch(selectedEventProvider);
    final session = ref.watch(detEventSessionProvider).value;
    final isWideTablet =
        MediaQuery.sizeOf(context).width >= AppTokens.wideTabletBreakpoint;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.eventsTitle),
        actions: [
          if (session?.isConfigured ?? false)
            IconButton(
              tooltip: l10n.myTicketsTitle,
              icon: const Icon(Icons.confirmation_number_outlined),
              onPressed: () => context.push('/tickets'),
            ),
          IconButton(
            tooltip: l10n.switchSignInMethod,
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push('/setup?reconfigure=1'),
          ),
          IconButton(
            tooltip: l10n.retry,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(eventsControllerProvider.notifier).refresh(),
          ),
        ],
      ),
      body: eventsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) {
          final message = err is ApiException ? err.message : err.toString();
          return EmptyErrorState(
            icon: Icons.cloud_off_rounded,
            title: l10n.noEventsTitle,
            subtitle: message,
            actionLabel: l10n.retry,
            onAction: () => ref.read(eventsControllerProvider.notifier).refresh(),
          );
        },
        data: (result) {
          if (result.events.isEmpty) {
            return EmptyErrorState(
              icon: Icons.event_busy_rounded,
              title: l10n.noEventsTitle,
              subtitle: l10n.noEventsSubtitle,
              actionLabel: l10n.retry,
              onAction: () => ref.read(eventsControllerProvider.notifier).refresh(),
            );
          }

          final activeEvents =
              result.events.where((e) => e.isEventDay).toList();
          final upcomingEvents = result.events
              .where((e) => !e.isEventDay && e.phase.toLowerCase() == 'before')
              .toList();
          final pastEvents = result.events
              .where((e) => !e.isEventDay && e.phase.toLowerCase() == 'after')
              .toList();

          final listPane = Column(
            children: [
              if (session != null && session.isBlocked)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.spaceLg,
                    AppTokens.spaceLg,
                    AppTokens.spaceLg,
                    0,
                  ),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.spaceLg),
                      child: EventAccessGate(session: session, embedded: true),
                    ),
                  ),
                ),
              if (result.isFromCache && result.cachedAt != null)
                OfflineBanner(
                  message: l10n.offlineBanner(
                    DateTimeUtils.formatCacheAge(result.cachedAt!),
                  ),
                  retryLabel: l10n.retry,
                  onRetry: () =>
                      ref.read(eventsControllerProvider.notifier).refresh(),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      ref.read(eventsControllerProvider.notifier).refresh(),
                  child: ListView(
                    padding: const EdgeInsets.all(AppTokens.spaceLg),
                    children: [
                      // Pinned Event Day CTA Banner
                      for (final event in activeEvents) ...[
                        _EventDayBanner(
                          event: event,
                          onOpenScanner: () {
                            ref.read(selectedEventProvider.notifier).select(event);
                            context.go('/scan?event=${Uri.encodeComponent(event.routeKey)}');
                          },
                          onOpenDetails: () {
                            ref.read(selectedEventProvider.notifier).select(event);
                            if (!isWideTablet) {
                              context.push('/events/${event.routeKey}');
                            }
                          },
                        ),
                        const SizedBox(height: AppTokens.spaceMd),
                      ],
                      if (upcomingEvents.isNotEmpty) ...[
                        _SectionHeader(label: l10n.phaseBefore),
                        const SizedBox(height: AppTokens.spaceSm),
                        for (final event in upcomingEvents) ...[
                          _EventCard(
                            event: event,
                            selected: isWideTablet && selected?.id == event.id,
                            onTap: () {
                              ref.read(selectedEventProvider.notifier).select(event);
                              if (!isWideTablet) {
                                context.push('/events/${event.routeKey}');
                              }
                            },
                          ),
                          const SizedBox(height: AppTokens.spaceMd),
                        ],
                      ],
                      if (pastEvents.isNotEmpty) ...[
                        _SectionHeader(label: l10n.phaseAfter),
                        const SizedBox(height: AppTokens.spaceSm),
                        for (final event in pastEvents) ...[
                          _EventCard(
                            event: event,
                            selected: isWideTablet && selected?.id == event.id,
                            onTap: () {
                              ref.read(selectedEventProvider.notifier).select(event);
                              if (!isWideTablet) {
                                context.push('/events/${event.routeKey}');
                              }
                            },
                          ),
                          const SizedBox(height: AppTokens.spaceMd),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );

          if (!isWideTablet) return listPane;

          final detailEvent = selected ??
              (activeEvents.isNotEmpty ? activeEvents.first : result.events.first);
          return Row(
            children: [
              SizedBox(width: 360, child: listPane),
              const VerticalDivider(width: 1),
              Expanded(
                child: EventWorkspaceScreen(
                  key: ValueKey(detailEvent.routeKey),
                  idOrSlug: detailEvent.routeKey,
                  initialEvent: detailEvent,
                  embeddedInSplitView: true,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}

class _EventDayBanner extends StatelessWidget {
  const _EventDayBanner({
    required this.event,
    required this.onOpenScanner,
    required this.onOpenDetails,
  });

  final DetEvent event;
  final VoidCallback onOpenScanner;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timeRange =
        DateTimeUtils.formatShortTimeRange(event.startTime, event.endTime);

    return Container(
      padding: const EdgeInsets.all(AppTokens.spaceLg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTokens.navyPrimary, AppTokens.navyDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        border: Border.all(color: AppTokens.goldAccent, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                label: l10n.eventDayBannerTitle,
                tone: BadgeTone.gold,
                icon: Icons.bolt_rounded,
                compact: true,
              ),
              const Spacer(),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppTokens.goldLight),
                onPressed: onOpenDetails,
                child: Text(l10n.tabRoster),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            event.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            [
              DateTimeUtils.formatIsoDate(event.eventDate),
              if (timeRange.isNotEmpty) timeRange,
              if ((event.venue ?? '').isNotEmpty) event.venue!,
            ].join(' · '),
            style: const TextStyle(
              color: Color(0xFFDCE6F7),
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTokens.goldAccent,
                foregroundColor: AppTokens.navyDark,
              ),
              onPressed: onOpenScanner,
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: Text(l10n.openScanner),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.selected,
    required this.onTap,
  });

  final DetEvent event;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final phaseTone = switch (event.phase.toLowerCase()) {
      'during' => BadgeTone.gold,
      'after' => BadgeTone.neutral,
      _ => BadgeTone.info,
    };
    final phaseLabel = switch (event.phase.toLowerCase()) {
      'during' => l10n.phaseDuring,
      'after' => l10n.phaseAfter,
      _ => l10n.phaseBefore,
    };
    final timeRange =
        DateTimeUtils.formatShortTimeRange(event.startTime, event.endTime);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusBadge(
                    label: phaseLabel,
                    tone: phaseTone,
                    icon: event.isEventDay
                        ? Icons.bolt_rounded
                        : Icons.event_rounded,
                    compact: true,
                  ),
                  if (event.preRegOpen)
                    StatusBadge(
                      label: l10n.preRegOpen,
                      tone: BadgeTone.success,
                      icon: Icons.how_to_reg_rounded,
                      compact: true,
                    ),
                  if (event.walkInOpen)
                    StatusBadge(
                      label: l10n.walkInOpen,
                      tone: BadgeTone.warning,
                      icon: Icons.person_add_rounded,
                      compact: true,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                event.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      [
                        DateTimeUtils.formatIsoDate(event.eventDate),
                        if (timeRange.isNotEmpty) timeRange,
                      ].join(' · '),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                ],
              ),
              if ((event.venue ?? '').isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        event.venue!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
