import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/utils/ticket_code_validator.dart';
import '../../roster/presentation/roster_controller.dart';
import '../data/scanner_repository.dart';
import '../domain/models/scan_models.dart';

final scannerRepositoryProvider = Provider<ScannerRepository>((ref) {
  return ScannerRepository(dio: ref.watch(detEventDioProvider));
});

class ScannerState {
  const ScannerState({
    this.isProcessing = false,
    this.lastOutcome,
    this.recentOutcomes = const [],
  });

  final bool isProcessing;
  final ScanOutcome? lastOutcome;
  final List<ScanOutcome> recentOutcomes;

  ScannerState copyWith({
    bool? isProcessing,
    ScanOutcome? Function()? lastOutcome,
    List<ScanOutcome>? recentOutcomes,
  }) {
    return ScannerState(
      isProcessing: isProcessing ?? this.isProcessing,
      lastOutcome: lastOutcome != null ? lastOutcome() : this.lastOutcome,
      recentOutcomes: recentOutcomes ?? this.recentOutcomes,
    );
  }
}

final scannerControllerProvider =
    NotifierProvider<ScannerController, ScannerState>(
  ScannerController.new,
);

class ScannerController extends Notifier<ScannerState> {
  static const Duration debounceDuration = Duration(seconds: 3);

  final Map<String, DateTime> _lastScanByValue = {};
  DateTime Function() _now = DateTime.now;

  void setClockForTesting(DateTime Function() clock) {
    _now = clock;
  }

  @override
  ScannerState build() => const ScannerState();

  /// Returns `null` when suppressed by the 3-second per-value debounce
  /// or while another scan request is in flight.
  Future<ScanOutcome?> submitScan({
    required String idOrSlug,
    required String rawValue,
    bool bypassDebounce = false,
  }) async {
    final normalized = TicketCodeValidator.normalizeScanInput(rawValue);
    if (normalized.isEmpty || state.isProcessing) return null;

    final now = _now();
    if (!bypassDebounce) {
      final previous = _lastScanByValue[normalized];
      if (previous != null && now.difference(previous) < debounceDuration) {
        return null;
      }
    }
    _lastScanByValue[normalized] = now;

    state = state.copyWith(isProcessing: true);

    final outcome = await ref.read(scannerRepositoryProvider).scanTicket(
          idOrSlug: idOrSlug,
          rawToken: normalized,
        );

    final settings = ref.read(appSettingsProvider);
    final feedback = ref.read(scanFeedbackServiceProvider);

    switch (outcome) {
      case ScanSuccess():
        await feedback.playSuccess(
          soundEnabled: settings.soundEnabled,
          hapticsEnabled: settings.hapticsEnabled,
        );
        ref.invalidate(rosterControllerProvider(idOrSlug));
      case ScanAlreadyCheckedIn():
        await feedback.playDuplicate(
          soundEnabled: settings.soundEnabled,
          hapticsEnabled: settings.hapticsEnabled,
        );
      case ScanFailure():
        await feedback.playError(
          soundEnabled: settings.soundEnabled,
          hapticsEnabled: settings.hapticsEnabled,
        );
    }

    state = state.copyWith(
      isProcessing: false,
      lastOutcome: () => outcome,
      recentOutcomes: [outcome, ...state.recentOutcomes].take(8).toList(),
    );
    return outcome;
  }

  void clearLastOutcome() {
    state = state.copyWith(lastOutcome: () => null);
  }
}
