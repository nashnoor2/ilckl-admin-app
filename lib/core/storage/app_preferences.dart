import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/setup/domain/event_auth_provider.dart';
import '../config/app_env.dart';

class AppSettings {
  const AppSettings({
    required this.detEventPreset,
    required this.detEventCustomUrl,
    required this.clerkPublishableKey,
    required this.detEventAuthMode,
    required this.ilcklPreset,
    required this.ilcklCustomUrl,
    required this.localeCode,
    required this.themeMode,
    required this.soundEnabled,
    required this.hapticsEnabled,
    required this.continuousWedgeMode,
    required this.lastEventId,
    required this.debugUseMockMemberAdmin,
  });

  final EnvironmentPreset detEventPreset;
  final String detEventCustomUrl;
  final String clerkPublishableKey;
  final EventAuthMode? detEventAuthMode;
  final EnvironmentPreset ilcklPreset;
  final String ilcklCustomUrl;
  final String? localeCode; // null = system, 'en', 'ms'
  final ThemeMode themeMode;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool continuousWedgeMode;
  final String? lastEventId;
  final bool debugUseMockMemberAdmin;

  String get detEventBaseUrl => AppEnv.detEventUrlForPreset(
        detEventPreset,
        customUrl: detEventCustomUrl,
      );

  String get ilcklAdminBaseUrl => AppEnv.ilcklAdminUrlForPreset(
        ilcklPreset,
        customUrl: ilcklCustomUrl,
      );

  bool get effectiveMockMemberAdmin => kDebugMode && debugUseMockMemberAdmin;

  Locale? get locale => localeCode == null ? null : Locale(localeCode!);

  AppSettings copyWith({
    EnvironmentPreset? detEventPreset,
    String? detEventCustomUrl,
    String? clerkPublishableKey,
    EventAuthMode? Function()? detEventAuthMode,
    EnvironmentPreset? ilcklPreset,
    String? ilcklCustomUrl,
    String? Function()? localeCode,
    ThemeMode? themeMode,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? continuousWedgeMode,
    String? Function()? lastEventId,
    bool? debugUseMockMemberAdmin,
  }) {
    return AppSettings(
      detEventPreset: detEventPreset ?? this.detEventPreset,
      detEventCustomUrl: detEventCustomUrl ?? this.detEventCustomUrl,
      clerkPublishableKey: clerkPublishableKey ?? this.clerkPublishableKey,
      detEventAuthMode:
          detEventAuthMode != null ? detEventAuthMode() : this.detEventAuthMode,
      ilcklPreset: ilcklPreset ?? this.ilcklPreset,
      ilcklCustomUrl: ilcklCustomUrl ?? this.ilcklCustomUrl,
      localeCode: localeCode != null ? localeCode() : this.localeCode,
      themeMode: themeMode ?? this.themeMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      continuousWedgeMode: continuousWedgeMode ?? this.continuousWedgeMode,
      lastEventId: lastEventId != null ? lastEventId() : this.lastEventId,
      debugUseMockMemberAdmin:
          debugUseMockMemberAdmin ?? this.debugUseMockMemberAdmin,
    );
  }
}

class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  static const _kDetPreset = 'det_event_preset';
  static const _kDetCustomUrl = 'det_event_custom_url';
  static const _kClerkPublishableKey = 'clerk_publishable_key';
  static const _kDetAuthMode = 'det_event_auth_mode';
  static const _kIlcklPreset = 'ilckl_preset';
  static const _kIlcklCustomUrl = 'ilckl_custom_url';
  static const _kLocaleCode = 'locale_code';
  static const _kThemeMode = 'theme_mode';
  static const _kSound = 'sound_enabled';
  static const _kHaptics = 'haptics_enabled';
  static const _kWedge = 'continuous_wedge_mode';
  static const _kLastEventId = 'last_event_id';
  static const _kDebugMockMemberAdmin = 'debug_mock_member_admin';

  AppSettings load() {
    var clerkKey = _prefs.getString(_kClerkPublishableKey) ??
        AppEnv.clerkDefaultPublishableKey;
    if (clerkKey == AppEnv.legacyDevClerkPublishableKey) {
      clerkKey = AppEnv.clerkDefaultPublishableKey;
      // Persist migration asynchronously for devices upgrading from <= v1.1.0.
      _prefs.setString(_kClerkPublishableKey, clerkKey);
    }

    return AppSettings(
      detEventPreset: _parsePreset(_prefs.getString(_kDetPreset)),
      detEventCustomUrl:
          _prefs.getString(_kDetCustomUrl) ?? AppEnv.detEventDefaultProd,
      clerkPublishableKey: clerkKey,
      detEventAuthMode: _parseAuthMode(_prefs.getString(_kDetAuthMode)),
      ilcklPreset: _parsePreset(_prefs.getString(_kIlcklPreset)),
      ilcklCustomUrl:
          _prefs.getString(_kIlcklCustomUrl) ?? AppEnv.ilcklAdminDefaultProd,
      localeCode: _prefs.getString(_kLocaleCode),
      themeMode: _parseThemeMode(_prefs.getString(_kThemeMode)),
      soundEnabled: _prefs.getBool(_kSound) ?? true,
      hapticsEnabled: _prefs.getBool(_kHaptics) ?? true,
      continuousWedgeMode: _prefs.getBool(_kWedge) ?? false,
      lastEventId: _prefs.getString(_kLastEventId),
      debugUseMockMemberAdmin:
          kDebugMode ? (_prefs.getBool(_kDebugMockMemberAdmin) ?? false) : false,
    );
  }

  Future<void> save(AppSettings settings) async {
    await Future.wait([
      _prefs.setString(_kDetPreset, settings.detEventPreset.name),
      _prefs.setString(_kDetCustomUrl, settings.detEventCustomUrl),
      _prefs.setString(_kClerkPublishableKey, settings.clerkPublishableKey),
      if (settings.detEventAuthMode == null)
        _prefs.remove(_kDetAuthMode)
      else
        _prefs.setString(_kDetAuthMode, settings.detEventAuthMode!.name),
      _prefs.setString(_kIlcklPreset, settings.ilcklPreset.name),
      _prefs.setString(_kIlcklCustomUrl, settings.ilcklCustomUrl),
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
      _prefs.setBool(
        _kDebugMockMemberAdmin,
        kDebugMode ? settings.debugUseMockMemberAdmin : false,
      ),
    ]);
  }

  EnvironmentPreset _parsePreset(String? raw) {
    for (final value in EnvironmentPreset.values) {
      if (value.name == raw) return value;
    }
    return EnvironmentPreset.production;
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
