import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/setup/data/clerk_event_auth_service.dart';
import '../../features/setup/domain/det_event_user.dart';
import '../../features/setup/domain/event_auth_provider.dart';
import '../config/app_env.dart';
import '../feedback/scan_feedback_service.dart';
import '../network/api_exception.dart';
import '../network/dio_clients.dart';
import '../network/supabase_token_refresher.dart';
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

  Future<void> setClerkPublishableKey(String key) async {
    await _update(state.copyWith(clerkPublishableKey: key.trim()));
  }

  Future<void> setDetEventAuthMode(EventAuthMode? mode) async {
    await _update(state.copyWith(detEventAuthMode: () => mode));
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

/// Emits incremented version whenever the shared Supabase session expires.
final ilcklSessionExpiredSignalProvider =
    NotifierProvider<SessionExpiredSignalNotifier, int>(
  SessionExpiredSignalNotifier.new,
);

class SessionExpiredSignalNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void notifyExpired() => state = state + 1;
}

final clerkEventAuthServiceProvider = Provider<ClerkEventAuthService>((ref) {
  final service = ClerkEventAuthService.createDefault();
  ref.onDispose(service.dispose);
  return service;
});

/// Shared single-flight refresher used by BOTH `ilcklAdminDio` and `detEventDio`.
final supabaseTokenRefresherProvider = Provider<SupabaseTokenRefresher>((ref) {
  final ilcklBaseUrl = ref.watch(
    appSettingsProvider.select((s) => s.ilcklAdminBaseUrl),
  );
  final store = ref.watch(secureTokenStoreProvider);
  final refresher = SupabaseTokenRefresher(
    ilcklAdminBaseUrl: ilcklBaseUrl,
    tokenStore: store,
    onSessionExpired: () {
      ref.read(ilcklSessionExpiredSignalProvider.notifier).notifyExpired();
    },
  );
  ref.onDispose(refresher.dispose);
  return refresher;
});

final ilcklAdminDioProvider = Provider<Dio>((ref) {
  final baseUrl = ref.watch(
    appSettingsProvider.select((s) => s.ilcklAdminBaseUrl),
  );
  final store = ref.watch(secureTokenStoreProvider);
  final refresher = ref.watch(supabaseTokenRefresherProvider);
  final dio = createIlcklAdminDio(
    baseUrl: baseUrl,
    tokenStore: store,
    supabaseRefresher: refresher,
  );
  ref.onDispose(dio.close);
  return dio;
});

final detEventDioProvider = Provider<Dio>((ref) {
  final baseUrl = ref.watch(
    appSettingsProvider.select((s) => s.detEventBaseUrl),
  );
  final publishableKey = ref.watch(
    appSettingsProvider.select((s) => s.clerkPublishableKey),
  );
  final activeMode = ref.watch(
    appSettingsProvider.select((s) => s.detEventAuthMode),
  );
  final store = ref.watch(secureTokenStoreProvider);
  final clerkService = ref.watch(clerkEventAuthServiceProvider);
  final refresher = ref.watch(supabaseTokenRefresherProvider);

  final dio = createDetEventDio(
    baseUrl: baseUrl,
    authModeProvider: () async => activeMode,
    tokenProvider: (mode) async {
      switch (mode) {
        case EventAuthMode.supabaseJwt:
          final tokens = await store.readIlcklTokens();
          return tokens.accessToken;
        case EventAuthMode.clerkJwt:
          if (!AppEnv.isValidClerkPublishableKey(publishableKey)) return null;
          return clerkService.getSessionJwt(publishableKey);
      }
    },
    supabaseRefresher: refresher,
  );
  ref.onDispose(dio.close);
  return dio;
});

enum EventAccessIssue {
  none,
  notConfigured,
  roleRequired,
  emailUnconfirmed,
  verificationFailed,
}

class DetEventSessionState {
  const DetEventSessionState({
    this.mode,
    this.user,
    this.supabaseUserId,
    this.email,
    this.issue = EventAccessIssue.notConfigured,
    this.issueMessage,
  });

  final EventAuthMode? mode;
  final DetEventUser? user;
  final String? supabaseUserId;
  final String? email;
  final EventAccessIssue issue;
  final String? issueMessage;

  bool get isConfigured => mode != null;

  bool get hasStaffOrAdminAccess =>
      mode != null &&
      issue == EventAccessIssue.none &&
      (user?.isStaffOrAdmin ?? false);

  bool get canViewAdminTabs =>
      mode != null && issue == EventAccessIssue.none && (user?.isAdmin ?? false);

  bool get isBlocked => isConfigured && !hasStaffOrAdminAccess;

  String? get ticketCacheOwnerKey {
    final m = mode;
    if (m == null) return null;
    final id = user?.userId ?? supabaseUserId ?? email ?? 'unknown';
    return '${m.name}_$id';
  }
}

final detEventSessionProvider =
    AsyncNotifierProvider<DetEventSessionController, DetEventSessionState>(
  DetEventSessionController.new,
);

class DetEventSessionController extends AsyncNotifier<DetEventSessionState> {
  @override
  Future<DetEventSessionState> build() async {
    ref.listen<int>(ilcklSessionExpiredSignalProvider, (prev, next) {
      if (prev != null && next > prev) {
        if (ref.read(appSettingsProvider).detEventAuthMode ==
            EventAuthMode.supabaseJwt) {
          ref.read(appSettingsProvider.notifier).setDetEventAuthMode(null);
          state = const AsyncData(
            DetEventSessionState(issue: EventAccessIssue.notConfigured),
          );
        }
      }
    });

    final mode = ref.watch(
      appSettingsProvider.select((s) => s.detEventAuthMode),
    );
    return _resolveForMode(mode);
  }

  Future<DetEventSessionState> _resolveForMode(EventAuthMode? mode) async {
    final store = ref.read(secureTokenStoreProvider);
    final clerkService = ref.read(clerkEventAuthServiceProvider);
    final settings = ref.read(appSettingsProvider);

    if (mode == null) {
      // Upgrade fallback: detect existing persisted Supabase or Clerk session.
      final tokens = await store.readIlcklTokens();
      if (tokens.hasAccessToken) {
        await ref
            .read(appSettingsProvider.notifier)
            .setDetEventAuthMode(EventAuthMode.supabaseJwt);
        return _resolveSupabase();
      }
      if (AppEnv.isValidClerkPublishableKey(settings.clerkPublishableKey) &&
          await clerkService.hasPersistedClient()) {
        await ref
            .read(appSettingsProvider.notifier)
            .setDetEventAuthMode(EventAuthMode.clerkJwt);
        return _resolveClerk();
      }
      return const DetEventSessionState(issue: EventAccessIssue.notConfigured);
    }

    return switch (mode) {
      EventAuthMode.supabaseJwt => _resolveSupabase(),
      EventAuthMode.clerkJwt => _resolveClerk(),
    };
  }

  Future<DetEventSessionState> _resolveSupabase() async {
    final store = ref.read(secureTokenStoreProvider);
    final tokens = await store.readIlcklTokens();
    if (!tokens.hasAccessToken) {
      return const DetEventSessionState(issue: EventAccessIssue.notConfigured);
    }
    return _fetchMe(
      mode: EventAuthMode.supabaseJwt,
      supabaseUserId: tokens.resolvedUserId,
      fallbackEmail: tokens.resolvedEmail,
    );
  }

  Future<DetEventSessionState> _resolveClerk() async {
    final publishableKey = ref.read(appSettingsProvider).clerkPublishableKey;
    final clerkService = ref.read(clerkEventAuthServiceProvider);
    if (!AppEnv.isValidClerkPublishableKey(publishableKey) ||
        !await clerkService.hasPersistedClient()) {
      return const DetEventSessionState(issue: EventAccessIssue.notConfigured);
    }
    try {
      final snapshot = await clerkService.currentSnapshot(publishableKey);
      if (!snapshot.isSignedIn) {
        return const DetEventSessionState(issue: EventAccessIssue.notConfigured);
      }
      return _fetchMe(
        mode: EventAuthMode.clerkJwt,
        supabaseUserId: null,
        fallbackEmail: snapshot.email,
      );
    } catch (e) {
      return DetEventSessionState(
        mode: EventAuthMode.clerkJwt,
        issue: EventAccessIssue.verificationFailed,
        issueMessage: e.toString(),
      );
    }
  }

  Future<DetEventSessionState> _fetchMe({
    required EventAuthMode mode,
    required String? supabaseUserId,
    required String? fallbackEmail,
  }) async {
    final baseUrl = ref.read(appSettingsProvider).detEventBaseUrl;
    final store = ref.read(secureTokenStoreProvider);
    final clerkService = ref.read(clerkEventAuthServiceProvider);
    final publishableKey = ref.read(appSettingsProvider).clerkPublishableKey;
    final refresher = ref.read(supabaseTokenRefresherProvider);

    final dio = createDetEventDio(
      baseUrl: baseUrl,
      authModeProvider: () async => mode,
      tokenProvider: (m) async {
        switch (m) {
          case EventAuthMode.supabaseJwt:
            return (await store.readIlcklTokens()).accessToken;
          case EventAuthMode.clerkJwt:
            return clerkService.getSessionJwt(publishableKey);
        }
      },
      supabaseRefresher: refresher,
    );

    try {
      final response = await dio.get<Map<String, dynamic>>('/me');
      final parsed = DetEventUser.fromJson(response.data ?? const {});
      final resolvedSupaId = parsed.supabaseUserId ?? supabaseUserId;
      final resolvedEmail =
          (parsed.email ?? '').isNotEmpty ? parsed.email : fallbackEmail;

      if (!parsed.isStaffOrAdmin) {
        return DetEventSessionState(
          mode: mode,
          user: parsed,
          supabaseUserId: resolvedSupaId,
          email: resolvedEmail,
          issue: EventAccessIssue.roleRequired,
        );
      }

      return DetEventSessionState(
        mode: mode,
        user: parsed,
        supabaseUserId: resolvedSupaId,
        email: resolvedEmail,
        issue: EventAccessIssue.none,
      );
    } on DioException catch (e) {
      final apiErr = ApiException.fromDioException(e);
      if (apiErr is ForbiddenException) {
        final lowerMsg = apiErr.message.toLowerCase();
        final isUnconfirmed = lowerMsg.contains('confirm') ||
            lowerMsg.contains('verif') && lowerMsg.contains('email');
        return DetEventSessionState(
          mode: mode,
          supabaseUserId: supabaseUserId,
          email: fallbackEmail,
          issue: isUnconfirmed
              ? EventAccessIssue.emailUnconfirmed
              : EventAccessIssue.roleRequired,
          issueMessage: apiErr.message,
        );
      }
      if (apiErr is UnauthorizedException) {
        return DetEventSessionState(
          mode: mode,
          supabaseUserId: supabaseUserId,
          email: fallbackEmail,
          issue: EventAccessIssue.verificationFailed,
          issueMessage: apiErr.message,
        );
      }
      return DetEventSessionState(
        mode: mode,
        supabaseUserId: supabaseUserId,
        email: fallbackEmail,
        issue: EventAccessIssue.verificationFailed,
        issueMessage: apiErr.message,
      );
    } finally {
      dio.close();
    }
  }

  Future<DetEventSessionState> activateSupabaseSession({
    String? userId,
    String? email,
  }) async {
    final prevMode = ref.read(appSettingsProvider).detEventAuthMode;
    if (prevMode != EventAuthMode.supabaseJwt) {
      await ref
          .read(appSettingsProvider.notifier)
          .setDetEventAuthMode(EventAuthMode.supabaseJwt);
      return future;
    }
    final next = await _fetchMe(
      mode: EventAuthMode.supabaseJwt,
      supabaseUserId: userId,
      fallbackEmail: email,
    );
    state = AsyncData(next);
    return next;
  }

  Future<DetEventSessionState> activateClerkSession() async {
    final prevMode = ref.read(appSettingsProvider).detEventAuthMode;
    if (prevMode != EventAuthMode.clerkJwt) {
      await ref
          .read(appSettingsProvider.notifier)
          .setDetEventAuthMode(EventAuthMode.clerkJwt);
      return future;
    }
    final next = await _resolveClerk();
    state = AsyncData(next);
    return next;
  }

  /// Re-calls `GET /api/v1/me` — used after role updates / 60s server cache TTL
  /// or when a protected endpoint returns an unexpected `403` (demotion).
  Future<DetEventSessionState> recheckAccess() async {
    final mode = ref.read(appSettingsProvider).detEventAuthMode;
    final next = await _resolveForMode(mode);
    state = AsyncData(next);
    return next;
  }

  Future<void> signOutClerk() async {
    final previousKey = state.value?.ticketCacheOwnerKey;
    final publishableKey = ref.read(appSettingsProvider).clerkPublishableKey;
    await ref.read(clerkEventAuthServiceProvider).signOut(publishableKey);
    if (previousKey != null) {
      await ref.read(jsonCacheStoreProvider).clearAll();
    }
    if (ref.read(appSettingsProvider).detEventAuthMode ==
        EventAuthMode.clerkJwt) {
      await ref.read(appSettingsProvider.notifier).setDetEventAuthMode(null);
      state = const AsyncData(
        DetEventSessionState(issue: EventAccessIssue.notConfigured),
      );
    }
  }

  Future<void> onSupabaseSignedOut() async {
    await ref.read(jsonCacheStoreProvider).clearAll();
    if (ref.read(appSettingsProvider).detEventAuthMode ==
        EventAuthMode.supabaseJwt) {
      await ref.read(appSettingsProvider.notifier).setDetEventAuthMode(null);
      state = const AsyncData(
        DetEventSessionState(issue: EventAccessIssue.notConfigured),
      );
    }
  }
}
