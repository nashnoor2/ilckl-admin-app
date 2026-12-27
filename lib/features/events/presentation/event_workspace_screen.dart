import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/empty_error_state.dart';
import '../../../core/widgets/kpi_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../../roster/presentation/roster_tab.dart';
import '../../roster/presentation/walk_in_sheet.dart';
import '../../setup/presentation/event_access_gate.dart';
import '../domain/models/event_models.dart';
import 'events_providers.dart';

class EventWorkspaceScreen extends ConsumerWidget {
  const EventWorkspaceScreen({
    super.key,
    required this.idOrSlug,
    this.initialEvent,
    this.embeddedInSplitView = false,
  });

  final String idOrSlug;
  final DetEvent? initialEvent;
  final bool embeddedInSplitView;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detailAsync = ref.watch(eventDetailProvider(idOrSlug));
    final event = detailAsync.value ?? initialEvent;
    final session = ref.watch(detEventSessionProvider).value;
    final hasAccess = session?.hasStaffOrAdminAccess ?? false;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !embeddedInSplitView,
          title: Text(
            event?.title ?? idOrSlug,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (hasAccess)
              IconButton(
                tooltip: l10n.walkInAction,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                onPressed: () => WalkInSheet.show(
                  context,
                  idOrSlug: idOrSlug,
                  groups: event?.groups ?? const [],
                ),
              ),
            IconButton(
              tooltip: l10n.openScanner,
              icon: const Icon(Icons.qr_code_scanner_rounded),
              onPressed: () {
                if (event != null) {
                  ref.read(selectedEventProvider.notifier).select(event);
                }
                context.go('/scan?event=${Uri.encodeComponent(idOrSlug)}');
              },
            ),
          ],
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: AppTokens.goldAccent,
            indicatorWeight: 3,
            tabs: [
              Tab(text: l10n.tabRoster),
              Tab(text: l10n.tabStats),
              Tab(text: l10n.tabAudit),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            RosterTab(
              idOrSlug: idOrSlug,
              initialGroups: event?.groups ?? const [],
            ),
            _EventStatsTab(idOrSlug: idOrSlug),
            _AuditLogsTab(eventId: event?.id),
          ],
        ),
      ),
    );
  }
}

class _EventStatsTab extends ConsumerWidget {
  const _EventStatsTab({required this.idOrSlug});
  final String idOrSlug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(detEventSessionProvider).value;
    if (session == null || !session.hasStaffOrAdminAccess) {
      return EventAccessGate(
        session: session ?? const DetEventSessionState(),
        customSubtitle: session?.isConfigured == true
            ? null
            : l10n.adminRoleRequiredStats,
      );
    }
    if (!session.canViewAdminTabs) {
      return EmptyErrorState(
        icon: Icons.lock_outline_rounded,
        iconColor: AppTokens.amberWarning,
        title: l10n.scopeLockedTitle,
        subtitle: l10n.adminRoleRequiredStats,
        actionLabel: l10n.recheckAccess,
        onAction: () =>
            ref.read(detEventSessionProvider.notifier).recheckAccess(),
      );
    }

    final statsAsync = ref.watch(eventStatsProvider(idOrSlug));
    return statsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) {
        if (err is ForbiddenException) {
          return EmptyErrorState(
            icon: Icons.lock_outline_rounded,
            iconColor: AppTokens.amberWarning,
            title: l10n.scopeLockedTitle,
            subtitle: l10n.adminRoleRequiredStats,
            actionLabel: l10n.recheckAccess,
            onAction: () =>
                ref.read(detEventSessionProvider.notifier).recheckAccess(),
          );
        }
        return EmptyErrorState(
          icon: Icons.bar_chart_rounded,
          title: l10n.tabStats,
          subtitle: err is ApiException ? err.message : err.toString(),
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(eventStatsProvider(idOrSlug)),
        );
      },
      data: (stats) {
        final entries = stats.scalarEntries;
        if (entries.isEmpty) {
          return EmptyErrorState(
            icon: Icons.bar_chart_rounded,
            title: l10n.tabStats,
            subtitle: '—',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(eventStatsProvider(idOrSlug)),
          child: GridView.builder(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.7,
            ),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final e = entries[index];
              final prettyLabel = e.key
                  .replaceAll('.', ' · ')
                  .replaceAll('_', ' ');
              return KpiTile(label: prettyLabel, value: e.value);
            },
          ),
        );
      },
    );
  }
}

class _AuditLogsTab extends ConsumerWidget {
  const _AuditLogsTab({required this.eventId});
  final String? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(detEventSessionProvider).value;
    if (session == null || !session.hasStaffOrAdminAccess) {
      return EventAccessGate(
        session: session ?? const DetEventSessionState(),
        customSubtitle: session?.isConfigured == true
            ? null
            : l10n.adminRoleRequiredAudit,
      );
    }
    if (!session.canViewAdminTabs) {
      return EmptyErrorState(
        icon: Icons.lock_outline_rounded,
        iconColor: AppTokens.amberWarning,
        title: l10n.scopeLockedTitle,
        subtitle: l10n.adminRoleRequiredAudit,
        actionLabel: l10n.recheckAccess,
        onAction: () =>
            ref.read(detEventSessionProvider.notifier).recheckAccess(),
      );
    }

    final logsAsync = ref.watch(auditLogsProvider(eventId));
    return logsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) {
        if (err is ForbiddenException) {
          return EmptyErrorState(
            icon: Icons.lock_outline_rounded,
            iconColor: AppTokens.amberWarning,
            title: l10n.scopeLockedTitle,
            subtitle: l10n.adminRoleRequiredAudit,
            actionLabel: l10n.recheckAccess,
            onAction: () =>
                ref.read(detEventSessionProvider.notifier).recheckAccess(),
          );
        }
        return EmptyErrorState(
          icon: Icons.history_rounded,
          title: l10n.tabAudit,
          subtitle: err is ApiException ? err.message : err.toString(),
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(auditLogsProvider(eventId)),
        );
      },
      data: (logs) {
        if (logs.isEmpty) {
          return EmptyErrorState(
            icon: Icons.history_toggle_off_rounded,
            title: l10n.noAuditLogs,
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(auditLogsProvider(eventId)),
          child: ListView.separated(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            itemCount: logs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final log = logs[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.receipt_long_rounded),
                  title: Text(
                    log.action,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    [
                      if ((log.actor ?? '').isNotEmpty) log.actor!,
                      if ((log.target ?? '').isNotEmpty) log.target!,
                      DateTimeUtils.formatMytDateTime(log.createdAt),
                    ].join(' · '),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
