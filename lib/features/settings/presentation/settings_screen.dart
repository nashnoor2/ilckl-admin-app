import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_env.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../members/presentation/members_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  DateTime? _lastCached;

  @override
  void initState() {
    super.initState();
    _loadCacheInfo();
  }

  Future<void> _loadCacheInfo() async {
    final dt = await ref.read(jsonCacheStoreProvider).lastGlobalUpdate();
    if (mounted) setState(() => _lastCached = dt);
  }

  Future<void> _disconnectDetEvent() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.disconnectConfirmTitle),
        content: Text(l10n.disconnectConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTokens.roseError,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.disconnectScannerKey),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(detEventTokenProvider.notifier).clearToken();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final settingsCtrl = ref.read(appSettingsProvider.notifier);
    final detToken = ref.watch(detEventTokenProvider).value;
    final ilcklAuth = ref.watch(ilcklAuthControllerProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        children: [
          // DET Event Section
          _SectionTitle(l10n.settingsDetSection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    (detToken ?? '').isNotEmpty
                        ? Icons.verified_user_rounded
                        : Icons.vpn_key_outlined,
                    color: (detToken ?? '').isNotEmpty
                        ? AppTokens.emeraldSuccess
                        : AppTokens.amberWarning,
                  ),
                  title: Text(settings.detEventBaseUrl),
                  subtitle: Text(
                    (detToken ?? '').isNotEmpty
                        ? 'Key connected (${detToken!.substring(0, detToken.length.clamp(0, 10))}…)'
                        : 'No scanner key stored',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.qr_code_2_rounded),
                  title: Text(l10n.reconfigureScannerKey),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/setup?reconfigure=1'),
                ),
                if ((detToken ?? '').isNotEmpty) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.link_off_rounded,
                      color: AppTokens.roseError,
                    ),
                    title: Text(
                      l10n.disconnectScannerKey,
                      style: const TextStyle(color: AppTokens.roseError),
                    ),
                    onTap: _disconnectDetEvent,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // ILCKL Membership Backend Section
          _SectionTitle(l10n.settingsIlcklSection),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    settings.ilcklAdminBaseUrl,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (preset, label) in [
                        (EnvironmentPreset.production, l10n.presetProduction),
                        (EnvironmentPreset.localIos, l10n.presetLocalIos),
                        (EnvironmentPreset.localAndroid, l10n.presetLocalAndroid),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: settings.ilcklPreset == preset,
                          onSelected: (_) =>
                              settingsCtrl.setIlcklEndpoint(preset: preset),
                        ),
                    ],
                  ),
                  if (ilcklAuth != null && ilcklAuth.isSignedIn) ...[
                    const Divider(height: 22),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.account_circle_rounded),
                      title: Text(ilcklAuth.email ?? '-'),
                      trailing: TextButton(
                        onPressed: () => ref
                            .read(ilcklAuthControllerProvider.notifier)
                            .logout(),
                        child: Text(l10n.signOut),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Preferences
          _SectionTitle(l10n.settingsPreferencesSection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(l10n.languageLabel),
                  trailing: DropdownButton<String?>(
                    value: settings.localeCode,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(l10n.languageSystem),
                      ),
                      DropdownMenuItem(
                        value: 'en',
                        child: Text(l10n.languageEn),
                      ),
                      DropdownMenuItem(
                        value: 'ms',
                        child: Text(l10n.languageMs),
                      ),
                    ],
                    onChanged: settingsCtrl.setLocaleCode,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(l10n.themeLabel),
                  trailing: DropdownButton<ThemeMode>(
                    value: settings.themeMode,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text(l10n.themeSystem),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text(l10n.themeLight),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text(l10n.themeDark),
                      ),
                    ],
                    onChanged: (mode) {
                      if (mode != null) settingsCtrl.setThemeMode(mode);
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_rounded),
                  title: Text(l10n.soundFeedbackLabel),
                  value: settings.soundEnabled,
                  onChanged: settingsCtrl.setSoundEnabled,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.vibration_rounded),
                  title: Text(l10n.hapticFeedbackLabel),
                  value: settings.hapticsEnabled,
                  onChanged: settingsCtrl.setHapticsEnabled,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.barcode_reader),
                  title: Text(l10n.wedgeModeLabel),
                  subtitle: Text(l10n.wedgeModeSubtitle),
                  value: settings.continuousWedgeMode,
                  onChanged: settingsCtrl.setContinuousWedgeMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Offline Cache
          _SectionTitle(l10n.settingsOfflineSection),
          Card(
            child: ListTile(
              leading: const Icon(Icons.offline_pin_outlined),
              title: Text(
                _lastCached == null
                    ? l10n.noCachedData
                    : l10n.lastCachedLabel(
                        DateTimeUtils.formatMytDateTime(_lastCached),
                      ),
              ),
              trailing: TextButton(
                onPressed: () async {
                  await ref.read(jsonCacheStoreProvider).clearAll();
                  await _loadCacheInfo();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.cacheCleared)),
                  );
                },
                child: Text(l10n.clearCache),
              ),
            ),
          ),

          if (kDebugMode) ...[
            const SizedBox(height: 18),
            _SectionTitle(l10n.settingsDeveloperSection),
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.science_outlined),
                title: Text(l10n.debugMockToggleLabel),
                subtitle: Text(l10n.debugMockToggleSubtitle),
                value: settings.debugUseMockMemberAdmin,
                onChanged: settingsCtrl.setDebugUseMockMemberAdmin,
              ),
            ),
          ],

          const SizedBox(height: 18),
          _SectionTitle(l10n.settingsAboutSection),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppEnv.organizationName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${AppEnv.organizationRegNo} · v1.0.0',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.accessibilitySummary,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
