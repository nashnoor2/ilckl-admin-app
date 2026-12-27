import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/empty_error_state.dart';
import '../../../l10n/app_localizations.dart';
import 'ilckl_login_screen.dart';
import 'member_admin_tab.dart';
import 'member_profile_screen.dart';
import 'members_providers.dart';
import 'membership_application_form.dart';

class MembersHubScreen extends ConsumerWidget {
  const MembersHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final authAsync = ref.watch(ilcklAuthControllerProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.membersTitle),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: AppTokens.goldAccent,
            indicatorWeight: 3,
            tabs: [
              Tab(text: l10n.tabMyAccount),
              Tab(text: l10n.tabCatalog),
              Tab(text: l10n.tabMemberAdmin),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            authAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => EmptyErrorState(
                icon: Icons.error_outline_rounded,
                title: l10n.tabMyAccount,
                subtitle: err.toString(),
                actionLabel: l10n.retry,
                onAction: () => ref.invalidate(ilcklAuthControllerProvider),
              ),
              data: (authState) {
                return switch (authState.status) {
                  IlcklAuthStatus.unauthenticated => IlcklLoginView(
                      sessionExpired: authState.sessionExpired,
                    ),
                  IlcklAuthStatus.noLinkedMember => EmptyErrorState(
                      icon: Icons.person_add_alt_rounded,
                      title: l10n.noLinkedMemberTitle,
                      subtitle: l10n.noLinkedMemberSubtitle,
                      actionLabel: l10n.signOut,
                      onAction: () => ref
                          .read(ilcklAuthControllerProvider.notifier)
                          .logout(),
                    ),
                  IlcklAuthStatus.authenticated =>
                    MemberProfileView(member: authState.member!),
                };
              },
            ),
            const MembershipCatalogAndApplyTab(),
            const MemberAdminTab(),
          ],
        ),
      ),
    );
  }
}
