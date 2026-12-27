import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/network/dio_clients.dart';
import 'package:ilckl_admin_app/core/network/supabase_token_refresher.dart';
import 'package:ilckl_admin_app/core/storage/secure_token_store.dart';
import 'package:ilckl_admin_app/features/setup/domain/event_auth_provider.dart';

import '../helpers/fake_http_adapter.dart';

class _InMemoryTokenStore extends SecureTokenStore {
  String? accessToken = 'expired-access';
  String? refreshToken = 'valid-refresh';

  @override
  Future<StoredIlcklTokens> readIlcklTokens() async => StoredIlcklTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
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
  }

  @override
  Future<void> clearIlcklTokens() async {
    accessToken = null;
    refreshToken = null;
  }
}

void main() {
  test('single-flight refresh issues only ONE /auth/refresh for 3 concurrent 401s',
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
        await Future<void>.delayed(const Duration(milliseconds: 25));
        return FakeHttpClientAdapter.jsonResponse({
          'access_token': 'fresh-access',
          'refresh_token': 'fresh-refresh',
          'token_type': 'bearer',
          'expires_in': 3600,
        });
      }),
    );

    final ilcklDio = createIlcklAdminDio(
      baseUrl: 'https://admin.ilckl.org.my/api/v1',
      tokenStore: store,
      supabaseRefresher: refresher,
      httpClientAdapter: FakeHttpClientAdapter((options) async {
        if (options.headers['Authorization'] == 'Bearer fresh-access') {
          return FakeHttpClientAdapter.jsonResponse({'ok': true});
        }
        return FakeHttpClientAdapter.jsonResponse(
          {'message': 'Token expired'},
          statusCode: 401,
        );
      }),
    );

    final results = await Future.wait([
      ilcklDio.get<Map<String, dynamic>>('/me'),
      ilcklDio.get<Map<String, dynamic>>('/me/card'),
      ilcklDio.get<Map<String, dynamic>>('/me'),
    ]);

    expect(refreshCalls, 1);
    expect(expiredCount, 0);
    expect(store.accessToken, 'fresh-access');
    expect(store.refreshToken, 'fresh-refresh');
    for (final res in results) {
      expect(res.data?['ok'], isTrue);
    }
  });

  test('ilcklAdminDio and clerk-mode detEventDio never cross-send tokens',
      () async {
    final store = _InMemoryTokenStore();
    String? detSeenAuth;
    String? ilcklSeenAuth;

    final refresher = SupabaseTokenRefresher(
      ilcklAdminBaseUrl: 'https://admin.ilckl.org.my/api/v1',
      tokenStore: store,
      onSessionExpired: () {},
      httpClientAdapter: FakeHttpClientAdapter(
        (_) async => FakeHttpClientAdapter.jsonResponse({}),
      ),
    );

    final detDio = createDetEventDio(
      baseUrl: 'https://events.ilckl.org.my/api/v1',
      authModeProvider: () async => EventAuthMode.clerkJwt,
      tokenProvider: (_) async => 'clerk-tok',
      supabaseRefresher: refresher,
      httpClientAdapter: FakeHttpClientAdapter((options) async {
        detSeenAuth = options.headers['Authorization']?.toString();
        return FakeHttpClientAdapter.jsonResponse({'data': []});
      }),
    );
    final ilcklDio = createIlcklAdminDio(
      baseUrl: 'https://admin.ilckl.org.my/api/v1',
      tokenStore: store,
      supabaseRefresher: refresher,
      httpClientAdapter: FakeHttpClientAdapter((options) async {
        ilcklSeenAuth = options.headers['Authorization']?.toString();
        return FakeHttpClientAdapter.jsonResponse({'data': {}});
      }),
    );

    await detDio.get<Map<String, dynamic>>('/events');
    await ilcklDio.get<Map<String, dynamic>>('/me');

    expect(detSeenAuth, 'Bearer clerk-tok');
    expect(ilcklSeenAuth, 'Bearer expired-access');
  });
}
