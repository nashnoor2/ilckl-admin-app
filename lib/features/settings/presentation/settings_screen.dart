import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_env.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../members/presentation/members_providers.dart';
import '../../setup/domain/event_auth_provider.dart';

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

  String _roleSourceLabel(AppLocalizations l10n, String? source) =>
      switch (source?.toLowerCase()) {
        'supabase_sync' => l10n.roleSourceSync,
        'local' => l10n.roleSourceLocal,
        'env' => l10n.roleSourceEnv,
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final settingsCtrl = ref.read(appSettingsProvider.notifier);
    final detSession = ref.watch(detEventSessionProvider).value;
    final ilcklAuth = ref.watch(ilcklAuthControllerProvider).value;
    final isClerk = detSession?.mode == EventAuthMode.clerkJwt;
    final isSupabaseDet = detSession?.mode == EventAuthMode.supabaseJwt;
    final isTestClerkKey = AppEnv.isClerkTestKey(settings.clerkPublishableKey);
    final roleSource = _roleSourceLabel(l10n, detSession?.user?.roleSource);
    final supaUuid = detSession?.supabaseUserId;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        children: [
          // DET Event Auth Section
          _SectionTitle(l10n.detEventAuthSection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    (detSession?.isConfigured ?? false)
                        ? Icons.verified_user_rounded
                        : Icons.account_circle_outlined,
                    color: (detSession?.hasStaffOrAdminAccess ?? false)
                        ? AppTokens.emeraldSuccess
                        : AppTokens.amberWarning,
                  ),
                  title: Text(settings.detEventBaseUrl),
                  subtitle: Text(
                    isSupabaseDet
                        ? [
                            l10n.supabaseConnectedLabel(
                              detSession?.user?.email ?? detSession?.email ?? '-',
                              detSession?.user?.displayAdminBadge ?? 'member',
                            ),
                            if (roleSource.isNotEmpty) roleSource,
                          ].join(' · ')
                        : isClerk
                            ? [
                                l10n.clerkConnectedLabel(
                                  detSession?.user?.email ??
                                      detSession?.email ??
                                      '-',
                                  detSession?.user?.displayAdminBadge ?? 'member',
                                ),
                                if (roleSource.isNotEmpty) roleSource,
                              ].join(' · ')
                            : l10n.notSignedIn,
                  ),
                  trailing: isClerk
                      ? StatusBadge(
                          label: isTestClerkKey
                              ? l10n.clerkTestKeyBadge
                              : l10n.clerkLiveKeyBadge,
                          tone: isTestClerkKey
                              ? BadgeTone.warning
                              : BadgeTone.success,
                          compact: true,
                        )
                      : null,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.confirmation_number_outlined),
                  title: Text(l10n.myTicketsTitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/tickets'),
                ),
                if (detSession?.isConfigured ?? false) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.refresh_rounded),
                    title: Text(l10n.recheckAccess),
                    subtitle: Text(l10n.recheckCacheHint),
                    onTap: () =>
                        ref.read(detEventSessionProvider.notifier).recheckAccess(),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.swap_horiz_rounded),
                  title: Text(l10n.switchSignInMethod),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/setup?reconfigure=1'),
                ),
                if (isClerk) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: AppTokens.roseError,
                    ),
                    title: Text(
                      '${l10n.signOut} (Clerk)',
                      style: const TextStyle(color: AppTokens.roseError),
                    ),
                    onTap: () =>
                        ref.read(detEventSessionProvider.notifier).signOutClerk(),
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
                  if (supaUuid != null && supaUuid.isNotEmpty) ...[
                    const Divider(height: 22),
                    Text(
                      l10n.supabaseUuidLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            supaUuid,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.copy,
                          icon: const Icon(Icons.copy_rounded),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: supaUuid));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.copied)),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                  if (ilcklAuth != null && ilcklAuth.isSignedIn) ...[
                    const Divider(height: 22),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.account_circle_rounded),
                      title: Text(ilcklAuth.email ?? '-'),
                      subtitle: Text(l10n.signOutIlcklNote),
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
                    '${AppEnv.organizationRegNo} · v${AppEnv.appVersion}',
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
