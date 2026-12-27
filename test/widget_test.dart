import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/providers/core_providers.dart';
import 'package:ilckl_admin_app/core/storage/app_preferences.dart';
import 'package:ilckl_admin_app/core/theme/app_theme.dart';
import 'package:ilckl_admin_app/core/widgets/adaptive_scaffold.dart';
import 'package:ilckl_admin_app/features/events/domain/models/event_models.dart';
import 'package:ilckl_admin_app/features/events/presentation/events_hub_screen.dart';
import 'package:ilckl_admin_app/features/events/presentation/events_providers.dart';
import 'package:ilckl_admin_app/features/members/presentation/member_admin_tab.dart';
import 'package:ilckl_admin_app/features/roster/domain/models/registration_models.dart';
import 'package:ilckl_admin_app/features/scanner/domain/models/scan_models.dart';
import 'package:ilckl_admin_app/features/scanner/presentation/scan_result_sheet.dart';
import 'package:ilckl_admin_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithApp(
  Widget child, {
  Locale locale = const Locale('en'),
  double textScale = 1.0,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('AdaptiveScaffold renders NavigationBar on phone and NavigationRail on tablet',
      (tester) async {
    const items = [
      NavDestinationItem(
        icon: Icons.event_outlined,
        selectedIcon: Icons.event_rounded,
        label: 'Events',
      ),
      NavDestinationItem(
        icon: Icons.qr_code_scanner_outlined,
        selectedIcon: Icons.qr_code_scanner_rounded,
        label: 'Scan',
      ),
    ];

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrapWithApp(
        AdaptiveScaffold(
          currentIndex: 0,
          onDestinationSelected: (_) {},
          destinations: items,
          body: const Text('Body'),
        ),
      ),
    );
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    tester.view.physicalSize = const Size(900, 1024);
    await tester.pumpWidget(
      _wrapWithApp(
        AdaptiveScaffold(
          currentIndex: 0,
          onDestinationSelected: (_) {},
          destinations: items,
          body: const Text('Body'),
        ),
      ),
    );
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('EventsHubScreen pins Event Day CTA banner for phase == during',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _wrapWithApp(
        const EventsHubScreen(),
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
          eventsControllerProvider.overrideWith(
            () => _FixedEventsController(
              const EventsListResult(
                events: [
                  DetEvent(
                    id: '1',
                    slug: 'det-2026',
                    title: 'DET Symposium 2026',
                    phase: 'during',
                    preRegOpen: false,
                    walkInOpen: true,
                    venue: 'KL Convention Centre',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Event Day Active'), findsOneWidget);
    expect(find.text('Open Scanner'), findsOneWidget);
    expect(find.text('DET Symposium 2026'), findsOneWidget);
  });

  testWidgets('ScanResultPanel highlights accommodation & dietary alerts and 48dp undo',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _wrapWithApp(
        Scaffold(
          body: ScanResultPanel(
            idOrSlug: 'ev-1',
            outcome: const ScanAlreadyCheckedIn(
              ScanResult(
                alreadyCheckedIn: true,
                method: 'qr_hmac',
                registration: Registration(
                  id: 'r1',
                  ticketCode: 'PAR-XYZ789',
                  fullName: 'Farah binti Yusof',
                  status: 'checked_in',
                  accessibilityNeeds: 'Wheelchair ramp',
                  dietaryRequirements: 'Vegetarian',
                ),
              ),
            ),
            groups: const [],
            onScanNext: () {},
          ),
        ),
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Already Checked In'), findsOneWidget);
    expect(find.textContaining('Wheelchair ramp'), findsOneWidget);
    expect(find.textContaining('Vegetarian'), findsOneWidget);

    final undoSize = tester.getSize(find.widgetWithText(OutlinedButton, 'Undo Check-In'));
    expect(undoSize.height, greaterThanOrEqualTo(48));
  });

  testWidgets('MemberAdminTab defaults to pending API notice with zero mock data',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _wrapWithApp(
        const Scaffold(body: MemberAdminTab()),
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Admin API Pending Backend Rollout'), findsOneWidget);
    expect(find.text('Ahmad bin Ali'), findsNothing);
  });

  testWidgets('Bahasa Melayu localization renders cleanly at 1.6x text scale',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _wrapWithApp(
        const Scaffold(body: MemberAdminTab()),
        locale: const Locale('ms'),
        textScale: 1.6,
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('API Admin Menunggu Pelancaran Pelayan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FixedEventsController extends EventsController {
  _FixedEventsController(this._result);
  final EventsListResult _result;

  @override
  Future<EventsListResult> build() async => _result;
}
