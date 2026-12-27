import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/empty_error_state.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../data/tickets_repository.dart';
import '../domain/models/ticket_models.dart';

final ticketsRepositoryProvider = Provider<TicketsRepository>((ref) {
  return TicketsRepository(
    dio: ref.watch(detEventDioProvider),
    cacheStore: ref.watch(jsonCacheStoreProvider),
  );
});

final myTicketsProvider = FutureProvider<TicketsResult>((ref) async {
  final session = await ref.watch(detEventSessionProvider.future);
  final ownerKey = session.ticketCacheOwnerKey;
  if (ownerKey == null) {
    throw const UnauthorizedException('Sign in to view your event tickets.');
  }
  return ref.watch(ticketsRepositoryProvider).fetchMyTickets(ownerKey: ownerKey);
});

class MyTicketsScreen extends ConsumerWidget {
  const MyTicketsScreen({super.key});

  void _openFullscreenQr(BuildContext context, EventTicket ticket) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.white,
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: AppTokens.navyPrimary,
            foregroundColor: Colors.white,
            title: Text(ticket.eventTitle, overflow: TextOverflow.ellipsis),
          ),
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    QrImageView(
                      data: ticket.qrData,
                      size: 260,
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(height: 20),
                    SelectableText(
                      ticket.ticketCode,
                      style: const TextStyle(
                        color: AppTokens.navyDark,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.ticketQrNote,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTokens.navyPrimary),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text(l10n.close),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ticketsAsync = ref.watch(myTicketsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myTicketsTitle),
        actions: [
          IconButton(
            tooltip: l10n.retry,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(myTicketsProvider),
          ),
        ],
      ),
      body: ticketsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) {
          final isUnauth = err is UnauthorizedException;
          return EmptyErrorState(
            icon: isUnauth
                ? Icons.login_rounded
                : Icons.confirmation_number_outlined,
            title: isUnauth ? l10n.authNotConfiguredTitle : l10n.myTicketsTitle,
            subtitle: err is ApiException ? err.message : err.toString(),
            actionLabel: isUnauth ? l10n.signIn : l10n.retry,
            onAction: () => isUnauth
                ? context.push('/setup?reconfigure=1')
                : ref.invalidate(myTicketsProvider),
          );
        },
        data: (result) {
          if (result.tickets.isEmpty) {
            return EmptyErrorState(
              icon: Icons.confirmation_number_outlined,
              title: l10n.noTicketsTitle,
              subtitle: l10n.noTicketsSubtitle,
              actionLabel: l10n.retry,
              onAction: () => ref.invalidate(myTicketsProvider),
            );
          }

          return Column(
            children: [
              if (result.isFromCache && result.cachedAt != null)
                OfflineBanner(
                  message: l10n.offlineBanner(
                    DateTimeUtils.formatCacheAge(result.cachedAt!),
                  ),
                  retryLabel: l10n.retry,
                  onRetry: () => ref.invalidate(myTicketsProvider),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => ref.invalidate(myTicketsProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppTokens.spaceLg),
                    itemCount: result.tickets.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final ticket = result.tickets[index];
                      return _TicketCard(
                        ticket: ticket,
                        onExpandQr: () => _openFullscreenQr(context, ticket),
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
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({
    required this.ticket,
    required this.onExpandQr,
  });

  final EventTicket ticket;
  final VoidCallback onExpandQr;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timeRange =
        DateTimeUtils.formatShortTimeRange(ticket.startTime, ticket.endTime);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTokens.navyPrimary, AppTokens.navyDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        border: Border.all(color: AppTokens.goldAccent, width: 1.5),
      ),
      padding: const EdgeInsets.all(AppTokens.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StatusBadge(
                label: ticket.isCheckedIn
                    ? l10n.filterCheckedIn
                    : l10n.filterRegistered,
                tone: ticket.isCheckedIn ? BadgeTone.success : BadgeTone.gold,
                icon: ticket.isCheckedIn
                    ? Icons.check_circle_rounded
                    : Icons.confirmation_number_rounded,
                compact: true,
              ),
              const Spacer(),
              if ((ticket.groupName ?? '').isNotEmpty)
                StatusBadge(
                  label: ticket.groupName!,
                  tone: BadgeTone.info,
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            ticket.eventTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [
              DateTimeUtils.formatIsoDate(ticket.eventDate),
              if (timeRange.isNotEmpty) timeRange,
              if ((ticket.venue ?? '').isNotEmpty) ticket.venue!,
            ].join(' · '),
            style: const TextStyle(
              color: Color(0xFFDCE6F7),
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 16),
          if (ticket.qrData.isNotEmpty)
            Center(
              child: InkWell(
                onTap: onExpandQr,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: QrImageView(
                    data: ticket.qrData,
                    size: 160,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${l10n.ticketCodeLabel}: ',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              SelectableText(
                ticket.ticketCode,
                style: const TextStyle(
                  color: AppTokens.goldLight,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              IconButton(
                tooltip: l10n.copy,
                icon: const Icon(Icons.copy_rounded, color: AppTokens.goldLight),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: ticket.ticketCode));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.copied)),
                  );
                },
              ),
            ],
          ),
          if (ticket.checkedInAt != null)
            Text(
              l10n.checkedInAt(DateTimeUtils.formatMytDateTime(ticket.checkedInAt)),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF6EE7B7),
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: AppTokens.goldAccent),
            ),
            onPressed: onExpandQr,
            icon: const Icon(Icons.fullscreen_rounded),
            label: Text(l10n.expandQr),
          ),
        ],
      ),
    );
  }
}
