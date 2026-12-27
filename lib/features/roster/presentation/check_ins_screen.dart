import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/empty_error_state.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/domain/models/event_models.dart';
import '../../events/presentation/events_providers.dart';
import '../../scanner/domain/models/scan_models.dart';
import '../../scanner/presentation/scan_result_sheet.dart';
import '../../setup/presentation/event_access_gate.dart';
import '../domain/models/registration_models.dart';
import 'roster_controller.dart';

/// Displays only participants who have been checked in for the active event.
class CheckInsScreen extends ConsumerStatefulWidget {
  const CheckInsScreen({super.key});

  @override
  ConsumerState<CheckInsScreen> createState() => _CheckInsScreenState();
}

class _CheckInsScreenState extends ConsumerState<CheckInsScreen>
    with WidgetsBindingObserver {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _pollTimer;
  bool _isResumed = true;
  String? _activeRouteKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startPolling();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    if (resumed == _isResumed) return;
    _isResumed = resumed;
    if (resumed) {
      _silentPoll();
      _startPolling();
    } else {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (_isResumed && mounted) _silentPoll();
    });
  }

  void _silentPoll() {
    final key = _activeRouteKey;
    final hasAccess = ref.read(detEventSessionProvider).value?.hasAccess ?? false;
    if (key != null && hasAccess) {
      ref.read(rosterControllerProvider(key).notifier).refresh(silent: true);
    }
  }

  Future<void> _openDetail(
    BuildContext context, {
    required DetEvent event,
    required Registration registration,
    required List<EventGroup> groups,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.85,
        ),
        child: ScanResultPanel(
          idOrSlug: event.routeKey,
          outcome: ScanSuccess(
            ScanResult(
              alreadyCheckedIn: false,
              method: 'manual_code',
              registration: registration,
            ),
          ),
          groups: groups,
          onScanNext: () => Navigator.of(sheetCtx).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(detEventSessionProvider).value;
    if (session == null || !session.hasAccess) {
      _activeRouteKey = null;
      return Scaffold(
        appBar: AppBar(title: Text(l10n.navCheckIns)),
        body: EventAccessGate(
          session: session ?? const DetEventSessionState(),
        ),
      );
    }

    final eventsAsync = ref.watch(eventsControllerProvider);
    final selected = ref.watch(selectedEventProvider);
    final lastEventId = ref.watch(appSettingsProvider.select((s) => s.lastEventId));

    return eventsAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.navCheckIns)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.navCheckIns)),
        body: EmptyErrorState(
          icon: Icons.cloud_off_rounded,
          title: l10n.noEventsTitle,
          subtitle: err is ApiException ? err.message : err.toString(),
          actionLabel: l10n.retry,
          onAction: () => ref.read(eventsControllerProvider.notifier).refresh(),
        ),
      ),
      data: (result) {
        final activeEvent = resolveActiveEvent(
          result.events,
          selected: selected,
          lastEventId: lastEventId,
        );
        if (activeEvent == null) {
          _activeRouteKey = null;
          return Scaffold(
            appBar: AppBar(title: Text(l10n.navCheckIns)),
            body: EmptyErrorState(
              icon: Icons.event_busy_rounded,
              title: l10n.noEventsTitle,
              actionLabel: l10n.retry,
              onAction: () =>
                  ref.read(eventsControllerProvider.notifier).refresh(),
            ),
          );
        }

        _activeRouteKey = activeEvent.routeKey;
        final rosterAsync =
            ref.watch(rosterControllerProvider(activeEvent.routeKey));

        return Scaffold(
          appBar: AppBar(
            title: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: activeEvent.routeKey,
                dropdownColor: AppTokens.navyDark,
                iconEnabledColor: AppTokens.goldLight,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                isExpanded: true,
                items: [
                  for (final e in result.events)
                    DropdownMenuItem(
                      value: e.routeKey,
                      child: Text(
                        e.isEventDay ? '★ ${e.title}' : e.title,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (nextKey) {
                  if (nextKey == null) return;
                  final found =
                      result.events.firstWhere((e) => e.routeKey == nextKey);
                  ref.read(selectedEventProvider.notifier).select(found);
                },
              ),
            ),
            actions: [
              IconButton(
                tooltip: l10n.retry,
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () => ref
                    .read(rosterControllerProvider(activeEvent.routeKey).notifier)
                    .refresh(),
              ),
            ],
          ),
          body: rosterAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) {
              final isForbidden = err is ForbiddenException;
              return EmptyErrorState(
                icon: isForbidden
                    ? Icons.lock_outline_rounded
                    : Icons.cloud_off_rounded,
                title: isForbidden ? l10n.roleRequiredTitle : l10n.navCheckIns,
                subtitle: err is ApiException ? err.message : err.toString(),
                actionLabel: isForbidden ? l10n.recheckAccess : l10n.retry,
                onAction: () {
                  if (isForbidden) {
                    ref.read(detEventSessionProvider.notifier).recheckAccess();
                  } else {
                    ref
                        .read(
                          rosterControllerProvider(activeEvent.routeKey).notifier,
                        )
                        .refresh();
                  }
                },
              );
            },
            data: (rosterState) {
              final page = rosterState.page;
              final groups = page.groups.isNotEmpty
                  ? page.groups
                  : activeEvent.groups;
              final controller = ref
                  .read(rosterControllerProvider(activeEvent.routeKey).notifier);
              final total = page.summary.total;
              final checkedIn = page.summary.checkedIn;
              final progress = total > 0 ? (checkedIn / total).clamp(0.0, 1.0) : 0.0;

              return Column(
                children: [
                  if (page.isFromCache && page.cachedAt != null)
                    OfflineBanner(
                      message: l10n.offlineBanner(
                        DateTimeUtils.formatCacheAge(page.cachedAt!),
                      ),
                      retryLabel: l10n.retry,
                      onRetry: () => controller.refresh(),
                    ),
                  // Compact checked-in summary bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.spaceLg,
                      AppTokens.spaceMd,
                      AppTokens.spaceLg,
                      AppTokens.spaceSm,
                    ),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppTokens.emeraldSuccess,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.checkedInCountSummary(checkedIn, total),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                color: AppTokens.emeraldSuccess,
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.spaceLg,
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) {
                        controller.setSearchQuery(v);
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: l10n.searchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                tooltip: l10n.clear,
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  controller.setSearchQuery('');
                                  setState(() {});
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  if (groups.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.spaceLg,
                        ),
                        children: [
                          FilterChip(
                            label: Text(l10n.groupUnassigned),
                            selected:
                                rosterState.selectedGroupId == 'unassigned',
                            onSelected: (sel) => controller
                                .setGroupFilter(sel ? 'unassigned' : null),
                          ),
                          const SizedBox(width: 8),
                          for (final g in groups) ...[
                            FilterChip(
                              label: Text(g.name),
                              selected: rosterState.selectedGroupId == g.id,
                              onSelected: (sel) =>
                                  controller.setGroupFilter(sel ? g.id : null),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Expanded(
                    child: page.data.isEmpty
                        ? EmptyErrorState(
                            icon: Icons.how_to_reg_outlined,
                            title: l10n.noCheckInsTitle,
                            subtitle: l10n.noCheckInsSubtitle,
                          )
                        : RefreshIndicator(
                            onRefresh: () => controller.refresh(),
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                AppTokens.spaceLg,
                                4,
                                AppTokens.spaceLg,
                                24,
                              ),
                              itemCount:
                                  page.data.length + (page.hasMore ? 1 : 0),
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                if (index >= page.data.length) {
                                  return Center(
                                    child: TextButton.icon(
                                      onPressed: rosterState.isLoadingMore
                                          ? null
                                          : controller.loadMore,
                                      icon: rosterState.isLoadingMore
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.expand_more_rounded,
                                            ),
                                      label: Text(l10n.loadMore),
                                    ),
                                  );
                                }
                                final reg = page.data[index];
                                return _CheckedInRow(
                                  registration: reg,
                                  onTap: () => _openDetail(
                                    context,
                                    event: activeEvent,
                                    registration: reg,
                                    groups: groups,
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _CheckedInRow extends StatelessWidget {
  const _CheckedInRow({
    required this.registration,
    required this.onTap,
  });

  final Registration registration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor:
                    AppTokens.emeraldSuccess.withValues(alpha: 0.14),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppTokens.emeraldSuccess,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      registration.fullName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        registration.ticketCode,
                        if ((registration.organization ?? '').isNotEmpty)
                          registration.organization!,
                      ].join(' · '),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    if (registration.hasAnyAlert ||
                        (registration.deskNote ?? '').isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (registration.hasAccommodationAlert)
                            StatusBadge(
                              label: l10n.accommodationAlert,
                              tone: BadgeTone.danger,
                              icon: Icons.accessible_rounded,
                              compact: true,
                            ),
                          if (registration.hasDietaryAlert)
                            StatusBadge(
                              label: l10n.dietaryAlert,
                              tone: BadgeTone.danger,
                              icon: Icons.restaurant_rounded,
                              compact: true,
                            ),
                          if ((registration.deskNote ?? '').isNotEmpty)
                            StatusBadge(
                              label: registration.deskNote!,
                              tone: BadgeTone.info,
                              icon: Icons.note_alt_outlined,
                              compact: true,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (registration.checkedInAt != null) ...[
                const SizedBox(width: 8),
                Text(
                  DateTimeUtils.formatMytTime(registration.checkedInAt),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
