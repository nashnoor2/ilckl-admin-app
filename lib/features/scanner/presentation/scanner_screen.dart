import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/empty_error_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/domain/models/event_models.dart';
import '../../events/presentation/events_providers.dart';
import '../../roster/presentation/walk_in_sheet.dart';
import '../../setup/presentation/event_access_gate.dart';
import '../domain/models/scan_models.dart';
import 'scan_result_sheet.dart';
import 'scanner_controller.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key, this.initialEventKey});

  final String? initialEventKey;

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final MobileScannerController _cameraController = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  final TextEditingController _manualCtrl = TextEditingController();
  final FocusNode _manualFocus = FocusNode();
  bool _sheetOpen = false;

  @override
  void dispose() {
    _cameraController.dispose();
    _manualCtrl.dispose();
    _manualFocus.dispose();
    super.dispose();
  }

  DetEvent? _resolveActiveEvent(List<DetEvent> events) {
    final selected = ref.watch(selectedEventProvider);
    if (widget.initialEventKey != null && widget.initialEventKey!.isNotEmpty) {
      for (final e in events) {
        if (e.routeKey == widget.initialEventKey ||
            e.id == widget.initialEventKey) {
          return e;
        }
      }
    }
    if (selected != null) return selected;
    for (final e in events) {
      if (e.isEventDay) return e;
    }
    return events.isNotEmpty ? events.first : null;
  }

  Future<void> _handleCode(
    String rawValue, {
    required DetEvent event,
    bool fromManual = false,
    bool bypassDebounce = false,
  }) async {
    if (rawValue.trim().isEmpty) return;
    final outcome = await ref.read(scannerControllerProvider.notifier).submitScan(
          idOrSlug: event.routeKey,
          rawValue: rawValue,
          bypassDebounce: bypassDebounce,
        );
    if (outcome == null || !mounted) return;

    final l10n = AppLocalizations.of(context);
    final announcement = switch (outcome) {
      ScanSuccess(:final result) =>
        '${l10n.scanSuccessTitle}: ${result.registration.fullName}',
      ScanAlreadyCheckedIn(:final result) =>
        '${l10n.scanDuplicateTitle}: ${result.registration.fullName}',
      ScanFailure(:final message) => '${l10n.scanErrorTitle}: $message',
    };
    await ref.read(scanFeedbackServiceProvider).announce(context, announcement);

    if (outcome is ScanFailure && outcome.kind == ScanFailureKind.missingScope) {
      await ref.read(detEventSessionProvider.notifier).recheckAccess();
    }

    if (fromManual) {
      _manualCtrl.clear();
      if (ref.read(appSettingsProvider).continuousWedgeMode) {
        _manualFocus.requestFocus();
      }
    }

    if (!mounted) return;
    final isWideTablet =
        MediaQuery.sizeOf(context).width >= AppTokens.wideTabletBreakpoint;
    if (isWideTablet || _sheetOpen) return;

    _sheetOpen = true;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.85,
        ),
        child: ScanResultPanel(
          idOrSlug: event.routeKey,
          outcome: outcome,
          groups: event.groups,
          onScanNext: () => Navigator.of(sheetCtx).pop(),
          onRetryToken: (token) {
            Navigator.of(sheetCtx).pop();
            _handleCode(token, event: event, bypassDebounce: true);
          },
          onOpenSetup: () {
            Navigator.of(sheetCtx).pop();
            context.push('/setup?reconfigure=1');
          },
        ),
      ),
    );
    _sheetOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(detEventSessionProvider).value;
    if (session == null || !session.hasStaffOrAdminAccess) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.scannerTitle)),
        body: EventAccessGate(
          session: session ?? const DetEventSessionState(),
        ),
      );
    }

    final eventsAsync = ref.watch(eventsControllerProvider);
    final scanState = ref.watch(scannerControllerProvider);
    final isWideTablet =
        MediaQuery.sizeOf(context).width >= AppTokens.wideTabletBreakpoint;

    return eventsAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.scannerTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.scannerTitle)),
        body: EmptyErrorState(
          icon: Icons.cloud_off_rounded,
          title: l10n.noEventsTitle,
          subtitle: err.toString(),
          actionLabel: l10n.retry,
          onAction: () => ref.read(eventsControllerProvider.notifier).refresh(),
        ),
      ),
      data: (result) {
        final activeEvent = _resolveActiveEvent(result.events);
        if (activeEvent == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.scannerTitle)),
            body: EmptyErrorState(
              icon: Icons.event_busy_rounded,
              title: l10n.noEventSelected,
              actionLabel: l10n.retry,
              onAction: () =>
                  ref.read(eventsControllerProvider.notifier).refresh(),
            ),
          );
        }

        final cameraView = Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _cameraController,
              onDetect: (capture) {
                for (final barcode in capture.barcodes) {
                  final raw = barcode.rawValue;
                  if (raw != null && raw.trim().isNotEmpty) {
                    _handleCode(raw, event: activeEvent);
                    break;
                  }
                }
              },
              errorBuilder: (context, error) => Container(
                color: AppTokens.navyDark,
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.videocam_off_rounded,
                        color: AppTokens.goldLight,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.cameraUnavailableTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.cameraUnavailableSubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // High-contrast framing reticle
            IgnorePointer(
              child: Center(
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTokens.goldAccent, width: 3),
                  ),
                ),
              ),
            ),
            if (scanState.isProcessing)
              Container(
                color: Colors.black38,
                child: const Center(
                  child: CircularProgressIndicator(color: AppTokens.goldLight),
                ),
              ),
          ],
        );

        final manualBar = Container(
          padding: const EdgeInsets.all(14),
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _manualCtrl,
                    focusNode: _manualFocus,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (val) =>
                        _handleCode(val, event: activeEvent, fromManual: true),
                    decoration: InputDecoration(
                      hintText: l10n.manualCodeHint,
                      prefixIcon: const Icon(Icons.keyboard_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTokens.goldAccent,
                    foregroundColor: AppTokens.navyDark,
                  ),
                  onPressed: scanState.isProcessing
                      ? null
                      : () => _handleCode(
                            _manualCtrl.text,
                            event: activeEvent,
                            fromManual: true,
                          ),
                  child: Text(l10n.verifyCode),
                ),
              ],
            ),
          ),
        );

        return Scaffold(
          appBar: AppBar(
            title: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: activeEvent.routeKey,
                dropdownColor: AppTokens.navyDark,
                iconEnabledColor: AppTokens.goldLight,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                isExpanded: true,
                items: [
                  for (final e in result.events)
                    DropdownMenuItem(
                      value: e.routeKey,
                      child: Text(
                        e.isEventDay ? '★ ${e.title}' : e.title,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (nextKey) {
                  if (nextKey == null) return;
                  final found =
                      result.events.firstWhere((e) => e.routeKey == nextKey);
                  ref.read(selectedEventProvider.notifier).select(found);
                },
              ),
            ),
            actions: [
              IconButton(
                tooltip: l10n.torchTooltip,
                icon: const Icon(Icons.flash_on_rounded),
                onPressed: _cameraController.toggleTorch,
              ),
              IconButton(
                tooltip: l10n.switchCameraTooltip,
                icon: const Icon(Icons.cameraswitch_rounded),
                onPressed: _cameraController.switchCamera,
              ),
              IconButton(
                tooltip: l10n.walkInAction,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                onPressed: () => WalkInSheet.show(
                  context,
                  idOrSlug: activeEvent.routeKey,
                  groups: activeEvent.groups,
                ),
              ),
            ],
          ),
          body: isWideTablet
              ? Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          Expanded(child: cameraView),
                          manualBar,
                        ],
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      flex: 4,
                      child: scanState.lastOutcome == null
                          ? EmptyErrorState(
                              icon: Icons.qr_code_scanner_rounded,
                              title: l10n.scannerTitle,
                              subtitle: l10n.wedgeModeSubtitle,
                            )
                          : ScanResultPanel(
                              idOrSlug: activeEvent.routeKey,
                              outcome: scanState.lastOutcome!,
                              groups: activeEvent.groups,
                              onScanNext: () => ref
                                  .read(scannerControllerProvider.notifier)
                                  .clearLastOutcome(),
                              onRetryToken: (t) => _handleCode(
                                t,
                                event: activeEvent,
                                bypassDebounce: true,
                              ),
                              onOpenSetup: () =>
                                  context.push('/setup?reconfigure=1'),
                            ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Expanded(child: cameraView),
                    manualBar,
                  ],
                ),
        );
      },
    );
  }
}
