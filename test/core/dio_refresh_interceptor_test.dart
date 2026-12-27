import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/network/dio_clients.dart';
import 'package:ilckl_admin_app/core/storage/secure_token_store.dart';

import '../helpers/fake_http_adapter.dart';

class _InMemoryTokenStore extends SecureTokenStore {
  String? detToken = 'detevt_desk_key';
  String? accessToken = 'expired-access';
  String? refreshToken = 'valid-refresh';
  DateTime? expiresAt;

  @override
  Future<String?> readDetEventToken() async => detToken;

  @override
  Future<({String? accessToken, String? refreshToken, DateTime? expiresAt})>
      readIlcklTokens() async => (
            accessToken: accessToken,
            refreshToken: refreshToken,
            expiresAt: expiresAt,
          );

  @override
  Future<void> writeIlcklTokens({
    required String accessToken,
    required String refreshToken,
    required int expiresInSeconds,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
    expiresAt = DateTime.now().toUtc().add(Duration(seconds: expiresInSeconds));
  }

  @override
  Future<void> clearIlcklTokens() async {
    accessToken = null;
    refreshToken = null;
    expiresAt = null;
  }
}

void main() {
  test('single-flight refresh issues only ONE /auth/refresh for 3 concurrent 401s',
      () async {
    final store = _InMemoryTokenStore();
    var refreshCalls = 0;
    var expiredCount = 0;

    final adapter = FakeHttpClientAdapter((options) async {
      if (options.path.endsWith('/auth/refresh')) {
        refreshCalls++;
        await Future<void>.delayed(const Duration(milliseconds: 25));
        return FakeHttpClientAdapter.jsonResponse({
          'access_token': 'fresh-access',
          'refresh_token': 'fresh-refresh',
          'token_type': 'bearer',
          'expires_in': 3600,
        });
      }

      if (options.headers['Authorization'] == 'Bearer fresh-access') {
        return FakeHttpClientAdapter.jsonResponse({'ok': true});
      }

      return FakeHttpClientAdapter.jsonResponse(
        {'message': 'Token expired'},
        statusCode: 401,
      );
    });

    final ilcklDio = createIlcklAdminDio(
      baseUrl: 'https://admin.ilckl.org.my/api/v1',
      tokenStore: store,
      onSessionExpired: () => expiredCount++,
      httpClientAdapter: adapter,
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

  test('detEventDio and ilcklAdminDio never leak tokens cross-host', () async {
    final store = _InMemoryTokenStore();
    String? detSeenAuth;
    String? ilcklSeenAuth;

    final detAdapter = FakeHttpClientAdapter((options) async {
      detSeenAuth = options.headers['Authorization']?.toString();
      return FakeHttpClientAdapter.jsonResponse({'data': []});
    });

    final ilcklAdapter = FakeHttpClientAdapter((options) async {
      ilcklSeenAuth = options.headers['Authorization']?.toString();
      return FakeHttpClientAdapter.jsonResponse({'data': {}});
    });

    final detDio = createDetEventDio(
      baseUrl: 'https://events.ilckl.org.my/api/v1',
      tokenProvider: store.readDetEventToken,
      httpClientAdapter: detAdapter,
    );
    final ilcklDio = createIlcklAdminDio(
      baseUrl: 'https://admin.ilckl.org.my/api/v1',
      tokenStore: store,
      onSessionExpired: () {},
      httpClientAdapter: ilcklAdapter,
    );

    await detDio.get<Map<String, dynamic>>('/events');
    await ilcklDio.get<Map<String, dynamic>>('/me');

    expect(detSeenAuth, 'Bearer detevt_desk_key');
    expect(ilcklSeenAuth, 'Bearer expired-access');
  });
}
