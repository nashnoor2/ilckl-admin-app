import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/feedback/scan_feedback_service.dart';
import 'package:ilckl_admin_app/core/providers/core_providers.dart';
import 'package:ilckl_admin_app/core/storage/app_preferences.dart';
import 'package:ilckl_admin_app/features/roster/domain/models/registration_models.dart';
import 'package:ilckl_admin_app/features/scanner/data/scanner_repository.dart';
import 'package:ilckl_admin_app/features/scanner/domain/models/scan_models.dart';
import 'package:ilckl_admin_app/features/scanner/presentation/scanner_controller.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockScannerRepo extends Mock implements ScannerRepository {}

class _MockFeedback extends Mock implements ScanFeedbackService {}

void main() {
  test('enforces 3-second per-value debounce and allows rescan after 3s',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = _MockScannerRepo();
    final feedback = _MockFeedback();

    when(
      () => repo.scanTicket(
        idOrSlug: any(named: 'idOrSlug'),
        rawToken: any(named: 'rawToken'),
      ),
    ).thenAnswer(
      (_) async => const ScanSuccess(
        ScanResult(
          alreadyCheckedIn: false,
          method: 'manual_code',
          registration: Registration(
            id: '1',
            ticketCode: 'PAR-AB23CD',
            fullName: 'Ali',
            status: 'checked_in',
          ),
        ),
      ),
    );
    when(
      () => feedback.playSuccess(
        soundEnabled: any(named: 'soundEnabled'),
        hapticsEnabled: any(named: 'hapticsEnabled'),
      ),
    ).thenAnswer((_) async {});

    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
        scannerRepositoryProvider.overrideWithValue(repo),
        scanFeedbackServiceProvider.overrideWithValue(feedback),
      ],
    );
    addTearDown(container.dispose);

    var clock = DateTime(2026, 12, 28, 10, 0, 0);
    final ctrl = container.read(scannerControllerProvider.notifier);
    ctrl.setClockForTesting(() => clock);

    final first = await ctrl.submitScan(idOrSlug: 'ev-1', rawValue: 'PAR-AB23CD');
    expect(first, isA<ScanSuccess>());

    // 1 second later: suppressed
    clock = clock.add(const Duration(seconds: 1));
    final suppressed = await ctrl.submitScan(idOrSlug: 'ev-1', rawValue: 'par-ab23cd');
    expect(suppressed, isNull);

    // 3 seconds after first scan: allowed again
    clock = clock.add(const Duration(seconds: 2));
    final allowed = await ctrl.submitScan(idOrSlug: 'ev-1', rawValue: 'PAR-AB23CD');
    expect(allowed, isA<ScanSuccess>());

    verify(
      () => repo.scanTicket(idOrSlug: 'ev-1', rawToken: 'PAR-AB23CD'),
    ).called(2);
  });
}
