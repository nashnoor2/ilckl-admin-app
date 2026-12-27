import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/setup/domain/event_auth_provider.dart';

class AppSettings {
  const AppSettings({
    required this.authMode,
    required this.localeCode,
    required this.themeMode,
    required this.soundEnabled,
    required this.hapticsEnabled,
    required this.continuousWedgeMode,
    required this.lastEventId,
  });

  final EventAuthMode? authMode;
  final String? localeCode; // null = system, 'en', 'ms'
  final ThemeMode themeMode;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool continuousWedgeMode;
  final String? lastEventId;

  Locale? get locale => localeCode == null ? null : Locale(localeCode!);

  AppSettings copyWith({
    EventAuthMode? Function()? authMode,
    String? Function()? localeCode,
    ThemeMode? themeMode,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? continuousWedgeMode,
    String? Function()? lastEventId,
  }) {
    return AppSettings(
      authMode: authMode != null ? authMode() : this.authMode,
      localeCode: localeCode != null ? localeCode() : this.localeCode,
      themeMode: themeMode ?? this.themeMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      continuousWedgeMode: continuousWedgeMode ?? this.continuousWedgeMode,
      lastEventId: lastEventId != null ? lastEventId() : this.lastEventId,
    );
  }
}

class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  static const _kAuthMode = 'det_event_auth_mode';
  static const _kLocaleCode = 'locale_code';
  static const _kThemeMode = 'theme_mode';
  static const _kSound = 'sound_enabled';
  static const _kHaptics = 'haptics_enabled';
  static const _kWedge = 'continuous_wedge_mode';
  static const _kLastEventId = 'last_event_id';

  AppSettings load() {
    // Purge legacy local/dev keys left behind from v1.x upgrades.
    for (final legacy in const [
      'det_event_preset',
      'det_event_custom_url',
      'clerk_publishable_key',
      'ilckl_preset',
      'ilckl_custom_url',
      'debug_mock_member_admin',
    ]) {
      if (_prefs.containsKey(legacy)) {
        _prefs.remove(legacy);
      }
    }

    return AppSettings(
      authMode: _parseAuthMode(_prefs.getString(_kAuthMode)),
      localeCode: _prefs.getString(_kLocaleCode),
      themeMode: _parseThemeMode(_prefs.getString(_kThemeMode)),
      soundEnabled: _prefs.getBool(_kSound) ?? true,
      hapticsEnabled: _prefs.getBool(_kHaptics) ?? true,
      continuousWedgeMode: _prefs.getBool(_kWedge) ?? false,
      lastEventId: _prefs.getString(_kLastEventId),
    );
  }

  Future<void> save(AppSettings settings) async {
    await Future.wait([
      if (settings.authMode == null)
        _prefs.remove(_kAuthMode)
      else
        _prefs.setString(_kAuthMode, settings.authMode!.name),
      if (settings.localeCode == null)
        _prefs.remove(_kLocaleCode)
      else
        _prefs.setString(_kLocaleCode, settings.localeCode!),
      _prefs.setString(_kThemeMode, settings.themeMode.name),
      _prefs.setBool(_kSound, settings.soundEnabled),
      _prefs.setBool(_kHaptics, settings.hapticsEnabled),
      _prefs.setBool(_kWedge, settings.continuousWedgeMode),
      if (settings.lastEventId == null)
        _prefs.remove(_kLastEventId)
      else
        _prefs.setString(_kLastEventId, settings.lastEventId!),
    ]);
  }

  EventAuthMode? _parseAuthMode(String? raw) {
    for (final value in EventAuthMode.values) {
      if (value.name == raw) return value;
    }
    return null;
  }

  ThemeMode _parseThemeMode(String? raw) {
    for (final value in ThemeMode.values) {
      if (value.name == raw) return value;
    }
    return ThemeMode.system;
  }
}
