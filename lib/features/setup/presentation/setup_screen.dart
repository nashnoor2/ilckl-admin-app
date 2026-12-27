import 'package:clerk_auth/clerk_auth.dart' show ClerkError;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../members/presentation/members_providers.dart';
import '../data/clerk_event_auth_service.dart' show formatClerkError;
import 'event_access_gate.dart';

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key, this.isReconfiguring = false});

  final bool isReconfiguring;

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _supaFormKey = GlobalKey<FormState>();
  final _clerkEmailFormKey = GlobalKey<FormState>();

  late EnvironmentPreset _detPreset;
  late EnvironmentPreset _ilcklPreset;
  late TextEditingController _detUrlController;
  late TextEditingController _ilcklUrlController;
  late TextEditingController _clerkKeyController;

  // Tab 1: ILCKL / Supabase Unified Login
  final _supaEmailController = TextEditingController();
  final _supaPasswordController = TextEditingController();
  bool _obscureSupaPassword = true;
  bool _supaLoading = false;
  String? _supaError;

  // Tab 2: Clerk Email OTP
  final _clerkEmailController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  bool _clerkLoading = false;
  String? _clerkStatusMessage;
  bool _clerkStatusIsError = false;

  DetEventSessionState? _blockedSession;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(appSettingsProvider);
    _detPreset = settings.detEventPreset;
    _ilcklPreset = settings.ilcklPreset;
    _detUrlController = TextEditingController(text: settings.detEventBaseUrl);
    _ilcklUrlController =
        TextEditingController(text: settings.ilcklAdminBaseUrl);
    _clerkKeyController =
        TextEditingController(text: settings.clerkPublishableKey);
  }

  @override
  void dispose() {
    _detUrlController.dispose();
    _ilcklUrlController.dispose();
    _clerkKeyController.dispose();
    _supaEmailController.dispose();
    _supaPasswordController.dispose();
    _clerkEmailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _selectDetPreset(EnvironmentPreset preset) {
    setState(() {
      _detPreset = preset;
      if (preset != EnvironmentPreset.custom) {
        _detUrlController.text = AppEnv.detEventUrlForPreset(preset);
      }
    });
  }

  void _selectIlcklPreset(EnvironmentPreset preset) {
    setState(() {
      _ilcklPreset = preset;
      if (preset != EnvironmentPreset.custom) {
        _ilcklUrlController.text = AppEnv.ilcklAdminUrlForPreset(preset);
      }
    });
  }

  Future<bool> _persistServerConfig() async {
    final l10n = AppLocalizations.of(context);
    final rawDet = _detUrlController.text.trim();
    final rawIlckl = _ilcklUrlController.text.trim();

    if (!AppEnv.isAllowedUrl(rawDet) || !AppEnv.isAllowedUrl(rawIlckl)) {
      setState(() {
        _supaError = l10n.httpsRequiredError;
        _clerkStatusIsError = true;
        _clerkStatusMessage = l10n.httpsRequiredError;
      });
      return false;
    }

    final notifier = ref.read(appSettingsProvider.notifier);
    await notifier.setDetEventEndpoint(
      preset: _detPreset,
      customUrl: AppEnv.normalizeApiBaseUrl(rawDet),
    );
    await notifier.setIlcklEndpoint(
      preset: _ilcklPreset,
      customUrl: AppEnv.normalizeApiBaseUrl(rawIlckl),
    );
    final clerkKey = _clerkKeyController.text.trim();
    if (AppEnv.isValidClerkPublishableKey(clerkKey)) {
      await notifier.setClerkPublishableKey(clerkKey);
    }
    return true;
  }

  Future<void> _signInSupabase() async {
    if (!(_supaFormKey.currentState?.validate() ?? false)) return;
    if (!await _persistServerConfig()) return;
    if (!mounted) return;

    setState(() {
      _supaLoading = true;
      _supaError = null;
      _blockedSession = null;
    });

    try {
      await ref.read(ilcklAuthControllerProvider.notifier).login(
            _supaEmailController.text.trim(),
            _supaPasswordController.text,
          );
      final session =
          await ref.read(detEventSessionProvider.notifier).recheckAccess();
      if (!mounted) return;

      if (!session.hasStaffOrAdminAccess) {
        setState(() => _blockedSession = session);
        return;
      }

      if (widget.isReconfiguring && context.canPop()) {
        context.pop(true);
      } else {
        context.go('/events');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _supaError = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _supaError = e.toString());
    } finally {
      if (mounted) setState(() => _supaLoading = false);
    }
  }

  Future<void> _sendClerkOtp({bool resend = false}) async {
    if (!(_clerkEmailFormKey.currentState?.validate() ?? false)) return;
    if (!await _persistServerConfig()) return;
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    final clerkKey = _clerkKeyController.text.trim();
    if (!AppEnv.isValidClerkPublishableKey(clerkKey)) {
      setState(() {
        _clerkStatusIsError = true;
        _clerkStatusMessage =
            'Invalid Clerk publishable key (expected pk_test_ or pk_live_).';
      });
      return;
    }

    setState(() {
      _clerkLoading = true;
      _clerkStatusMessage = null;
      _blockedSession = null;
    });

    try {
      final email = _clerkEmailController.text.trim();
      await ref.read(clerkEventAuthServiceProvider).sendEmailCode(
            publishableKey: clerkKey,
            email: email,
            resetExisting: resend,
          );
      if (!mounted) return;
      setState(() {
        _otpSent = true;
        _clerkStatusIsError = false;
        _clerkStatusMessage = l10n.otpCodeSent(email);
      });
    } on ClerkError catch (e) {
      if (!mounted) return;
      setState(() {
        _clerkStatusIsError = true;
        _clerkStatusMessage = formatClerkError(e);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _clerkStatusIsError = true;
        _clerkStatusMessage = e.toString();
      });
    } finally {
      if (mounted) setState(() => _clerkLoading = false);
    }
  }

  Future<void> _verifyClerkOtp() async {
    final l10n = AppLocalizations.of(context);
    final code = _otpController.text.trim();
    if (code.length < 4) {
      setState(() {
        _clerkStatusIsError = true;
        _clerkStatusMessage = l10n.otpCodeHint;
      });
      return;
    }

    setState(() {
      _clerkLoading = true;
      _clerkStatusMessage = null;
      _blockedSession = null;
    });

    try {
      final clerkKey = _clerkKeyController.text.trim();
      await ref.read(clerkEventAuthServiceProvider).verifyEmailCode(
            publishableKey: clerkKey,
            email: _clerkEmailController.text.trim(),
            code: code,
          );

      final session =
          await ref.read(detEventSessionProvider.notifier).activateClerkSession();
      if (!mounted) return;

      if (!session.hasStaffOrAdminAccess) {
        setState(() => _blockedSession = session);
        return;
      }

      if (widget.isReconfiguring && context.canPop()) {
        context.pop(true);
      } else {
        context.go('/events');
      }
    } on ClerkError catch (e) {
      if (!mounted) return;
      setState(() {
        _clerkStatusIsError = true;
        _clerkStatusMessage = formatClerkError(e);
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _clerkStatusIsError = true;
        _clerkStatusMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _clerkStatusIsError = true;
        _clerkStatusMessage = e.toString();
      });
    } finally {
      if (mounted) setState(() => _clerkLoading = false);
    }
  }

  Widget _buildServerSettings(AppLocalizations l10n) {
    final isTestKey = AppEnv.isClerkTestKey(_clerkKeyController.text);
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.tune_rounded),
        title: Row(
          children: [
            Expanded(
              child: Text(
                l10n.clerkServerSettings,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            StatusBadge(
              label: isTestKey ? l10n.clerkTestKeyBadge : l10n.clerkLiveKeyBadge,
              tone: isTestKey ? BadgeTone.warning : BadgeTone.success,
              compact: true,
            ),
          ],
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.baseUrlLabel,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          const SizedBox(height: 6),
          _PresetChips(selected: _detPreset, onSelect: _selectDetPreset),
          const SizedBox(height: 10),
          TextField(
            controller: _detUrlController,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: l10n.baseUrlLabel,
              hintText: l10n.baseUrlHint,
            ),
          ),
          const Divider(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.settingsIlcklSection,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          const SizedBox(height: 6),
          _PresetChips(selected: _ilcklPreset, onSelect: _selectIlcklPreset),
          const SizedBox(height: 10),
          TextField(
            controller: _ilcklUrlController,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'ILCKL Admin Base URL',
              hintText: 'https://admin.ilckl.org.my',
            ),
          ),
          const Divider(height: 24),
          TextField(
            controller: _clerkKeyController,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.clerkKeyLabel,
              hintText: 'pk_live_... / pk_test_...',
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_blockedSession != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.setupTitle)),
        body: SafeArea(
          child: EventAccessGate(session: _blockedSession!),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.setupTitle),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: AppTokens.goldAccent,
            indicatorWeight: 3,
            tabs: [
              Tab(text: l10n.authTabSupabase),
              Tab(text: l10n.authTabClerk),
            ],
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: TabBarView(
                children: [
                  // Tab 1 (Default): Unified ILCKL / Supabase Login
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(AppTokens.spaceXl),
                    child: Form(
                      key: _supaFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _BrandBanner(
                            title: l10n.appTitle,
                            subtitle: l10n.supabaseSignInSubtitle,
                          ),
                          const SizedBox(height: AppTokens.spaceLg),
                          TextFormField(
                            controller: _supaEmailController,
                            enabled: !_supaLoading,
                            keyboardType: TextInputType.emailAddress,
                            autocorrect: false,
                            decoration: InputDecoration(
                              labelText: l10n.emailLabel,
                              prefixIcon: const Icon(Icons.email_outlined),
                            ),
                            validator: (v) =>
                                (v == null || !v.contains('@'))
                                    ? l10n.required
                                    : null,
                          ),
                          const SizedBox(height: AppTokens.spaceMd),
                          TextFormField(
                            controller: _supaPasswordController,
                            enabled: !_supaLoading,
                            obscureText: _obscureSupaPassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _signInSupabase(),
                            decoration: InputDecoration(
                              labelText: l10n.passwordLabel,
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                tooltip: _obscureSupaPassword ? 'Show' : 'Hide',
                                icon: Icon(
                                  _obscureSupaPassword
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_rounded,
                                ),
                                onPressed: () => setState(
                                  () => _obscureSupaPassword =
                                      !_obscureSupaPassword,
                                ),
                              ),
                            ),
                            validator: (v) =>
                                (v == null || v.isEmpty) ? l10n.required : null,
                          ),
                          if (_supaError != null) ...[
                            const SizedBox(height: AppTokens.spaceMd),
                            _StatusBox(
                              message: _supaError!,
                              isError: true,
                              isDark: isDark,
                            ),
                          ],
                          const SizedBox(height: AppTokens.spaceLg),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTokens.goldAccent,
                              foregroundColor: AppTokens.navyDark,
                            ),
                            onPressed: _supaLoading ? null : _signInSupabase,
                            icon: _supaLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTokens.navyDark,
                                    ),
                                  )
                                : const Icon(Icons.login_rounded),
                            label: Text(l10n.signIn),
                          ),
                          const SizedBox(height: AppTokens.spaceLg),
                          _buildServerSettings(l10n),
                          if (!widget.isReconfiguring) ...[
                            const SizedBox(height: AppTokens.spaceMd),
                            TextButton(
                              onPressed: () => context.go('/events'),
                              child: Text(l10n.skipToPublicEvents),
                            ),
                            TextButton(
                              onPressed: () => context.go('/members'),
                              child: Text(l10n.continueToMembers),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Tab 2: Clerk Email OTP Sign-In
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(AppTokens.spaceXl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _BrandBanner(
                          title: l10n.authTabClerk,
                          subtitle: l10n.clerkSignInSubtitle,
                        ),
                        const SizedBox(height: AppTokens.spaceLg),
                        Form(
                          key: _clerkEmailFormKey,
                          child: TextFormField(
                            controller: _clerkEmailController,
                            enabled: !_otpSent && !_clerkLoading,
                            keyboardType: TextInputType.emailAddress,
                            autocorrect: false,
                            decoration: InputDecoration(
                              labelText: l10n.emailLabel,
                              prefixIcon: const Icon(Icons.email_outlined),
                            ),
                            validator: (v) =>
                                (v == null || !v.contains('@'))
                                    ? l10n.required
                                    : null,
                          ),
                        ),
                        if (_otpSent) ...[
                          const SizedBox(height: AppTokens.spaceMd),
                          TextField(
                            controller: _otpController,
                            enabled: !_clerkLoading,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _verifyClerkOtp(),
                            decoration: InputDecoration(
                              labelText: l10n.otpCodeLabel,
                              hintText: l10n.otpCodeHint,
                              prefixIcon: const Icon(Icons.pin_outlined),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              TextButton(
                                onPressed: _clerkLoading
                                    ? null
                                    : () => setState(() {
                                          _otpSent = false;
                                          _otpController.clear();
                                          _clerkStatusMessage = null;
                                        }),
                                child: Text(l10n.changeEmail),
                              ),
                              TextButton(
                                onPressed: _clerkLoading
                                    ? null
                                    : () => _sendClerkOtp(resend: true),
                                child: Text(l10n.resendCode),
                              ),
                            ],
                          ),
                        ],
                        if (_clerkStatusMessage != null) ...[
                          const SizedBox(height: AppTokens.spaceMd),
                          _StatusBox(
                            message: _clerkStatusMessage!,
                            isError: _clerkStatusIsError,
                            isDark: isDark,
                          ),
                        ],
                        const SizedBox(height: AppTokens.spaceLg),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTokens.goldAccent,
                            foregroundColor: AppTokens.navyDark,
                          ),
                          onPressed: _clerkLoading
                              ? null
                              : (_otpSent ? _verifyClerkOtp : _sendClerkOtp),
                          icon: _clerkLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppTokens.navyDark,
                                  ),
                                )
                              : Icon(
                                  _otpSent
                                      ? Icons.verified_user_rounded
                                      : Icons.mark_email_read_outlined,
                                ),
                          label: Text(
                            _otpSent ? l10n.verifyAndSignIn : l10n.sendCode,
                          ),
                        ),
                        const SizedBox(height: AppTokens.spaceLg),
                        _buildServerSettings(l10n),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandBanner extends StatelessWidget {
  const _BrandBanner({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.spaceLg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTokens.navyPrimary, AppTokens.navyDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        border: Border.all(
          color: AppTokens.goldAccent.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTokens.goldAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: AppTokens.navyDark,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      AppEnv.organizationRegNo,
                      style: TextStyle(
                        color: AppTokens.goldLight,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFFDCE6F7),
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetChips extends StatelessWidget {
  const _PresetChips({required this.selected, required this.onSelect});

  final EnvironmentPreset selected;
  final ValueChanged<EnvironmentPreset> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: Text(l10n.presetProduction),
          selected: selected == EnvironmentPreset.production,
          onSelected: (_) => onSelect(EnvironmentPreset.production),
        ),
        ChoiceChip(
          label: Text(l10n.presetLocalIos),
          selected: selected == EnvironmentPreset.localIos,
          onSelected: (_) => onSelect(EnvironmentPreset.localIos),
        ),
        ChoiceChip(
          label: Text(l10n.presetLocalAndroid),
          selected: selected == EnvironmentPreset.localAndroid,
          onSelected: (_) => onSelect(EnvironmentPreset.localAndroid),
        ),
      ],
    );
  }
}

class _StatusBox extends StatelessWidget {
  const _StatusBox({
    required this.message,
    required this.isError,
    required this.isDark,
  });

  final String message;
  final bool isError;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        decoration: BoxDecoration(
          color: isError
              ? (isDark ? AppTokens.roseBgDark : AppTokens.roseBgLight)
              : (isDark ? AppTokens.emeraldBgDark : AppTokens.emeraldBgLight),
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          border: Border.all(
            color: isError ? AppTokens.roseError : AppTokens.emeraldSuccess,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: isError
                  ? (isDark ? const Color(0xFFFDA4AF) : AppTokens.roseError)
                  : (isDark
                      ? const Color(0xFF6EE7B7)
                      : AppTokens.emeraldSuccess),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
