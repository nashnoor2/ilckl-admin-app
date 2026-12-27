import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/setup_qr_parser.dart';
import '../../../l10n/app_localizations.dart';
import '../data/setup_repository.dart';
import 'setup_qr_scan_dialog.dart';

final setupRepositoryProvider = Provider<SetupRepository>((ref) {
  return SetupRepository();
});

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key, this.isReconfiguring = false});

  final bool isReconfiguring;

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late EnvironmentPreset _preset;
  late TextEditingController _urlController;
  final TextEditingController _tokenController = TextEditingController();
  bool _obscureToken = true;
  bool _submitting = false;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(appSettingsProvider);
    _preset = settings.detEventPreset;
    _urlController = TextEditingController(text: settings.detEventBaseUrl);
    final existingToken = ref.read(detEventTokenProvider).value;
    if (existingToken != null && existingToken.isNotEmpty) {
      _tokenController.text = existingToken;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  void _selectPreset(EnvironmentPreset preset) {
    setState(() {
      _preset = preset;
      if (preset != EnvironmentPreset.custom) {
        _urlController.text = AppEnv.detEventUrlForPreset(preset);
      }
      _statusMessage = null;
    });
  }

  Future<void> _scanSetupQr() async {
    final parsed = await showDialog<ParsedSetupQr>(
      context: context,
      builder: (_) => SetupQrScanDialog(defaultBaseUrl: _urlController.text),
    );
    if (parsed == null || !mounted) return;
    setState(() {
      _preset = parsed.baseUrl == AppEnv.detEventDefaultProd
          ? EnvironmentPreset.production
          : EnvironmentPreset.custom;
      _urlController.text = parsed.baseUrl;
      _tokenController.text = parsed.token;
      _statusMessage = null;
    });
  }

  Future<void> _pasteToken() async {
    final clip = await Clipboard.getData(Clipboard.kTextPlain);
    final text = clip?.text?.trim();
    if (text == null || text.isEmpty || !mounted) return;
    final parsed = SetupQrParser.parse(text, defaultBaseUrl: _urlController.text);
    setState(() {
      if (parsed != null) {
        _tokenController.text = parsed.token;
        _urlController.text = parsed.baseUrl;
        _preset = parsed.baseUrl == AppEnv.detEventDefaultProd
            ? EnvironmentPreset.production
            : EnvironmentPreset.custom;
      } else {
        _tokenController.text = text;
      }
      _statusMessage = null;
    });
  }

  Future<void> _verifyAndConnect() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    final rawUrl = _urlController.text.trim();
    final apiKey = _tokenController.text.trim();

    if (!AppEnv.isAllowedUrl(rawUrl)) {
      setState(() {
        _statusIsError = true;
        _statusMessage = l10n.httpsRequiredError;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _statusMessage = null;
    });

    try {
      final result = await ref.read(setupRepositoryProvider).verifyConnection(
            rawBaseUrl: rawUrl,
            apiKey: apiKey,
          );

      await ref.read(appSettingsProvider.notifier).setDetEventEndpoint(
            preset: _preset,
            customUrl: result.normalizedBaseUrl,
          );
      if (apiKey.isNotEmpty) {
        await ref.read(detEventTokenProvider.notifier).saveToken(apiKey);
      }

      if (!mounted) return;
      setState(() {
        _statusIsError = false;
        _statusMessage = l10n.connectionSuccess(result.eventCount);
      });

      if (widget.isReconfiguring && context.canPop()) {
        context.pop(true);
      } else {
        context.go('/events');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _statusIsError = true;
        _statusMessage = e.message;
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.setupTitle),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTokens.spaceXl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Branded Header Card
                    Container(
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
                                      l10n.appTitle,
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
                            l10n.setupSubtitle,
                            style: const TextStyle(
                              color: Color(0xFFDCE6F7),
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTokens.spaceXl),

                    Text(
                      l10n.setupPresetLabel,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: AppTokens.spaceSm),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(l10n.presetProduction),
                          selected: _preset == EnvironmentPreset.production,
                          onSelected: (_) => _selectPreset(EnvironmentPreset.production),
                        ),
                        ChoiceChip(
                          label: Text(l10n.presetLocalIos),
                          selected: _preset == EnvironmentPreset.localIos,
                          onSelected: (_) => _selectPreset(EnvironmentPreset.localIos),
                        ),
                        ChoiceChip(
                          label: Text(l10n.presetLocalAndroid),
                          selected: _preset == EnvironmentPreset.localAndroid,
                          onSelected: (_) => _selectPreset(EnvironmentPreset.localAndroid),
                        ),
                        ChoiceChip(
                          label: Text(l10n.presetCustom),
                          selected: _preset == EnvironmentPreset.custom,
                          onSelected: (_) => _selectPreset(EnvironmentPreset.custom),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.spaceLg),

                    TextFormField(
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: l10n.baseUrlLabel,
                        hintText: l10n.baseUrlHint,
                        prefixIcon: const Icon(Icons.link_rounded),
                      ),
                      onChanged: (_) {
                        if (_preset != EnvironmentPreset.custom) {
                          setState(() => _preset = EnvironmentPreset.custom);
                        }
                      },
                      validator: (val) {
                        if (val == null || AppEnv.normalizeApiBaseUrl(val).isEmpty) {
                          return l10n.required;
                        }
                        if (!AppEnv.isAllowedUrl(val)) {
                          return l10n.httpsRequiredError;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppTokens.spaceLg),

                    TextFormField(
                      controller: _tokenController,
                      obscureText: _obscureToken,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: l10n.apiKeyLabel,
                        hintText: l10n.apiKeyHint,
                        prefixIcon: const Icon(Icons.vpn_key_rounded),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: l10n.pasteKey,
                              icon: const Icon(Icons.content_paste_rounded),
                              onPressed: _pasteToken,
                            ),
                            IconButton(
                              tooltip: _obscureToken ? 'Show' : 'Hide',
                              icon: Icon(
                                _obscureToken
                                    ? Icons.visibility_rounded
                                    : Icons.visibility_off_rounded,
                              ),
                              onPressed: () =>
                                  setState(() => _obscureToken = !_obscureToken),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.spaceMd),

                    OutlinedButton.icon(
                      onPressed: _submitting ? null : _scanSetupQr,
                      icon: const Icon(Icons.qr_code_2_rounded),
                      label: Text(l10n.scanSetupQr),
                    ),

                    if (_statusMessage != null) ...[
                      const SizedBox(height: AppTokens.spaceLg),
                      Semantics(
                        liveRegion: true,
                        child: Container(
                          padding: const EdgeInsets.all(AppTokens.spaceMd),
                          decoration: BoxDecoration(
                            color: _statusIsError
                                ? (isDark ? AppTokens.roseBgDark : AppTokens.roseBgLight)
                                : (isDark
                                    ? AppTokens.emeraldBgDark
                                    : AppTokens.emeraldBgLight),
                            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                            border: Border.all(
                              color: _statusIsError
                                  ? AppTokens.roseError
                                  : AppTokens.emeraldSuccess,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _statusIsError
                                    ? Icons.error_outline_rounded
                                    : Icons.check_circle_outline_rounded,
                                color: _statusIsError
                                    ? (isDark ? const Color(0xFFFDA4AF) : AppTokens.roseError)
                                    : (isDark
                                        ? const Color(0xFF6EE7B7)
                                        : AppTokens.emeraldSuccess),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _statusMessage!,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: AppTokens.spaceXl),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTokens.goldAccent,
                        foregroundColor: AppTokens.navyDark,
                      ),
                      onPressed: _submitting ? null : _verifyAndConnect,
                      icon: _submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTokens.navyDark,
                              ),
                            )
                          : const Icon(Icons.verified_user_rounded),
                      label: Text(l10n.verifyAndConnect),
                    ),

                    if (!widget.isReconfiguring) ...[
                      const SizedBox(height: AppTokens.spaceMd),
                      TextButton(
                        onPressed: () => context.go('/events'),
                        child: Text(l10n.skipToPublicEvents),
                      ),
                      TextButton(
                        onPressed: () => context.go('/members'),
                        child: Text(l10n.openIlcklLogin),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
