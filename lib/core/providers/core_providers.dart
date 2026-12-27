import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/setup/data/clerk_event_auth_service.dart';
import '../../features/setup/data/supabase_auth_service.dart';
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
  AppSettings build() => ref.read(appPreferencesProvider).load();

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(appPreferencesProvider).save(next);
  }

  Future<void> setAuthMode(EventAuthMode? mode) =>
      _update(state.copyWith(authMode: () => mode));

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
}

final sessionExpiredSignalProvider =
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

final supabaseAuthServiceProvider = Provider<SupabaseAuthService>((ref) {
  final service =
      SupabaseAuthService(tokenStore: ref.watch(secureTokenStoreProvider));
  ref.onDispose(service.dispose);
  return service;
});

final supabaseTokenRefresherProvider = Provider<SupabaseTokenRefresher>((ref) {
  final refresher = SupabaseTokenRefresher(
    authBaseUrl: AppEnv.ilcklAuthBaseUrl,
    tokenStore: ref.watch(secureTokenStoreProvider),
    onSessionExpired: () {
      ref.read(sessionExpiredSignalProvider.notifier).notifyExpired();
    },
  );
  ref.onDispose(refresher.dispose);
  return refresher;
});

final detEventDioProvider = Provider<Dio>((ref) {
  final activeMode = ref.watch(appSettingsProvider.select((s) => s.authMode));
  final store = ref.watch(secureTokenStoreProvider);
  final clerkService = ref.watch(clerkEventAuthServiceProvider);
  final refresher = ref.watch(supabaseTokenRefresherProvider);

  final dio = createDetEventDio(
    baseUrl: AppEnv.detEventBaseUrl,
    authModeProvider: () async => activeMode,
    tokenProvider: (mode) async {
      switch (mode) {
        case EventAuthMode.supabaseJwt:
          return (await store.readSupabaseTokens()).accessToken;
        case EventAuthMode.clerkJwt:
          return clerkService.getSessionJwt(AppEnv.clerkPublishableKey);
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
    this.email,
    this.issue = EventAccessIssue.notConfigured,
    this.issueMessage,
  });

  final EventAuthMode? mode;
  final DetEventUser? user;
  final String? email;
  final EventAccessIssue issue;
  final String? issueMessage;

  bool get isConfigured => mode != null;

  bool get hasAccess =>
      mode != null &&
      issue == EventAccessIssue.none &&
      (user?.isStaffOrAdmin ?? false);
}

final detEventSessionProvider =
    AsyncNotifierProvider<DetEventSessionController, DetEventSessionState>(
  DetEventSessionController.new,
);

class DetEventSessionController extends AsyncNotifier<DetEventSessionState> {
  @override
  Future<DetEventSessionState> build() async {
    ref.listen<int>(sessionExpiredSignalProvider, (prev, next) {
      if (prev != null && next > prev) {
        if (ref.read(appSettingsProvider).authMode ==
            EventAuthMode.supabaseJwt) {
          ref.read(appSettingsProvider.notifier).setAuthMode(null);
          state = const AsyncData(
            DetEventSessionState(issue: EventAccessIssue.notConfigured),
          );
        }
      }
    });

    final mode = ref.watch(appSettingsProvider.select((s) => s.authMode));
    return _resolveForMode(mode);
  }

  Future<DetEventSessionState> _resolveForMode(EventAuthMode? mode) async {
    if (mode == null) {
      final store = ref.read(secureTokenStoreProvider);
      final clerkService = ref.read(clerkEventAuthServiceProvider);
      final tokens = await store.readSupabaseTokens();
      if (tokens.hasAccessToken) {
        await ref
            .read(appSettingsProvider.notifier)
            .setAuthMode(EventAuthMode.supabaseJwt);
        return _resolveSupabase();
      }
      if (await clerkService.hasPersistedClient()) {
        await ref
            .read(appSettingsProvider.notifier)
            .setAuthMode(EventAuthMode.clerkJwt);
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
    final tokens = await ref.read(secureTokenStoreProvider).readSupabaseTokens();
    if (!tokens.hasAccessToken) {
      return const DetEventSessionState(issue: EventAccessIssue.notConfigured);
    }
    return _fetchMe(
      mode: EventAuthMode.supabaseJwt,
      fallbackEmail: tokens.email,
    );
  }

  Future<DetEventSessionState> _resolveClerk() async {
    final clerkService = ref.read(clerkEventAuthServiceProvider);
    if (!await clerkService.hasPersistedClient()) {
      return const DetEventSessionState(issue: EventAccessIssue.notConfigured);
    }
    try {
      final snapshot =
          await clerkService.currentSnapshot(AppEnv.clerkPublishableKey);
      if (!snapshot.isSignedIn) {
        return const DetEventSessionState(issue: EventAccessIssue.notConfigured);
      }
      return _fetchMe(
        mode: EventAuthMode.clerkJwt,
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
    required String? fallbackEmail,
  }) async {
    final store = ref.read(secureTokenStoreProvider);
    final clerkService = ref.read(clerkEventAuthServiceProvider);
    final refresher = ref.read(supabaseTokenRefresherProvider);

    final dio = createDetEventDio(
      baseUrl: AppEnv.detEventBaseUrl,
      authModeProvider: () async => mode,
      tokenProvider: (m) async {
        switch (m) {
          case EventAuthMode.supabaseJwt:
            return (await store.readSupabaseTokens()).accessToken;
          case EventAuthMode.clerkJwt:
            return clerkService.getSessionJwt(AppEnv.clerkPublishableKey);
        }
      },
      supabaseRefresher: refresher,
    );

    try {
      final response = await dio.get<Map<String, dynamic>>('/me');
      final parsed = DetEventUser.fromJson(response.data ?? const {});
      final resolvedEmail =
          (parsed.email ?? '').isNotEmpty ? parsed.email : fallbackEmail;

      if (!parsed.isStaffOrAdmin) {
        return DetEventSessionState(
          mode: mode,
          user: parsed,
          email: resolvedEmail,
          issue: EventAccessIssue.roleRequired,
        );
      }

      return DetEventSessionState(
        mode: mode,
        user: parsed,
        email: resolvedEmail,
        issue: EventAccessIssue.none,
      );
    } on DioException catch (e) {
      final apiErr = ApiException.fromDioException(e);
      if (apiErr is ForbiddenException) {
        final lowerMsg = apiErr.message.toLowerCase();
        final isUnconfirmed = lowerMsg.contains('confirm') ||
            (lowerMsg.contains('verif') && lowerMsg.contains('email'));
        return DetEventSessionState(
          mode: mode,
          email: fallbackEmail,
          issue: isUnconfirmed
              ? EventAccessIssue.emailUnconfirmed
              : EventAccessIssue.roleRequired,
          issueMessage: apiErr.message,
        );
      }
      return DetEventSessionState(
        mode: mode,
        email: fallbackEmail,
        issue: EventAccessIssue.verificationFailed,
        issueMessage: apiErr.message,
      );
    } finally {
      dio.close();
    }
  }

  Future<DetEventSessionState> activateSupabaseSession() async {
    final prevMode = ref.read(appSettingsProvider).authMode;
    if (prevMode != EventAuthMode.supabaseJwt) {
      await ref
          .read(appSettingsProvider.notifier)
          .setAuthMode(EventAuthMode.supabaseJwt);
      return future;
    }
    final next = await _resolveSupabase();
    state = AsyncData(next);
    return next;
  }

  Future<DetEventSessionState> activateClerkSession() async {
    final prevMode = ref.read(appSettingsProvider).authMode;
    if (prevMode != EventAuthMode.clerkJwt) {
      await ref
          .read(appSettingsProvider.notifier)
          .setAuthMode(EventAuthMode.clerkJwt);
      return future;
    }
    final next = await _resolveClerk();
    state = AsyncData(next);
    return next;
  }

  Future<DetEventSessionState> recheckAccess() async {
    final mode = ref.read(appSettingsProvider).authMode;
    final next = await _resolveForMode(mode);
    state = AsyncData(next);
    return next;
  }

  Future<void> signOut() async {
    final mode = ref.read(appSettingsProvider).authMode;
    await ref.read(jsonCacheStoreProvider).clearAll();
    if (mode == EventAuthMode.clerkJwt) {
      await ref
          .read(clerkEventAuthServiceProvider)
          .signOut(AppEnv.clerkPublishableKey);
    } else if (mode == EventAuthMode.supabaseJwt) {
      await ref.read(supabaseAuthServiceProvider).logout();
    }
    await ref.read(appSettingsProvider.notifier).setAuthMode(null);
    state = const AsyncData(
      DetEventSessionState(issue: EventAccessIssue.notConfigured),
    );
  }
}
