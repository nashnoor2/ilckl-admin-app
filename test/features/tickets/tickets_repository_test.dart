import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/network/dio_clients.dart';
import 'package:ilckl_admin_app/core/storage/json_cache_store.dart';
import 'package:ilckl_admin_app/features/setup/domain/event_auth_provider.dart';
import 'package:ilckl_admin_app/features/tickets/data/tickets_repository.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  late Directory tempDir;
  late JsonCacheStore cacheStore;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ilckl_tickets_test_');
    cacheStore = JsonCacheStore(baseDirectoryProvider: () async => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('caches tickets online and serves them offline', () async {
    var online = true;
    final dio = createDetEventDio(
      baseUrl: 'https://events.ilckl.org.my/api/v1',
      authModeProvider: () async => EventAuthMode.supabaseJwt,
      tokenProvider: (_) async => 'supa-jwt',
      httpClientAdapter: FakeHttpClientAdapter((opts) async {
        if (!online) {
          throw DioException(
            requestOptions: opts,
            type: DioExceptionType.connectionError,
          );
        }
        return FakeHttpClientAdapter.jsonResponse({
          'data': [
            {
              'id': 't1',
              'event_title': 'ILCKL AGM',
              'ticket_code': 'PAR-AAA222',
              'qr_payload': 'v1.a.b',
              'status': 'registered',
            },
          ],
        });
      }),
    );

    final repo = TicketsRepository(dio: dio, cacheStore: cacheStore);
    final first = await repo.fetchMyTickets(ownerKey: 'supabaseJwt_u1');
    expect(first.isFromCache, isFalse);
    expect(first.tickets.single.ticketCode, 'PAR-AAA222');

    online = false;
    final offline = await repo.fetchMyTickets(ownerKey: 'supabaseJwt_u1');
    expect(offline.isFromCache, isTrue);
    expect(offline.tickets.single.eventTitle, 'ILCKL AGM');
  });
}
