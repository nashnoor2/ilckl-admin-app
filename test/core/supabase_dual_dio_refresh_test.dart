import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/network/dio_clients.dart';
import 'package:ilckl_admin_app/core/network/supabase_token_refresher.dart';
import 'package:ilckl_admin_app/core/storage/secure_token_store.dart';
import 'package:ilckl_admin_app/features/setup/domain/event_auth_provider.dart';

import '../helpers/fake_http_adapter.dart';

class _InMemoryTokenStore extends SecureTokenStore {
  String? accessToken = 'expired-supa-jwt';
  String? refreshToken = 'valid-refresh';
  String? userId = 'uuid-123';
  String? email = 'admin@ilckl.org.my';

  @override
  Future<StoredIlcklTokens> readIlcklTokens() async => StoredIlcklTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
        userId: userId,
        email: email,
      );

  @override
  Future<void> writeIlcklTokens({
    required String accessToken,
    required String refreshToken,
    required int expiresInSeconds,
    String? userId,
    String? email,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
    if (userId != null) this.userId = userId;
    if (email != null) this.email = email;
  }

  @override
  Future<void> clearIlcklTokens() async {
    accessToken = null;
    refreshToken = null;
    userId = null;
    email = null;
  }
}

void main() {
  test(
      'concurrent 401s across BOTH ilcklAdminDio and detEventDio issue only ONE /auth/refresh',
      () async {
    final store = _InMemoryTokenStore();
    var refreshCalls = 0;
    var expiredCount = 0;

    final refreshAdapter = FakeHttpClientAdapter((options) async {
      refreshCalls++;
      await Future<void>.delayed(const Duration(milliseconds: 25));
      return FakeHttpClientAdapter.jsonResponse({
        'access_token': 'fresh-supa-jwt',
        'refresh_token': 'fresh-refresh',
        'expires_in': 3600,
      });
    });

    final refresher = SupabaseTokenRefresher(
      ilcklAdminBaseUrl: 'https://admin.ilckl.org.my/api/v1',
      tokenStore: store,
      onSessionExpired: () => expiredCount++,
      httpClientAdapter: refreshAdapter,
    );

    final sharedAdapter = FakeHttpClientAdapter((options) async {
      if (options.headers['Authorization'] == 'Bearer fresh-supa-jwt') {
        return FakeHttpClientAdapter.jsonResponse({'ok': true});
      }
      return FakeHttpClientAdapter.jsonResponse(
        {'message': 'JWT expired'},
        statusCode: 401,
      );
    });

    final ilcklDio = createIlcklAdminDio(
      baseUrl: 'https://admin.ilckl.org.my/api/v1',
      tokenStore: store,
      supabaseRefresher: refresher,
      httpClientAdapter: sharedAdapter,
    );

    final detDio = createDetEventDio(
      baseUrl: 'https://events.ilckl.org.my/api/v1',
      authModeProvider: () async => EventAuthMode.supabaseJwt,
      tokenProvider: (_) async => store.accessToken,
      supabaseRefresher: refresher,
      httpClientAdapter: sharedAdapter,
    );

    final results = await Future.wait([
      ilcklDio.get<Map<String, dynamic>>('/me'),
      detDio.get<Map<String, dynamic>>('/me'),
      detDio.get<Map<String, dynamic>>('/me/tickets'),
    ]);

    expect(refreshCalls, 1);
    expect(expiredCount, 0);
    expect(store.accessToken, 'fresh-supa-jwt');
    expect(store.userId, 'uuid-123');
    for (final res in results) {
      expect(res.data?['ok'], isTrue);
    }
  });

  test('detEventDio in clerkJwt mode never refreshes Supabase tokens on 401',
      () async {
    final store = _InMemoryTokenStore();
    var refreshCalls = 0;

    final refresher = SupabaseTokenRefresher(
      ilcklAdminBaseUrl: 'https://admin.ilckl.org.my/api/v1',
      tokenStore: store,
      onSessionExpired: () {},
      httpClientAdapter: FakeHttpClientAdapter((_) async {
        refreshCalls++;
        return FakeHttpClientAdapter.jsonResponse({});
      }),
    );

    String? seenAuth;
    final detDio = createDetEventDio(
      baseUrl: 'https://events.ilckl.org.my/api/v1',
      authModeProvider: () async => EventAuthMode.clerkJwt,
      tokenProvider: (_) async => 'clerk-session-jwt',
      supabaseRefresher: refresher,
      httpClientAdapter: FakeHttpClientAdapter((opts) async {
        seenAuth = opts.headers['Authorization']?.toString();
        return FakeHttpClientAdapter.jsonResponse(
          {'message': 'Invalid Clerk JWT'},
          statusCode: 401,
        );
      }),
    );

    await expectLater(detDio.get<Map<String, dynamic>>('/me'), throwsA(anything));
    expect(seenAuth, 'Bearer clerk-session-jwt');
    expect(refreshCalls, 0);
  });

  test('403 from detEventDio never triggers Supabase refresh or logout',
      () async {
    final store = _InMemoryTokenStore();
    var refreshCalls = 0;
    var expiredCount = 0;

    final refresher = SupabaseTokenRefresher(
      ilcklAdminBaseUrl: 'https://admin.ilckl.org.my/api/v1',
      tokenStore: store,
      onSessionExpired: () => expiredCount++,
      httpClientAdapter: FakeHttpClientAdapter((_) async {
        refreshCalls++;
        return FakeHttpClientAdapter.jsonResponse({});
      }),
    );

    final detDio = createDetEventDio(
      baseUrl: 'https://events.ilckl.org.my/api/v1',
      authModeProvider: () async => EventAuthMode.supabaseJwt,
      tokenProvider: (_) async => store.accessToken,
      supabaseRefresher: refresher,
      httpClientAdapter: FakeHttpClientAdapter((_) async {
        return FakeHttpClientAdapter.jsonResponse(
          {'message': 'Email confirmation required.'},
          statusCode: 403,
        );
      }),
    );

    await expectLater(
      detDio.get<Map<String, dynamic>>('/events/ev-1/registrations'),
      throwsA(anything),
    );
    expect(refreshCalls, 0);
    expect(expiredCount, 0);
    expect(store.accessToken, 'expired-supa-jwt');
  });
}
