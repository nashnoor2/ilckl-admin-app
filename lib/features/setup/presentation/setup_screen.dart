import 'package:clerk_auth/clerk_auth.dart' show ClerkError;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../data/clerk_event_auth_service.dart' show formatClerkError;
import 'event_access_gate.dart';

/// Production dual-login screen: ILCKL (Supabase) email/password and Clerk Email OTP.
/// Contains zero server URL, API key, or local environment editors.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key, this.isSwitching = false});

  final bool isSwitching;

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _supaFormKey = GlobalKey<FormState>();
  final _clerkEmailFormKey = GlobalKey<FormState>();

  final _supaEmailController = TextEditingController();
  final _supaPasswordController = TextEditingController();
  bool _obscureSupaPassword = true;
  bool _supaLoading = false;
  String? _supaError;

  final _clerkEmailController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  bool _clerkLoading = false;
  String? _clerkStatusMessage;
  bool _clerkStatusIsError = false;

  DetEventSessionState? _blockedSession;

  @override
  void dispose() {
    _supaEmailController.dispose();
    _supaPasswordController.dispose();
    _clerkEmailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _signInSupabase() async {
    if (!(_supaFormKey.currentState?.validate() ?? false)) return;
    setState(() {
      _supaLoading = true;
      _supaError = null;
      _blockedSession = null;
    });

    try {
      await ref.read(supabaseAuthServiceProvider).login(
            email: _supaEmailController.text.trim(),
            password: _supaPasswordController.text,
          );
      final session =
          await ref.read(detEventSessionProvider.notifier).activateSupabaseSession();
      if (!mounted) return;

      if (!session.hasAccess) {
        setState(() => _blockedSession = session);
        return;
      }

      if (widget.isSwitching && context.canPop()) {
        context.pop();
      } else {
        context.go('/scan');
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
    final l10n = AppLocalizations.of(context);
    setState(() {
      _clerkLoading = true;
      _clerkStatusMessage = null;
      _blockedSession = null;
    });

    try {
      final email = _clerkEmailController.text.trim();
      await ref.read(clerkEventAuthServiceProvider).sendEmailCode(
            publishableKey: AppEnv.clerkPublishableKey,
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
      await ref.read(clerkEventAuthServiceProvider).verifyEmailCode(
            publishableKey: AppEnv.clerkPublishableKey,
            email: _clerkEmailController.text.trim(),
            code: code,
          );
      final session =
          await ref.read(detEventSessionProvider.notifier).activateClerkSession();
      if (!mounted) return;

      if (!session.hasAccess) {
        setState(() => _blockedSession = session);
        return;
      }

      if (widget.isSwitching && context.canPop()) {
        context.pop();
      } else {
        context.go('/scan');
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_blockedSession != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.signInTitle)),
        body: SafeArea(
          child: EventAccessGate(session: _blockedSession!),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.signInTitle),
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
              constraints: const BoxConstraints(maxWidth: 500),
              child: TabBarView(
                children: [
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
                              prefixIcon:
                                  const Icon(Icons.lock_outline_rounded),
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
                        ],
                      ),
                    ),
                  ),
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
