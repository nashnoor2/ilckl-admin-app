import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../members/presentation/members_providers.dart';
import '../domain/event_auth_provider.dart';

/// Shared access-gate card shown on DET Event staff/admin surfaces when the
/// user is not signed in, lacks `staff`/`admin` role (`member`/`participant`),
/// has an unconfirmed Supabase email, or server verification failed closed.
class EventAccessGate extends ConsumerStatefulWidget {
  const EventAccessGate({
    super.key,
    required this.session,
    this.customSubtitle,
    this.embedded = false,
  });

  final DetEventSessionState session;
  final String? customSubtitle;
  final bool embedded;

  @override
  ConsumerState<EventAccessGate> createState() => _EventAccessGateState();
}

class _EventAccessGateState extends ConsumerState<EventAccessGate> {
  bool _checking = false;

  Future<void> _recheck() async {
    setState(() => _checking = true);
    try {
      await ref.read(detEventSessionProvider.notifier).recheckAccess();
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _signOut() async {
    if (widget.session.mode == EventAuthMode.clerkJwt) {
      await ref.read(detEventSessionProvider.notifier).signOutClerk();
    } else if (widget.session.mode == EventAuthMode.supabaseJwt) {
      await ref.read(ilcklAuthControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final session = widget.session;

    final (icon, iconColor, title, subtitle) = switch (session.issue) {
      EventAccessIssue.notConfigured => (
          Icons.login_rounded,
          scheme.primary,
          l10n.authNotConfiguredTitle,
          widget.customSubtitle ?? l10n.supabaseSignInSubtitle,
        ),
      EventAccessIssue.emailUnconfirmed => (
          Icons.mark_email_unread_outlined,
          AppTokens.amberWarning,
          l10n.emailUnconfirmedTitle,
          session.issueMessage ?? l10n.emailUnconfirmedSubtitle,
        ),
      EventAccessIssue.verificationFailed => (
          Icons.cloud_off_rounded,
          AppTokens.amberWarning,
          l10n.verificationFailedTitle,
          session.issueMessage ?? l10n.recheckCacheHint,
        ),
      EventAccessIssue.roleRequired || EventAccessIssue.none => (
          Icons.lock_outline_rounded,
          AppTokens.amberWarning,
          l10n.roleRequiredTitle,
          widget.customSubtitle ??
              l10n.roleRequiredSubtitle(
                session.user?.email ?? session.email ?? '-',
                _localizedRole(l10n, session.user?.displayRole ?? 'member'),
              ),
        ),
    };

    final uuid = session.supabaseUserId;

    final content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: iconColor),
            ),
          ),
          const SizedBox(height: AppTokens.spaceLg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: AppTokens.spaceSm),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          if (session.isConfigured && session.issue != EventAccessIssue.notConfigured) ...[
            const SizedBox(height: 6),
            Text(
              l10n.recheckCacheHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ],
          if (uuid != null && uuid.isNotEmpty) ...[
            const SizedBox(height: AppTokens.spaceLg),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.supabaseUuidLabel,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          uuid,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.copy,
                        icon: const Icon(Icons.copy_rounded),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: uuid));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.copied)),
                          );
                        },
                      ),
                    ],
                  ),
                  Text(
                    l10n.copyUuidHint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppTokens.spaceLg),
          if (session.isConfigured) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTokens.goldAccent,
                foregroundColor: AppTokens.navyDark,
              ),
              onPressed: () => context.push('/tickets'),
              icon: const Icon(Icons.confirmation_number_outlined),
              label: Text(l10n.viewMyTickets),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _checking ? null : _recheck,
              icon: _checking
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
              label: Text(l10n.recheckAccess),
            ),
            const SizedBox(height: 10),
            if (session.mode == EventAuthMode.supabaseJwt) ...[
              OutlinedButton.icon(
                onPressed: () => context.go('/members'),
                icon: const Icon(Icons.badge_outlined),
                label: Text(l10n.continueToMembers),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => context.push('/setup?reconfigure=1'),
                    child: Text(l10n.switchSignInMethod),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: _signOut,
                    child: Text(l10n.signOut),
                  ),
                ),
              ],
            ),
          ] else ...[
            FilledButton.icon(
              onPressed: () => context.push('/setup?reconfigure=1'),
              icon: const Icon(Icons.login_rounded),
              label: Text(l10n.signIn),
            ),
          ],
        ],
      ),
    );

    if (widget.embedded) return content;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.spaceXl),
        child: content,
      ),
    );
  }

  String _localizedRole(AppLocalizations l10n, String raw) {
    return switch (raw.toLowerCase()) {
      'member' => l10n.roleMember,
      'participant' => l10n.roleParticipant,
      _ => raw,
    };
  }
}
