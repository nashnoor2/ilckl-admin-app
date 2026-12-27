import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/domain/models/event_models.dart';
import '../../roster/domain/models/registration_models.dart';
import '../../roster/presentation/roster_controller.dart';
import '../domain/models/scan_models.dart';

class ScanResultPanel extends ConsumerStatefulWidget {
  const ScanResultPanel({
    super.key,
    required this.idOrSlug,
    this.eventTitle,
    required this.outcome,
    required this.groups,
    required this.onScanNext,
    this.onRetryToken,
  });

  final String idOrSlug;
  final String? eventTitle;
  final ScanOutcome outcome;
  final List<EventGroup> groups;
  final VoidCallback onScanNext;
  final ValueChanged<String>? onRetryToken;

  @override
  ConsumerState<ScanResultPanel> createState() => _ScanResultPanelState();
}

class _ScanResultPanelState extends ConsumerState<ScanResultPanel> {
  Registration? _reg;
  late TextEditingController _noteCtrl;
  bool _saving = false;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _syncFromOutcome(widget.outcome);
  }

  @override
  void didUpdateWidget(covariant ScanResultPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.outcome != widget.outcome) {
      _noteCtrl.dispose();
      _syncFromOutcome(widget.outcome);
    }
  }

  void _syncFromOutcome(ScanOutcome outcome) {
    _reg = switch (outcome) {
      ScanSuccess(:final result) => result.registration,
      ScanAlreadyCheckedIn(:final result) => result.registration,
      ScanFailure() => null,
    };
    _noteCtrl = TextEditingController(text: _reg?.deskNote ?? '');
    _inlineError = null;
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _updateReg({
    String? action,
    bool updateGroup = false,
    String? groupId,
    bool updateNote = false,
  }) async {
    final reg = _reg;
    if (reg == null) return;
    setState(() {
      _saving = true;
      _inlineError = null;
    });
    try {
      final updated = await ref
          .read(rosterRepositoryProvider)
          .updateRegistration(
            registrationId: reg.id,
            action: action,
            updateGroupId: updateGroup,
            groupId: groupId,
            updateDeskNote: updateNote,
            deskNote: _noteCtrl.text,
          );
      ref.invalidate(rosterControllerProvider(widget.idOrSlug));
      if (!mounted) return;
      setState(() {
        _reg = updated;
        _noteCtrl.text = updated.deskNote ?? '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).savedSuccessfully)),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _inlineError = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outcome = widget.outcome;

    if (outcome is ScanFailure) {
      return Semantics(
        liveRegion: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppTokens.roseBgDark : AppTokens.roseBgLight,
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                  border: Border.all(color: AppTokens.roseError, width: 1.5),
                ),
                child: Row(
                  children: [
                    Icon(
                      outcome.kind == ScanFailureKind.network
                          ? Icons.cloud_off_rounded
                          : Icons.error_outline_rounded,
                      color:
                          isDark ? const Color(0xFFFDA4AF) : AppTokens.roseError,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.scanErrorTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(outcome.message),
                          if (outcome.kind == ScanFailureKind.wrongEvent &&
                              (widget.eventTitle ?? '').isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              l10n.selectedEventLabel(widget.eventTitle!),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (outcome.kind == ScanFailureKind.network &&
                  widget.onRetryToken != null) ...[
                FilledButton.icon(
                  onPressed: () => widget.onRetryToken!(outcome.rawToken),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n.retry),
                ),
                const SizedBox(height: 10),
              ],
              if (outcome.kind == ScanFailureKind.unauthorized) ...[
                FilledButton.icon(
                  onPressed: () => context.go('/login'),
                  icon: const Icon(Icons.login_rounded),
                  label: Text(l10n.signIn),
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton.icon(
                onPressed: widget.onScanNext,
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: Text(l10n.close),
              ),
            ],
          ),
        ),
      );
    }

    final reg = _reg!;
    final isDuplicate = outcome is ScanAlreadyCheckedIn;
    final method = outcome is ScanSuccess
        ? outcome.result.method
        : (outcome as ScanAlreadyCheckedIn).result.method;

    final bannerBg = isDuplicate
        ? (isDark ? AppTokens.amberBgDark : AppTokens.amberBgLight)
        : (isDark ? AppTokens.emeraldBgDark : AppTokens.emeraldBgLight);
    final bannerFg = isDuplicate
        ? (isDark ? const Color(0xFFFCD34D) : AppTokens.amberTextLight)
        : (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46));
    final bannerBorder =
        isDuplicate ? AppTokens.amberWarning : AppTokens.emeraldSuccess;

    return Semantics(
      liveRegion: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: bannerBg,
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                border: Border.all(color: bannerBorder, width: 1.5),
              ),
              child: Row(
                children: [
                  Icon(
                    isDuplicate
                        ? Icons.warning_amber_rounded
                        : (reg.isCheckedIn
                            ? Icons.check_circle_rounded
                            : Icons.undo_rounded),
                    color: bannerFg,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isDuplicate
                              ? l10n.scanDuplicateTitle
                              : (reg.isCheckedIn
                                  ? l10n.scanSuccessTitle
                                  : l10n.undoCheckIn),
                          style: TextStyle(
                            color: bannerFg,
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        if (reg.checkedInAt != null)
                          Text(
                            l10n.checkedInAt(
                              DateTimeUtils.formatMytDateTime(reg.checkedInAt),
                            ),
                            style: TextStyle(
                              color: bannerFg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              reg.fullName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusBadge(
                  label: reg.ticketCode,
                  tone: BadgeTone.gold,
                  icon: Icons.confirmation_number_rounded,
                ),
                StatusBadge(
                  label: method == 'qr_hmac' ? l10n.methodQr : l10n.methodManual,
                  tone: BadgeTone.info,
                  compact: true,
                ),
              ],
            ),
            if ((reg.organization ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                reg.organization!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (reg.hasAnyAlert) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppTokens.roseBgDark : AppTokens.roseBgLight,
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                  border: Border.all(color: AppTokens.roseError, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (reg.hasAccommodationAlert)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.accessible_rounded,
                            color: isDark
                                ? const Color(0xFFFDA4AF)
                                : AppTokens.roseError,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${l10n.accommodationAlert}: ${reg.accessibilityNeeds}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    if (reg.hasDietaryAlert) ...[
                      if (reg.hasAccommodationAlert) const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.restaurant_rounded,
                            color: isDark
                                ? const Color(0xFFFDA4AF)
                                : AppTokens.roseError,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${l10n.dietaryAlert}: ${reg.dietaryRequirements}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (widget.groups.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                l10n.groupLabel,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(l10n.groupNone),
                    selected: reg.groupId == null || reg.groupId!.isEmpty,
                    onSelected: _saving
                        ? null
                        : (_) => _updateReg(updateGroup: true, groupId: null),
                  ),
                  for (final g in widget.groups)
                    ChoiceChip(
                      label: Text(g.name),
                      selected: reg.groupId == g.id,
                      onSelected: _saving
                          ? null
                          : (_) => _updateReg(updateGroup: true, groupId: g.id),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _noteCtrl,
              maxLength: 300,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.deskNoteLabel,
                hintText: l10n.deskNoteHint,
              ),
            ),
            if (_inlineError != null) ...[
              const SizedBox(height: 6),
              Text(
                _inlineError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _saving ? null : () => _updateReg(updateNote: true),
                    icon: const Icon(Icons.save_rounded),
                    label: Text(l10n.save),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTokens.amberTextLight,
                      side: const BorderSide(color: AppTokens.amberWarning),
                    ),
                    onPressed: _saving
                        ? null
                        : () => _updateReg(
                              action: reg.isCheckedIn
                                  ? 'undo_check_in'
                                  : 'check_in',
                            ),
                    icon: Icon(
                      reg.isCheckedIn
                          ? Icons.undo_rounded
                          : Icons.check_circle_rounded,
                    ),
                    label: Text(
                      reg.isCheckedIn ? l10n.undoCheckIn : l10n.checkIn,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: widget.onScanNext,
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: Text(l10n.scanNext),
            ),
          ],
        ),
      ),
    );
  }
}
