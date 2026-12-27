import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/config/app_env.dart';
import 'package:ilckl_admin_app/core/providers/core_providers.dart';
import 'package:ilckl_admin_app/core/storage/app_preferences.dart';
import 'package:ilckl_admin_app/core/theme/app_theme.dart';
import 'package:ilckl_admin_app/core/widgets/adaptive_scaffold.dart';
import 'package:ilckl_admin_app/features/roster/domain/models/registration_models.dart';
import 'package:ilckl_admin_app/features/scanner/domain/models/scan_models.dart';
import 'package:ilckl_admin_app/features/scanner/presentation/scan_result_sheet.dart';
import 'package:ilckl_admin_app/features/settings/presentation/settings_screen.dart';
import 'package:ilckl_admin_app/features/setup/domain/det_event_user.dart';
import 'package:ilckl_admin_app/features/setup/domain/event_auth_provider.dart';
import 'package:ilckl_admin_app/features/setup/presentation/event_access_gate.dart';
import 'package:ilckl_admin_app/features/setup/presentation/setup_screen.dart';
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

class _FixedSessionController extends DetEventSessionController {
  _FixedSessionController(this._session);
  final DetEventSessionState _session;

  @override
  Future<DetEventSessionState> build() async => _session;
}

void main() {
  testWidgets(
      'AdaptiveScaffold renders NavigationBar on phone and NavigationRail on tablet',
      (tester) async {
    const items = [
      NavDestinationItem(
        icon: Icons.qr_code_scanner_outlined,
        selectedIcon: Icons.qr_code_scanner_rounded,
        label: 'Scan',
      ),
      NavDestinationItem(
        icon: Icons.fact_check_outlined,
        selectedIcon: Icons.fact_check_rounded,
        label: 'Check-Ins',
      ),
      NavDestinationItem(
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings_rounded,
        label: 'Settings',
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

  testWidgets(
      'SetupScreen exposes dual-login with zero server URL, API key, or local presets',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _wrapWithApp(
        const SetupScreen(),
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ILCKL Login'), findsOneWidget);
    expect(find.text('Clerk Sign-In'), findsOneWidget);
    expect(find.text('ILCKL Scanner'), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);

    expect(find.textContaining('LIVE KEY'), findsNothing);
    expect(find.textContaining('TEST KEY'), findsNothing);
    expect(find.textContaining('pk_live_'), findsNothing);
    expect(find.textContaining('https://'), findsNothing);
    expect(find.textContaining('detevt_'), findsNothing);
    expect(find.text('Desk API Key'), findsNothing);
    expect(find.text('Scan Setup QR'), findsNothing);

    await tester.tap(find.text('Clerk Sign-In'));
    await tester.pumpAndSettle();

    expect(find.text('Send Code'), findsOneWidget);
    expect(find.textContaining('LIVE KEY'), findsNothing);
    expect(find.textContaining('pk_live_'), findsNothing);
  });

  testWidgets(
      'EventAccessGate shows minimal role gate with zero UUID or tickets actions',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const uuid = '550e8400-e29b-41d4-a716-446655440000';

    await tester.pumpWidget(
      _wrapWithApp(
        const Scaffold(
          body: EventAccessGate(
            session: DetEventSessionState(
              mode: EventAuthMode.supabaseJwt,
              email: 'member@ilckl.org',
              user: DetEventUser(
                provider: 'supabase',
                userId: uuid,
                email: 'member@ilckl.org',
                role: 'member',
              ),
              issue: EventAccessIssue.roleRequired,
            ),
          ),
        ),
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Staff or Admin Role Required'), findsOneWidget);
    expect(find.text('Re-check Access'), findsOneWidget);
    expect(find.text('Switch Account'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
    expect(find.text(uuid), findsNothing);
    expect(find.textContaining('View My Event Tickets'), findsNothing);
    expect(find.textContaining('Membership'), findsNothing);

    expect(
      tester.getSize(find.widgetWithText(FilledButton, 'Re-check Access')).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.widgetWithText(OutlinedButton, 'Switch Account')).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets(
      'ScanResultPanel highlights accommodation & dietary alerts and 48dp undo',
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

    final undoSize =
        tester.getSize(find.widgetWithText(OutlinedButton, 'Undo Check-In'));
    expect(undoSize.height, greaterThanOrEqualTo(48));
  });

  testWidgets(
      'SettingsScreen shows account and preferences without API keys, URLs, or debug controls',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _wrapWithApp(
        const SettingsScreen(),
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
          detEventSessionProvider.overrideWith(
            () => _FixedSessionController(
              const DetEventSessionState(
                mode: EventAuthMode.supabaseJwt,
                email: 'staff@ilckl.org.my',
                user: DetEventUser(
                  provider: 'supabase',
                  userId: 'u-1',
                  email: 'staff@ilckl.org.my',
                  role: 'staff',
                ),
              ),
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('staff@ilckl.org.my'), findsOneWidget);
    expect(find.text('staff'), findsOneWidget);
    expect(find.text('Switch Account'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);

    expect(find.textContaining('https://'), findsNothing);
    expect(find.textContaining('pk_live_'), findsNothing);
    expect(find.textContaining('LIVE KEY'), findsNothing);
    expect(find.textContaining('TEST KEY'), findsNothing);
    expect(find.textContaining('detevt_'), findsNothing);
    expect(find.textContaining('UUID'), findsNothing);
    expect(find.textContaining('Developer'), findsNothing);
    expect(find.textContaining('fake data'), findsNothing);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Clear Cached Data'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('Clear Cached Data'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('v${AppEnv.appVersion}'),
      200,
      scrollable: scrollable,
    );
    expect(find.textContaining('v${AppEnv.appVersion}'), findsOneWidget);
    expect(find.textContaining('https://'), findsNothing);
    expect(find.textContaining('pk_live_'), findsNothing);
    expect(find.textContaining('LIVE KEY'), findsNothing);
    expect(find.textContaining('TEST KEY'), findsNothing);
    expect(find.textContaining('detevt_'), findsNothing);
    expect(find.textContaining('UUID'), findsNothing);
    expect(find.textContaining('Developer'), findsNothing);
    expect(find.textContaining('fake data'), findsNothing);
  });

  testWidgets('Bahasa Melayu localization renders cleanly at 1.6x text scale',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _wrapWithApp(
        const SettingsScreen(),
        locale: const Locale('ms'),
        textScale: 1.6,
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
          detEventSessionProvider.overrideWith(
            () => _FixedSessionController(const DetEventSessionState()),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tetapan'), findsOneWidget);
    expect(find.text('Tukar Akaun'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
