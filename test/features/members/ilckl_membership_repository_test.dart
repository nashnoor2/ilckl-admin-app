import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/network/api_exception.dart';
import 'package:ilckl_admin_app/core/network/dio_clients.dart';
import 'package:ilckl_admin_app/core/network/supabase_token_refresher.dart';
import 'package:ilckl_admin_app/core/storage/secure_token_store.dart';
import 'package:ilckl_admin_app/features/members/data/ilckl_membership_repository.dart';
import 'package:ilckl_admin_app/features/members/domain/models/member_models.dart';

import '../../helpers/fake_http_adapter.dart';

class _MemStore extends SecureTokenStore {
  @override
  Future<StoredIlcklTokens> readIlcklTokens() async => const StoredIlcklTokens(
        accessToken: 'jwt-123',
        refreshToken: 'ref-123',
      );
}

void main() {
  SupabaseTokenRefresher makeRefresher() => SupabaseTokenRefresher(
        ilcklAdminBaseUrl: 'https://admin.ilckl.org.my/api/v1',
        tokenStore: _MemStore(),
        onSessionExpired: () {},
        httpClientAdapter: FakeHttpClientAdapter(
          (_) async => FakeHttpClientAdapter.jsonResponse({}),
        ),
      );

  test('PATCH /me sends strictly allowlisted fields', () async {
    Map<String, dynamic>? sentBody;
    final adapter = FakeHttpClientAdapter((options) async {
      sentBody = Map<String, dynamic>.from(options.data as Map);
      return FakeHttpClientAdapter.jsonResponse({
        'data': {
          'id': '1',
          'full_name': 'Ahmad Updated',
          'email': 'ahmad@example.com',
          'membership_status': 'Active',
        },
      });
    });

    final dio = createIlcklAdminDio(
      baseUrl: 'https://admin.ilckl.org.my/api/v1',
      tokenStore: _MemStore(),
      supabaseRefresher: makeRefresher(),
      httpClientAdapter: adapter,
    );
    final repo = IlcklMembershipRepository(dio: dio, tokenStore: _MemStore());

    await repo.updateMe(
      const MemberProfileUpdateRequest(
        fullName: 'Ahmad Updated',
        phoneNumber: '0123456789',
        okuCategory: OkuCategory.vision,
      ),
    );

    expect(sentBody, isNotNull);
    expect(
      sentBody!.keys.toSet(),
      equals({
        'full_name',
        'phone_number',
        'address',
        'oku_category',
        'title',
        'gender',
        'nationality',
        'date_of_birth',
      }),
    );
    expect(sentBody!.containsKey('is_admin'), isFalse);
    expect(sentBody!.containsKey('email'), isFalse);
    expect(sentBody!.containsKey('ic_number'), isFalse);
    expect(sentBody!.containsKey('membership_status'), isFalse);
  });

  test('GET /me/card maps 403 to ForbiddenException', () async {
    final adapter = FakeHttpClientAdapter((_) async {
      return FakeHttpClientAdapter.jsonResponse(
        {
          'message':
              'Digital membership card is only available for active or expired memberships.',
        },
        statusCode: 403,
      );
    });

    final dio = createIlcklAdminDio(
      baseUrl: 'https://admin.ilckl.org.my/api/v1',
      tokenStore: _MemStore(),
      supabaseRefresher: makeRefresher(),
      httpClientAdapter: adapter,
    );
    final repo = IlcklMembershipRepository(dio: dio, tokenStore: _MemStore());

    expect(
      () => repo.fetchCard(),
      throwsA(isA<ForbiddenException>()),
    );
  });
}
