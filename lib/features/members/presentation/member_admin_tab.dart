import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/empty_error_state.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/models/member_models.dart';
import 'members_providers.dart';

class MemberAdminTab extends ConsumerStatefulWidget {
  const MemberAdminTab({super.key});

  @override
  ConsumerState<MemberAdminTab> createState() => _MemberAdminTabState();
}

class _MemberAdminTabState extends ConsumerState<MemberAdminTab> {
  String _search = '';
  MembershipStatus? _statusFilter;
  int _reloadTick = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(memberAdminRepositoryProvider);

    if (!repo.isAvailable) {
      return EmptyErrorState(
        icon: Icons.construction_rounded,
        iconColor: AppTokens.amberWarning,
        title: l10n.memberAdminPendingTitle,
        subtitle: l10n.memberAdminPendingSubtitle,
      );
    }

    return FutureBuilder(
      key: ValueKey('$_search-${_statusFilter?.name}-$_reloadTick'),
      future: repo.listMembers(search: _search, status: _statusFilter),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          if (snapshot.hasError) {
            return EmptyErrorState(
              icon: Icons.error_outline_rounded,
              title: l10n.tabMemberAdmin,
              subtitle: snapshot.error.toString(),
            );
          }
          return const Center(child: CircularProgressIndicator());
        }
        final page = snapshot.data!;

        return Column(
          children: [
            if (page.isDebugPreview)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                color: AppTokens.amberBgLight,
                child: Text(
                  l10n.memberAdminDebugNotice,
                  style: const TextStyle(
                    color: AppTokens.amberTextLight,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.spaceLg),
              child: TextField(
                decoration: InputDecoration(
                  hintText: l10n.search,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.spaceLg,
                ),
                children: [
                  ChoiceChip(
                    label: Text(l10n.filterAll),
                    selected: _statusFilter == null,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                  const SizedBox(width: 8),
                  for (final s in [
                    MembershipStatus.pending,
                    MembershipStatus.active,
                    MembershipStatus.expired,
                    MembershipStatus.rejected,
                  ]) ...[
                    ChoiceChip(
                      label: Text(s.localizedLabel(l10n)),
                      selected: _statusFilter == s,
                      onSelected: (_) => setState(() => _statusFilter = s),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppTokens.spaceLg),
                itemCount: page.data.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final m = page.data[idx];
                  final tone = switch (m.membershipStatus) {
                    MembershipStatus.active => BadgeTone.success,
                    MembershipStatus.pending => BadgeTone.warning,
                    MembershipStatus.expired => BadgeTone.gold,
                    _ => BadgeTone.danger,
                  };
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  m.fullName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              StatusBadge(
                                label: m.membershipStatus.localizedLabel(l10n),
                                tone: tone,
                                compact: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            [
                              m.email,
                              if (m.okuCategory != null)
                                m.okuCategory!.localizedLabel(l10n),
                              if ((m.membershipNo ?? '').isNotEmpty)
                                m.membershipNo!,
                            ].join(' · '),
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          if (m.membershipStatus ==
                              MembershipStatus.pending) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () async {
                                      await repo.rejectMember(m.id);
                                      if (mounted) {
                                        setState(() => _reloadTick++);
                                      }
                                    },
                                    child: Text(l10n.reject),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          AppTokens.emeraldSuccess,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () async {
                                      await repo.approveMember(m.id);
                                      if (mounted) {
                                        setState(() => _reloadTick++);
                                      }
                                    },
                                    child: Text(l10n.approve),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
