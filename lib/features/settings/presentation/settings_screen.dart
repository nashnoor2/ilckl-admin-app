import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_env.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Production Settings screen: strictly user account actions and device preferences.
/// Zero API keys, zero server URLs, zero UUIDs, and zero local/debug controls.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final settingsCtrl = ref.read(appSettingsProvider.notifier);
    final session = ref.watch(detEventSessionProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        children: [
          _SectionTitle(l10n.accountSection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    (session?.hasAccess ?? false)
                        ? Icons.verified_user_rounded
                        : Icons.account_circle_outlined,
                    color: (session?.hasAccess ?? false)
                        ? AppTokens.emeraldSuccess
                        : AppTokens.amberWarning,
                  ),
                  title: Text(session?.user?.email ?? session?.email ?? l10n.notSignedIn),
                  subtitle: Text(
                    session?.user != null
                        ? session!.user!.displayRole
                        : l10n.notSignedIn,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.swap_horiz_rounded),
                  title: Text(l10n.switchAccount),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/login?switch=1'),
                ),
                if (session?.isConfigured ?? false) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: AppTokens.roseError,
                    ),
                    title: Text(
                      l10n.signOut,
                      style: const TextStyle(color: AppTokens.roseError),
                    ),
                    onTap: () async {
                      await ref.read(detEventSessionProvider.notifier).signOut();
                      if (context.mounted) context.go('/login');
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          _SectionTitle(l10n.preferencesSection),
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

          Card(
            child: ListTile(
              leading: const Icon(Icons.cleaning_services_outlined),
              title: Text(l10n.clearCache),
              onTap: () async {
                await ref.read(jsonCacheStoreProvider).clearAll();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.cacheCleared)),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          _SectionTitle(l10n.aboutSection),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    AppEnv.organizationName,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${AppEnv.organizationRegNo} · v${AppEnv.appVersion}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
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
