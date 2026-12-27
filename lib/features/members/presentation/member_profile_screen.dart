import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/models/member_models.dart';
import 'members_providers.dart';

class MemberProfileView extends ConsumerWidget {
  const MemberProfileView({super.key, required this.member});

  final Member member;

  BadgeTone _toneForStatus(MembershipStatus status) => switch (status) {
        MembershipStatus.active => BadgeTone.success,
        MembershipStatus.pending => BadgeTone.warning,
        MembershipStatus.expired => BadgeTone.gold,
        MembershipStatus.rejected || MembershipStatus.deactivated => BadgeTone.danger,
      };

  Future<void> _showEditSheet(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditProfileSheet(member: member),
    );
  }

  Future<void> _showDigitalCard(BuildContext context, WidgetRef ref) async {
    ref.invalidate(memberCardProvider);
    await showDialog<void>(
      context: context,
      builder: (_) => const _DigitalCardDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(ilcklAuthControllerProvider.notifier).refreshProfile(),
      child: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        children: [
          if (member.membershipStatus == MembershipStatus.pending)
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppTokens.amberBgDark
                    : AppTokens.amberBgLight,
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                border: Border.all(color: AppTokens.amberWarning),
              ),
              child: Row(
                children: [
                  const Icon(Icons.hourglass_top_rounded,
                      color: AppTokens.amberWarning),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.pendingApprovalBanner,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          member.fullName,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      StatusBadge(
                        label: member.membershipStatus.localizedLabel(l10n),
                        tone: _toneForStatus(member.membershipStatus),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    member.email,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const Divider(height: 24),
                  _InfoRow(
                    label: l10n.membershipNoLabel,
                    value: member.membershipNo ?? '-',
                  ),
                  _InfoRow(
                    label: l10n.membershipTypeLabel,
                    value: member.membershipType?.name ?? '-',
                  ),
                  _InfoRow(
                    label: l10n.icNumberLabel,
                    value: member.icNumber ?? '-',
                  ),
                  _InfoRow(
                    label: l10n.okuCategoryLabel,
                    value: member.okuCategory?.localizedLabel(l10n) ?? '-',
                  ),
                  _InfoRow(
                    label: l10n.phoneLabel,
                    value: member.phoneNumber ?? '-',
                  ),
                  _InfoRow(
                    label: l10n.addressLabel,
                    value: member.address ?? '-',
                  ),
                  _InfoRow(
                    label: l10n.registrationDateLabel,
                    value: DateTimeUtils.formatIsoDate(member.registrationDate),
                  ),
                  _InfoRow(
                    label: l10n.expiryDateLabel,
                    value: DateTimeUtils.formatIsoDate(member.expiryDate),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppTokens.goldAccent,
              foregroundColor: AppTokens.navyDark,
            ),
            onPressed: member.canViewDigitalCard
                ? () => _showDigitalCard(context, ref)
                : null,
            icon: const Icon(Icons.badge_rounded),
            label: Text(l10n.viewDigitalCard),
          ),
          if (!member.canViewDigitalCard) ...[
            const SizedBox(height: 6),
            Text(
              l10n.cardUnavailable,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showEditSheet(context, ref),
                  icon: const Icon(Icons.edit_rounded),
                  label: Text(l10n.editProfile),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      ref.read(ilcklAuthControllerProvider.notifier).logout(),
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(l10n.signOut),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _DigitalCardDialog extends ConsumerWidget {
  const _DigitalCardDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cardAsync = ref.watch(memberCardProvider);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: cardAsync.when(
            loading: () => const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: AppTokens.roseError, size: 42),
                const SizedBox(height: 10),
                Text(
                  err is ApiException ? err.message : err.toString(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.close),
                ),
              ],
            ),
            data: (card) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTokens.navyPrimary, AppTokens.navyDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                    border: Border.all(color: AppTokens.goldAccent, width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.digitalCardTitle,
                        style: const TextStyle(
                          color: AppTokens.goldLight,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        card.fullName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        card.membershipNo,
                        style: const TextStyle(
                          color: AppTokens.goldLight,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      if ((card.membershipTypeName ?? '').isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          card.membershipTypeName!,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                      const SizedBox(height: 14),
                      if (card.membershipNo.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: QrImageView(
                            data: card.membershipNo,
                            size: 140,
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        '${l10n.expiryDateLabel}: ${DateTimeUtils.formatIsoDate(card.expiryDate)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.close),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet({required this.member});
  final Member member;

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _titleCtrl;
  late TextEditingController _natCtrl;
  late TextEditingController _dobCtrl;
  OkuCategory? _oku;
  Gender? _gender;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    _nameCtrl = TextEditingController(text: m.fullName);
    _phoneCtrl = TextEditingController(text: m.phoneNumber ?? '');
    _addrCtrl = TextEditingController(text: m.address ?? '');
    _titleCtrl = TextEditingController(text: m.title ?? '');
    _natCtrl = TextEditingController(text: m.nationality ?? '');
    _dobCtrl = TextEditingController(text: m.dateOfBirth ?? '');
    _oku = m.okuCategory;
    _gender = m.gender;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addrCtrl.dispose();
    _titleCtrl.dispose();
    _natCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(ilcklAuthControllerProvider.notifier).updateProfile(
            MemberProfileUpdateRequest(
              fullName: _nameCtrl.text,
              phoneNumber: _phoneCtrl.text,
              address: _addrCtrl.text,
              okuCategory: _oku,
              title: _titleCtrl.text,
              gender: _gender,
              nationality: _natCtrl.text,
              dateOfBirth: _dobCtrl.text,
            ),
          );
      if (!mounted) return;
      Navigator.of(context).pop();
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

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.editProfile,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(labelText: l10n.fullNameLabel),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.required : null,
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
                decoration: InputDecoration(labelText: l10n.okuCategoryLabel),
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
              TextFormField(
                controller: _titleCtrl,
                decoration: InputDecoration(labelText: l10n.titleLabel),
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
                controller: _natCtrl,
                decoration: InputDecoration(labelText: l10n.nationalityLabel),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _dobCtrl,
                decoration: InputDecoration(labelText: l10n.dobLabel),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
