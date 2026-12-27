import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/domain/models/event_models.dart';
import '../domain/models/registration_models.dart';
import 'roster_controller.dart';

class RegistrationDetailSheet extends ConsumerStatefulWidget {
  const RegistrationDetailSheet({
    super.key,
    required this.idOrSlug,
    required this.registration,
    required this.groups,
  });

  final String idOrSlug;
  final Registration registration;
  final List<EventGroup> groups;

  static Future<void> show(
    BuildContext context, {
    required String idOrSlug,
    required Registration registration,
    required List<EventGroup> groups,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RegistrationDetailSheet(
        idOrSlug: idOrSlug,
        registration: registration,
        groups: groups,
      ),
    );
  }

  @override
  ConsumerState<RegistrationDetailSheet> createState() =>
      _RegistrationDetailSheetState();
}

class _RegistrationDetailSheetState
    extends ConsumerState<RegistrationDetailSheet> {
  late Registration _reg;
  late String? _groupId;
  late TextEditingController _noteController;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reg = widget.registration;
    _groupId = _reg.groupId;
    _noteController = TextEditingController(text: _reg.deskNote ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _performUpdate({
    String? action,
    bool saveGroup = false,
    String? groupId,
    bool saveNote = false,
  }) async {
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final updated = await ref
          .read(rosterControllerProvider(widget.idOrSlug).notifier)
          .updateRegistration(
            registrationId: _reg.id,
            action: action,
            updateGroupId: saveGroup,
            groupId: groupId,
            updateDeskNote: saveNote,
            deskNote: _noteController.text,
          );
      if (!mounted) return;
      setState(() {
        _reg = updated;
        _groupId = updated.groupId;
        _noteController.text = updated.deskNote ?? '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).savedSuccessfully)),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusBadge(
                  label: _reg.isCheckedIn
                      ? l10n.filterCheckedIn
                      : l10n.filterRegistered,
                  tone: _reg.isCheckedIn ? BadgeTone.success : BadgeTone.warning,
                  icon: _reg.isCheckedIn
                      ? Icons.check_circle_rounded
                      : Icons.schedule_rounded,
                ),
                if ((_reg.source ?? '').isNotEmpty)
                  StatusBadge(
                    label: _reg.source == 'walk_in'
                        ? l10n.filterWalkIn
                        : l10n.filterPreReg,
                    tone: BadgeTone.info,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              _reg.fullName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              [
                _reg.ticketCode,
                if ((_reg.organization ?? '').isNotEmpty) _reg.organization!,
              ].join(' · '),
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            if ((_reg.email ?? '').isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(_reg.email!, style: TextStyle(color: scheme.onSurfaceVariant)),
            ],
            if (_reg.checkedInAt != null) ...[
              const SizedBox(height: 6),
              Text(
                l10n.checkedInAt(DateTimeUtils.formatMytDateTime(_reg.checkedInAt)),
                style: const TextStyle(
                  color: AppTokens.emeraldSuccess,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            if (_reg.hasAnyAlert) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppTokens.roseBgDark
                      : AppTokens.roseBgLight,
                  borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                  border: Border.all(color: AppTokens.roseError),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_reg.hasAccommodationAlert)
                      Text(
                        '${l10n.accommodationAlert}: ${_reg.accessibilityNeeds}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    if (_reg.hasDietaryAlert) ...[
                      if (_reg.hasAccommodationAlert) const SizedBox(height: 4),
                      Text(
                        '${l10n.dietaryAlert}: ${_reg.dietaryRequirements}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (widget.groups.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                l10n.groupLabel,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(l10n.groupNone),
                    selected: _groupId == null || _groupId!.isEmpty,
                    onSelected: _saving
                        ? null
                        : (_) => _performUpdate(saveGroup: true, groupId: null),
                  ),
                  for (final group in widget.groups)
                    ChoiceChip(
                      label: Text(group.name),
                      selected: _groupId == group.id,
                      onSelected: _saving
                          ? null
                          : (_) => _performUpdate(
                                saveGroup: true,
                                groupId: group.id,
                              ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              maxLength: 300,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.deskNoteLabel,
                hintText: l10n.deskNoteHint,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(
                  color: scheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _saving ? null : () => _performUpdate(saveNote: true),
                    icon: const Icon(Icons.save_rounded),
                    label: Text(l10n.save),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _reg.isCheckedIn
                          ? AppTokens.amberWarning
                          : AppTokens.emeraldSuccess,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _saving
                        ? null
                        : () => _performUpdate(
                              action: _reg.isCheckedIn
                                  ? 'undo_check_in'
                                  : 'check_in',
                            ),
                    icon: Icon(
                      _reg.isCheckedIn
                          ? Icons.undo_rounded
                          : Icons.check_circle_rounded,
                    ),
                    label: Text(
                      _reg.isCheckedIn ? l10n.undoCheckIn : l10n.checkIn,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
