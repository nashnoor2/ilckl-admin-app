import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Clean access gate shown when the user is signed out, lacks `staff`/`admin`
/// permission for the scanner, has an unconfirmed email, or verification failed.
class EventAccessGate extends ConsumerStatefulWidget {
  const EventAccessGate({
    super.key,
    required this.session,
  });

  final DetEventSessionState session;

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
    await ref.read(detEventSessionProvider.notifier).signOut();
    if (mounted) context.go('/login');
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
          l10n.signInTitle,
          l10n.supabaseSignInSubtitle,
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
          l10n.roleRequiredSubtitle(
            session.user?.email ?? session.email ?? '-',
            _localizedRole(l10n, session.user?.displayRole ?? 'member'),
          ),
        ),
    };

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.spaceXl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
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
              if (session.isConfigured) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.recheckCacheHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: AppTokens.spaceLg),
                FilledButton.icon(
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
                OutlinedButton(
                  onPressed: () => context.push('/login?switch=1'),
                  child: Text(l10n.switchAccount),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: _signOut,
                  child: Text(l10n.signOut),
                ),
              ] else ...[
                const SizedBox(height: AppTokens.spaceLg),
                FilledButton.icon(
                  onPressed: () => context.go('/login'),
                  icon: const Icon(Icons.login_rounded),
                  label: Text(l10n.signIn),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _localizedRole(AppLocalizations l10n, String raw) =>
      switch (raw.toLowerCase()) {
        'member' => l10n.roleMember,
        'participant' => l10n.roleParticipant,
        _ => raw,
      };
}
