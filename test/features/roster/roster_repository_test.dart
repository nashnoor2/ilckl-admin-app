import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/network/dio_clients.dart';
import 'package:ilckl_admin_app/core/storage/json_cache_store.dart';
import 'package:ilckl_admin_app/features/roster/data/roster_repository.dart';
import 'package:ilckl_admin_app/features/setup/domain/event_auth_provider.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  late Directory tempDir;
  late JsonCacheStore cacheStore;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ilckl_check_ins_test_');
    cacheStore = JsonCacheStore(baseDirectoryProvider: () async => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('requests status=checked_in, caches online, and filters offline',
      () async {
    var online = true;
    String? requestedStatus;

    final dio = createDetEventDio(
      baseUrl: 'https://events.ilckl.org.my/api/v1',
      authModeProvider: () async => EventAuthMode.supabaseJwt,
      tokenProvider: (_) async => 'supa-jwt',
      httpClientAdapter: FakeHttpClientAdapter((options) async {
        requestedStatus = options.queryParameters['status']?.toString();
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
            'total': 3,
            'checked_in': 2,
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
              'ticket_code': 'PAR-CCC444',
              'full_name': 'Siti Aminah',
              'status': 'checked_in',
              'source': 'walk_in',
              'group_id': null,
              'checked_in_at': '2026-12-28T01:05:00Z',
            },
            {
              'id': '3',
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

    final first = await repo.fetchCheckedIn(idOrSlug: 'ev-1');
    expect(requestedStatus, 'checked_in');
    expect(first.isFromCache, isFalse);
    expect(first.summary.total, 3);
    expect(first.summary.checkedIn, 2);
    expect(first.data.map((r) => r.id), ['1', '2']);

    online = false;
    final offlineSearch = await repo.fetchCheckedIn(
      idOrSlug: 'ev-1',
      search: 'siti',
    );
    expect(offlineSearch.isFromCache, isTrue);
    expect(offlineSearch.data.length, 1);
    expect(offlineSearch.data.first.fullName, 'Siti Aminah');

    final offlineGroup = await repo.fetchCheckedIn(
      idOrSlug: 'ev-1',
      groupId: 'g1',
    );
    expect(offlineGroup.isFromCache, isTrue);
    expect(offlineGroup.data.length, 1);
    expect(offlineGroup.data.first.fullName, 'Ahmad bin Ali');
  });
}
