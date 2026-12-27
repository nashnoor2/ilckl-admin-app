import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/network/dio_clients.dart';
import 'package:ilckl_admin_app/features/scanner/data/scanner_repository.dart';
import 'package:ilckl_admin_app/features/scanner/domain/models/scan_models.dart';
import 'package:ilckl_admin_app/features/setup/domain/event_auth_provider.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  ScannerRepository repoForStatus(int statusCode, Map<String, dynamic> body) {
    final dio = createDetEventDio(
      baseUrl: 'https://events.ilckl.org.my/api/v1',
      authModeProvider: () async => EventAuthMode.supabaseJwt,
      tokenProvider: (_) async => 'supa-jwt',
      httpClientAdapter: FakeHttpClientAdapter(
        (_) async => FakeHttpClientAdapter.jsonResponse(body, statusCode: statusCode),
      ),
    );
    return ScannerRepository(dio: dio);
  }

  final sampleReg = {
    'id': 'reg-1',
    'ticket_code': 'PAR-AB23CD',
    'full_name': 'Siti Nurhaliza',
    'status': 'checked_in',
    'checked_in_at': '2026-12-28T02:00:00Z',
  };

  test('maps 200 new scan to ScanSuccess', () async {
    final repo = repoForStatus(200, {
      'already_checked_in': false,
      'method': 'qr_hmac',
      'registration': sampleReg,
    });
    final outcome = await repo.scanTicket(idOrSlug: 'ev-1', rawToken: 'v1.a.b');
    expect(outcome, isA<ScanSuccess>());
  });

  test('maps 200 duplicate scan to ScanAlreadyCheckedIn', () async {
    final repo = repoForStatus(200, {
      'already_checked_in': true,
      'method': 'manual_code',
      'registration': sampleReg,
    });
    final outcome = await repo.scanTicket(idOrSlug: 'ev-1', rawToken: 'par-ab23cd');
    expect(outcome, isA<ScanAlreadyCheckedIn>());
  });

  for (final (code, expectedKind) in [
    (400, ScanFailureKind.invalidOrTampered),
    (401, ScanFailureKind.unauthorized),
    (403, ScanFailureKind.missingScope),
    (404, ScanFailureKind.notFoundOrRotated),
    (409, ScanFailureKind.wrongEvent),
    (422, ScanFailureKind.invalidPayload),
  ]) {
    test('maps HTTP $code to $expectedKind', () async {
      final repo = repoForStatus(code, {'message': 'err $code'});
      final outcome = await repo.scanTicket(idOrSlug: 'ev-1', rawToken: 'PAR-AB23CD');
      expect(outcome, isA<ScanFailure>());
      expect((outcome as ScanFailure).kind, expectedKind);
    });
  }

  test('rejects empty and >1000-char scan payloads client-side without HTTP call',
      () async {
    var calls = 0;
    final dio = createDetEventDio(
      baseUrl: 'https://events.ilckl.org.my/api/v1',
      authModeProvider: () async => EventAuthMode.supabaseJwt,
      tokenProvider: (_) async => 'supa-jwt',
      httpClientAdapter: FakeHttpClientAdapter((_) async {
        calls++;
        return FakeHttpClientAdapter.jsonResponse({});
      }),
    );
    final repo = ScannerRepository(dio: dio);

    final empty = await repo.scanTicket(idOrSlug: 'ev-1', rawToken: '   ');
    final oversized =
        await repo.scanTicket(idOrSlug: 'ev-1', rawToken: 'a' * 1001);

    expect(empty, isA<ScanFailure>());
    expect((empty as ScanFailure).kind, ScanFailureKind.invalidPayload);
    expect(oversized, isA<ScanFailure>());
    expect((oversized as ScanFailure).kind, ScanFailureKind.invalidPayload);
    expect(calls, 0);
  });

  test('maps Dio connectionError to ScanFailureKind.network', () async {
    final dio = createDetEventDio(
      baseUrl: 'https://events.ilckl.org.my/api/v1',
      authModeProvider: () async => EventAuthMode.supabaseJwt,
      tokenProvider: (_) async => 'supa-jwt',
      httpClientAdapter: FakeHttpClientAdapter(
        (opts) async => throw DioException(
          requestOptions: opts,
          type: DioExceptionType.connectionError,
        ),
      ),
    );
    final repo = ScannerRepository(dio: dio);
    final outcome = await repo.scanTicket(idOrSlug: 'ev-1', rawToken: 'PAR-AB23CD');
    expect(outcome, isA<ScanFailure>());
    expect((outcome as ScanFailure).kind, ScanFailureKind.network);
  });
}
