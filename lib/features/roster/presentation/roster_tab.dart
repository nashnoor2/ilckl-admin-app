import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/empty_error_state.dart';
import '../../../core/widgets/kpi_tile.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/domain/models/event_models.dart';
import '../../setup/presentation/event_access_gate.dart';
import '../domain/models/registration_models.dart';
import 'registration_detail_sheet.dart';
import 'roster_controller.dart';
import 'walk_in_sheet.dart';

class RosterTab extends ConsumerStatefulWidget {
  const RosterTab({
    super.key,
    required this.idOrSlug,
    this.initialGroups = const [],
  });

  final String idOrSlug;
  final List<EventGroup> initialGroups;

  @override
  ConsumerState<RosterTab> createState() => _RosterTabState();
}

class _RosterTabState extends ConsumerState<RosterTab>
    with WidgetsBindingObserver {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _pollTimer;
  bool _isResumed = true;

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
      final hasAccess =
          ref.read(detEventSessionProvider).value?.hasStaffOrAdminAccess ?? false;
      if (hasAccess) {
        ref
            .read(rosterControllerProvider(widget.idOrSlug).notifier)
            .refresh(silent: true);
      }
      _startPolling();
    } else {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!_isResumed || !mounted) return;
      final hasAccess =
          ref.read(detEventSessionProvider).value?.hasStaffOrAdminAccess ?? false;
      if (!hasAccess) return;
      ref
          .read(rosterControllerProvider(widget.idOrSlug).notifier)
          .refresh(silent: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(detEventSessionProvider).value;
    if (session == null || !session.hasStaffOrAdminAccess) {
      return EventAccessGate(
        session: session ?? const DetEventSessionState(),
      );
    }

    final rosterAsync = ref.watch(rosterControllerProvider(widget.idOrSlug));

    return rosterAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) {
        final message = err is ApiException ? err.message : err.toString();
        return EmptyErrorState(
          icon: err is ForbiddenException
              ? Icons.lock_outline_rounded
              : Icons.cloud_off_rounded,
          title: err is ForbiddenException
              ? l10n.scopeLockedTitle
              : l10n.tabRoster,
          subtitle: message,
          actionLabel: err is ForbiddenException ? l10n.recheckAccess : l10n.retry,
          onAction: () {
            if (err is ForbiddenException) {
              ref.read(detEventSessionProvider.notifier).recheckAccess();
            } else {
              ref
                  .read(rosterControllerProvider(widget.idOrSlug).notifier)
                  .refresh();
            }
          },
        );
      },
      data: (rosterState) {
        final page = rosterState.page;
        final groups =
            page.groups.isNotEmpty ? page.groups : widget.initialGroups;
        final summary = page.summary;
        final controller =
            ref.read(rosterControllerProvider(widget.idOrSlug).notifier);

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => WalkInSheet.show(
              context,
              idOrSlug: widget.idOrSlug,
              groups: groups,
            ),
            icon: const Icon(Icons.person_add_rounded),
            label: Text(l10n.walkInAction),
          ),
          body: Column(
            children: [
              if (page.isFromCache && page.cachedAt != null)
                OfflineBanner(
                  message: l10n.offlineBanner(
                    DateTimeUtils.formatCacheAge(page.cachedAt!),
                  ),
                  retryLabel: l10n.retry,
                  onRetry: () => controller.refresh(),
                ),
              // KPI strip
              SizedBox(
                height: 88,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.spaceLg,
                    vertical: 8,
                  ),
                  children: [
                    KpiTile(
                      label: l10n.kpiTotal,
                      value: '${summary.total}',
                      icon: Icons.groups_rounded,
                      onTap: () =>
                          controller.setStatusFilter(RosterStatusFilter.all),
                    ),
                    const SizedBox(width: 8),
                    KpiTile(
                      label: l10n.kpiCheckedIn,
                      value: '${summary.checkedIn}',
                      accentColor: AppTokens.emeraldSuccess,
                      icon: Icons.check_circle_rounded,
                      onTap: () => controller
                          .setStatusFilter(RosterStatusFilter.checkedIn),
                    ),
                    const SizedBox(width: 8),
                    KpiTile(
                      label: l10n.kpiPending,
                      value: '${summary.pending}',
                      accentColor: AppTokens.amberWarning,
                      icon: Icons.schedule_rounded,
                      onTap: () => controller
                          .setStatusFilter(RosterStatusFilter.registered),
                    ),
                    const SizedBox(width: 8),
                    KpiTile(
                      label: l10n.kpiPreReg,
                      value: '${summary.preReg}',
                      icon: Icons.event_available_rounded,
                      onTap: () =>
                          controller.setStatusFilter(RosterStatusFilter.preReg),
                    ),
                    const SizedBox(width: 8),
                    KpiTile(
                      label: l10n.kpiWalkIn,
                      value: '${summary.walkIn}',
                      icon: Icons.directions_walk_rounded,
                      onTap: () =>
                          controller.setStatusFilter(RosterStatusFilter.walkIn),
                    ),
                  ],
                ),
              ),
              // Search field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceLg),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: controller.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: l10n.rosterSearchHint,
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
              const SizedBox(height: 8),
              // Status filter pills
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.spaceLg,
                  ),
                  children: [
                    for (final (filter, label) in [
                      (RosterStatusFilter.all, l10n.filterAll),
                      (RosterStatusFilter.checkedIn, l10n.filterCheckedIn),
                      (RosterStatusFilter.registered, l10n.filterRegistered),
                      (RosterStatusFilter.preReg, l10n.filterPreReg),
                      (RosterStatusFilter.walkIn, l10n.filterWalkIn),
                    ]) ...[
                      ChoiceChip(
                        label: Text(label),
                        selected: rosterState.statusFilter == filter,
                        onSelected: (_) => controller.setStatusFilter(filter),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              if (groups.isNotEmpty) ...[
                const SizedBox(height: 4),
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
                        selected: rosterState.selectedGroupId == 'unassigned',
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
              const SizedBox(height: 6),
              // List
              Expanded(
                child: page.data.isEmpty
                    ? EmptyErrorState(
                        icon: Icons.person_search_rounded,
                        title: l10n.rosterEmpty,
                      )
                    : RefreshIndicator(
                        onRefresh: () => controller.refresh(),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppTokens.spaceLg,
                            4,
                            AppTokens.spaceLg,
                            96,
                          ),
                          itemCount:
                              page.data.length + (page.hasMore ? 1 : 0),
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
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
                                      : const Icon(Icons.expand_more_rounded),
                                  label: Text(l10n.loading),
                                ),
                              );
                            }

                            final reg = page.data[index];
                            return _RegistrationRow(
                              registration: reg,
                              onTap: () => RegistrationDetailSheet.show(
                                context,
                                idOrSlug: widget.idOrSlug,
                                registration: reg,
                                groups: groups,
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RegistrationRow extends StatelessWidget {
  const _RegistrationRow({
    required this.registration,
    required this.onTap,
  });

  final Registration registration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final checkedIn = registration.isCheckedIn;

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
                backgroundColor: checkedIn
                    ? AppTokens.emeraldSuccess.withValues(alpha: 0.14)
                    : AppTokens.amberWarning.withValues(alpha: 0.16),
                child: Icon(
                  checkedIn
                      ? Icons.check_circle_rounded
                      : Icons.schedule_rounded,
                  color: checkedIn
                      ? AppTokens.emeraldSuccess
                      : AppTokens.amberWarning,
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
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusBadge(
                    label: checkedIn
                        ? l10n.filterCheckedIn
                        : l10n.filterRegistered,
                    tone: checkedIn ? BadgeTone.success : BadgeTone.warning,
                    compact: true,
                  ),
                  if (registration.checkedInAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      DateTimeUtils.formatMytTime(registration.checkedInAt),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
