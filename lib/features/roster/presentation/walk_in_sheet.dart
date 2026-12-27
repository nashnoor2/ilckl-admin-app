import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../events/domain/models/event_models.dart';
import '../domain/models/registration_models.dart';
import 'roster_controller.dart';

class WalkInSheet extends ConsumerStatefulWidget {
  const WalkInSheet({
    super.key,
    required this.idOrSlug,
    required this.groups,
  });

  final String idOrSlug;
  final List<EventGroup> groups;

  static Future<Registration?> show(
    BuildContext context, {
    required String idOrSlug,
    required List<EventGroup> groups,
  }) {
    final isWide =
        MediaQuery.sizeOf(context).width >= AppTokens.tabletBreakpoint;
    if (isWide) {
      return showDialog<Registration>(
        context: context,
        builder: (_) => Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520, maxHeight: 720),
            child: WalkInSheet(idOrSlug: idOrSlug, groups: groups),
          ),
        ),
      );
    }
    return showModalBottomSheet<Registration>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => WalkInSheet(idOrSlug: idOrSlug, groups: groups),
    );
  }

  @override
  ConsumerState<WalkInSheet> createState() => _WalkInSheetState();
}

class _WalkInSheetState extends ConsumerState<WalkInSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _orgCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _accessCtrl = TextEditingController();
  final _dietCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String? _groupId;
  bool _checkInNow = true;
  bool _submitting = false;
  String? _formError;
  Map<String, List<String>> _fieldErrors = const {};
  Registration? _created;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _orgCtrl.dispose();
    _roleCtrl.dispose();
    _accessCtrl.dispose();
    _dietCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  String? _serverFieldError(String field) {
    final list = _fieldErrors[field];
    return (list == null || list.isEmpty) ? null : list.first;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _formError = null;
      _fieldErrors = const {};
    });

    try {
      final created = await ref.read(rosterRepositoryProvider).createWalkIn(
            idOrSlug: widget.idOrSlug,
            request: WalkInRequest(
              fullName: _nameCtrl.text,
              email: _emailCtrl.text,
              phone: _phoneCtrl.text,
              organization: _orgCtrl.text,
              roleTitle: _roleCtrl.text,
              accessibilityNeeds: _accessCtrl.text,
              dietaryRequirements: _dietCtrl.text,
              groupId: _groupId,
              deskNote: _noteCtrl.text,
              checkInNow: _checkInNow,
            ),
          );
      ref.invalidate(rosterControllerProvider(widget.idOrSlug));
      if (!mounted) return;
      setState(() => _created = created);
    } on ValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _formError = e.message;
        _fieldErrors = e.errors;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _formError = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _resetForAnother() {
    _nameCtrl.clear();
    _emailCtrl.clear();
    _phoneCtrl.clear();
    _orgCtrl.clear();
    _roleCtrl.clear();
    _accessCtrl.clear();
    _dietCtrl.clear();
    _noteCtrl.clear();
    setState(() {
      _created = null;
      _groupId = null;
      _checkInNow = true;
      _formError = null;
      _fieldErrors = const {};
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    if (_created != null) {
      final reg = _created!;
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppTokens.emeraldSuccess,
              size: 54,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.walkInSuccessTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppTokens.navyPrimary,
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                border: Border.all(color: AppTokens.goldAccent, width: 1.5),
              ),
              child: Column(
                children: [
                  SelectableText(
                    reg.ticketCode,
                    style: const TextStyle(
                      color: AppTokens.goldLight,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    reg.fullName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: reg.ticketCode));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.copied)),
                );
              },
              icon: const Icon(Icons.copy_rounded),
              label: Text(l10n.copy),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _resetForAnother,
                    child: Text(l10n.registerAnother),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(reg),
                    child: Text(l10n.close),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.walkInTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: '${l10n.fullNameLabel} *',
                  errorText: _serverFieldError('full_name'),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.required : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: '${l10n.emailLabel} *',
                  errorText: _serverFieldError('email'),
                ),
                validator: (v) =>
                    (v == null || !v.contains('@')) ? l10n.required : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: '${l10n.phoneLabel} *',
                  errorText: _serverFieldError('phone'),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.required : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _orgCtrl,
                decoration: InputDecoration(
                  labelText: '${l10n.organizationLabel} (${l10n.optional})',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _roleCtrl,
                decoration: InputDecoration(
                  labelText: '${l10n.roleTitleLabel} (${l10n.optional})',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _accessCtrl,
                decoration: InputDecoration(
                  labelText: '${l10n.accessibilityNeedsLabel} (${l10n.optional})',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dietCtrl,
                decoration: InputDecoration(
                  labelText: '${l10n.dietaryRequirementsLabel} (${l10n.optional})',
                ),
              ),
              if (widget.groups.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.groupLabel,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.groupNone),
                      selected: _groupId == null,
                      onSelected: (_) => setState(() => _groupId = null),
                    ),
                    for (final g in widget.groups)
                      ChoiceChip(
                        label: Text(g.name),
                        selected: _groupId == g.id,
                        onSelected: (_) => setState(() => _groupId = g.id),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                maxLength: 300,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: '${l10n.deskNoteLabel} (${l10n.optional})',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _checkInNow,
                onChanged: (v) => setState(() => _checkInNow = v),
                title: Text(l10n.checkInNowLabel),
              ),
              if (_formError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _formError!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.person_add_rounded),
                label: Text(l10n.submitWalkIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
