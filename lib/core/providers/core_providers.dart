import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_env.dart';
import '../feedback/scan_feedback_service.dart';
import '../network/dio_clients.dart';
import '../storage/app_preferences.dart';
import '../storage/json_cache_store.dart';
import '../storage/secure_token_store.dart';

final appPreferencesProvider = Provider<AppPreferences>((ref) {
  throw UnimplementedError('Override appPreferencesProvider in main()');
});

final secureTokenStoreProvider = Provider<SecureTokenStore>((ref) {
  return SecureTokenStore();
});

final jsonCacheStoreProvider = Provider<JsonCacheStore>((ref) {
  return JsonCacheStore();
});

final scanFeedbackServiceProvider = Provider<ScanFeedbackService>((ref) {
  final service = ScanFeedbackService();
  ref.onDispose(service.dispose);
  return service;
});

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    return ref.read(appPreferencesProvider).load();
  }

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(appPreferencesProvider).save(next);
  }

  Future<void> setDetEventEndpoint({
    required EnvironmentPreset preset,
    String? customUrl,
  }) async {
    final normalized = customUrl == null
        ? state.detEventCustomUrl
        : AppEnv.normalizeApiBaseUrl(customUrl);
    await _update(
      state.copyWith(
        detEventPreset: preset,
        detEventCustomUrl: normalized,
      ),
    );
  }

  Future<void> setIlcklEndpoint({
    required EnvironmentPreset preset,
    String? customUrl,
  }) async {
    final normalized = customUrl == null
        ? state.ilcklCustomUrl
        : AppEnv.normalizeApiBaseUrl(customUrl);
    await _update(
      state.copyWith(
        ilcklPreset: preset,
        ilcklCustomUrl: normalized,
      ),
    );
  }

  Future<void> setLocaleCode(String? code) =>
      _update(state.copyWith(localeCode: () => code));

  Future<void> setThemeMode(ThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  Future<void> setSoundEnabled(bool enabled) =>
      _update(state.copyWith(soundEnabled: enabled));

  Future<void> setHapticsEnabled(bool enabled) =>
      _update(state.copyWith(hapticsEnabled: enabled));

  Future<void> setContinuousWedgeMode(bool enabled) =>
      _update(state.copyWith(continuousWedgeMode: enabled));

  Future<void> setLastEventId(String? id) =>
      _update(state.copyWith(lastEventId: () => id));

  Future<void> setDebugUseMockMemberAdmin(bool enabled) =>
      _update(state.copyWith(debugUseMockMemberAdmin: enabled));
}

/// Emits incremented version whenever an ILCKL session expires during refresh.
final ilcklSessionExpiredSignalProvider =
    NotifierProvider<SessionExpiredSignalNotifier, int>(
  SessionExpiredSignalNotifier.new,
);

class SessionExpiredSignalNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void notifyExpired() => state = state + 1;
}

final detEventTokenProvider =
    AsyncNotifierProvider<DetEventTokenNotifier, String?>(
  DetEventTokenNotifier.new,
);

class DetEventTokenNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() {
    return ref.read(secureTokenStoreProvider).readDetEventToken();
  }

  Future<void> saveToken(String token) async {
    final trimmed = token.trim();
    await ref.read(secureTokenStoreProvider).writeDetEventToken(trimmed);
    state = AsyncData(trimmed);
  }

  Future<void> clearToken() async {
    await ref.read(secureTokenStoreProvider).clearDetEventToken();
    state = const AsyncData(null);
  }
}

final detEventDioProvider = Provider<Dio>((ref) {
  final baseUrl = ref.watch(
    appSettingsProvider.select((s) => s.detEventBaseUrl),
  );
  final store = ref.watch(secureTokenStoreProvider);
  final dio = createDetEventDio(
    baseUrl: baseUrl,
    tokenProvider: store.readDetEventToken,
  );
  ref.onDispose(dio.close);
  return dio;
});

final ilcklAdminDioProvider = Provider<Dio>((ref) {
  final baseUrl = ref.watch(
    appSettingsProvider.select((s) => s.ilcklAdminBaseUrl),
  );
  final store = ref.watch(secureTokenStoreProvider);
  final dio = createIlcklAdminDio(
    baseUrl: baseUrl,
    tokenStore: store,
    onSessionExpired: () {
      ref.read(ilcklSessionExpiredSignalProvider.notifier).notifyExpired();
    },
  );
  ref.onDispose(dio.close);
  return dio;
});
