import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/empty_error_state.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/models/member_models.dart';
import 'members_providers.dart';

class MembershipCatalogAndApplyTab extends ConsumerStatefulWidget {
  const MembershipCatalogAndApplyTab({super.key});

  @override
  ConsumerState<MembershipCatalogAndApplyTab> createState() =>
      _MembershipCatalogAndApplyTabState();
}

class _MembershipCatalogAndApplyTabState
    extends ConsumerState<MembershipCatalogAndApplyTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _icCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _natCtrl = TextEditingController(text: 'Malaysian');
  final _dobCtrl = TextEditingController();
  OkuCategory? _oku;
  Gender? _gender;
  int? _typeId;
  bool _submitting = false;
  String? _message;
  bool _isError = false;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void dispose() {
    _nameCtrl.dispose();
    _icCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addrCtrl.dispose();
    _titleCtrl.dispose();
    _natCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  String? _err(String key) {
    final list = _fieldErrors[key];
    return (list == null || list.isEmpty) ? null : list.first;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _message = null;
      _fieldErrors = const {};
    });

    try {
      final result = await ref
          .read(ilcklMembershipRepositoryProvider)
          .submitApplication(
            MemberApplicationRequest(
              fullName: _nameCtrl.text,
              icNumber: _icCtrl.text,
              email: _emailCtrl.text,
              phoneNumber: _phoneCtrl.text,
              address: _addrCtrl.text,
              okuCategory: _oku,
              membershipTypeId: _typeId,
              title: _titleCtrl.text,
              gender: _gender,
              nationality: _natCtrl.text,
              dateOfBirth: _dobCtrl.text,
            ),
          );
      if (!mounted) return;
      setState(() {
        _isError = false;
        _message = result.message;
      });
      _formKey.currentState?.reset();
      _nameCtrl.clear();
      _icCtrl.clear();
      _emailCtrl.clear();
      _phoneCtrl.clear();
      _addrCtrl.clear();
      _titleCtrl.clear();
      _dobCtrl.clear();
      ref.read(ilcklAuthControllerProvider.notifier).refreshProfile();
    } on ValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _message = e.message;
        _fieldErrors = e.errors;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _message = e.message;
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typesAsync = ref.watch(membershipTypesProvider);

    return typesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => EmptyErrorState(
        icon: Icons.cloud_off_rounded,
        title: l10n.tabCatalog,
        subtitle: err is ApiException ? err.message : err.toString(),
        actionLabel: l10n.retry,
        onAction: () => ref.invalidate(membershipTypesProvider),
      ),
      data: (types) {
        return ListView(
          padding: const EdgeInsets.all(AppTokens.spaceLg),
          children: [
            for (final type in types) ...[
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                  side: BorderSide(
                    color: _typeId == type.id
                        ? AppTokens.goldAccent
                        : Theme.of(context).colorScheme.outlineVariant,
                    width: _typeId == type.id ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                  onTap: () => setState(() => _typeId = type.id),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                type.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              if ((type.description ?? '').isNotEmpty)
                                Text(type.description!),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(
                          label: 'RM ${type.fee.toStringAsFixed(2)}',
                          tone: BadgeTone.gold,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.applyMembershipTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: '${l10n.fullNameLabel} *',
                      errorText: _err('full_name'),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? l10n.required : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _icCtrl,
                    decoration: InputDecoration(
                      labelText: '${l10n.icNumberLabel} *',
                      errorText: _err('ic_number'),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? l10n.required : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: '${l10n.emailLabel} *',
                      errorText: _err('email'),
                    ),
                    validator: (v) =>
                        (v == null || !v.contains('@')) ? l10n.required : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(labelText: l10n.phoneLabel),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _addrCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: l10n.addressLabel),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<OkuCategory?>(
                    initialValue: _oku,
                    decoration:
                        InputDecoration(labelText: l10n.okuCategoryLabel),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('-')),
                      for (final cat in OkuCategory.values)
                        DropdownMenuItem(
                          value: cat,
                          child: Text(cat.localizedLabel(l10n)),
                        ),
                    ],
                    onChanged: (v) => setState(() => _oku = v),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<Gender?>(
                    initialValue: _gender,
                    decoration: InputDecoration(labelText: l10n.genderLabel),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('-')),
                      for (final g in Gender.values)
                        DropdownMenuItem(
                          value: g,
                          child: Text(g.localizedLabel(l10n)),
                        ),
                    ],
                    onChanged: (v) => setState(() => _gender = v),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _dobCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.dobLabel,
                      errorText: _err('date_of_birth'),
                    ),
                  ),
                  if (_message != null) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _isError
                              ? AppTokens.roseBgLight
                              : AppTokens.emeraldBgLight,
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusSm),
                          border: Border.all(
                            color: _isError
                                ? AppTokens.roseError
                                : AppTokens.emeraldSuccess,
                          ),
                        ),
                        child: Text(
                          _message!,
                          style: TextStyle(
                            color: _isError
                                ? const Color(0xFF9F1239)
                                : const Color(0xFF065F46),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _submitting ? null : _submit,
                    icon: const Icon(Icons.send_rounded),
                    label: Text(l10n.submitApplication),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
