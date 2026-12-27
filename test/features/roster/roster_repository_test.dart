import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/network/dio_clients.dart';
import 'package:ilckl_admin_app/core/storage/json_cache_store.dart';
import 'package:ilckl_admin_app/features/roster/data/roster_repository.dart';
import 'package:ilckl_admin_app/features/roster/domain/models/registration_models.dart';
import 'package:ilckl_admin_app/features/setup/domain/event_auth_provider.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  late Directory tempDir;
  late JsonCacheStore cacheStore;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ilckl_roster_test_');
    cacheStore = JsonCacheStore(baseDirectoryProvider: () async => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('caches default roster online and serves local search offline', () async {
    var online = true;
    final dio = createDetEventDio(
      baseUrl: 'https://events.ilckl.org.my/api/v1',
      authModeProvider: () async => EventAuthMode.supabaseJwt,
      tokenProvider: (_) async => 'supa-jwt',
      httpClientAdapter: FakeHttpClientAdapter((options) async {
        if (!online) {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          );
        }
        return FakeHttpClientAdapter.jsonResponse({
          'groups': [
            {'id': 'g1', 'name': 'VIP'},
          ],
          'summary': {
            'total': 2,
            'checked_in': 1,
            'pending': 1,
            'pre_reg': 2,
            'walk_in': 0,
          },
          'meta': {'page': 1, 'per_page': 50, 'total': 2, 'last_page': 1},
          'data': [
            {
              'id': '1',
              'ticket_code': 'PAR-AAA222',
              'full_name': 'Ahmad bin Ali',
              'status': 'checked_in',
              'source': 'pre_reg',
              'group_id': 'g1',
              'checked_in_at': '2026-12-28T01:00:00Z',
            },
            {
              'id': '2',
              'ticket_code': 'PAR-BBB333',
              'full_name': 'Mei Ling Tan',
              'status': 'registered',
              'source': 'pre_reg',
              'group_id': null,
            },
          ],
        });
      }),
    );

    final repo = RosterRepository(dio: dio, cacheStore: cacheStore);

    // Online fetch populates cache
    final first = await repo.fetchRoster(idOrSlug: 'ev-1');
    expect(first.isFromCache, isFalse);
    expect(first.data.length, 2);

    // Offline fetch falls back with local search
    online = false;
    final offline = await repo.fetchRoster(
      idOrSlug: 'ev-1',
      search: 'mei',
      status: RosterStatusFilter.registered,
    );
    expect(offline.isFromCache, isTrue);
    expect(offline.data.length, 1);
    expect(offline.data.first.fullName, 'Mei Ling Tan');
  });
}
