import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/adaptive_scaffold.dart';
import '../features/events/presentation/event_workspace_screen.dart';
import '../features/events/presentation/events_hub_screen.dart';
import '../features/members/presentation/members_hub_screen.dart';
import '../features/scanner/presentation/scanner_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/setup/presentation/setup_screen.dart';
import '../features/tickets/presentation/my_tickets_screen.dart';
import '../l10n/app_localizations.dart';

final initialRouteProvider = Provider<String>((ref) => '/setup');

final appRouterProvider = Provider<GoRouter>((ref) {
  final initialLocation = ref.watch(initialRouteProvider);

  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/setup',
        builder: (context, state) => SetupScreen(
          isReconfiguring: state.uri.queryParameters['reconfigure'] == '1',
        ),
      ),
      GoRoute(
        path: '/tickets',
        builder: (context, state) => const MyTicketsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          final l10n = AppLocalizations.of(context);
          return AdaptiveScaffold(
            currentIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) {
              navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              );
            },
            destinations: [
              NavDestinationItem(
                icon: Icons.event_outlined,
                selectedIcon: Icons.event_rounded,
                label: l10n.navEvents,
              ),
              NavDestinationItem(
                icon: Icons.qr_code_scanner_outlined,
                selectedIcon: Icons.qr_code_scanner_rounded,
                label: l10n.navScan,
              ),
              NavDestinationItem(
                icon: Icons.badge_outlined,
                selectedIcon: Icons.badge_rounded,
                label: l10n.navMembers,
              ),
              NavDestinationItem(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings_rounded,
                label: l10n.navSettings,
              ),
            ],
            body: navigationShell,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/events',
                builder: (context, state) => const EventsHubScreen(),
                routes: [
                  GoRoute(
                    path: ':idOrSlug',
                    builder: (context, state) => EventWorkspaceScreen(
                      idOrSlug: state.pathParameters['idOrSlug']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/scan',
                builder: (context, state) => ScannerScreen(
                  initialEventKey: state.uri.queryParameters['event'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/members',
                builder: (context, state) => const MembersHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
