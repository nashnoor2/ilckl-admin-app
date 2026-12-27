import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/utils/setup_qr_parser.dart';

void main() {
  const defaultBase = 'https://events.ilckl.org.my/api/v1';

  group('SetupQrParser', () {
    test('parses JSON setup QR payload', () {
      final parsed = SetupQrParser.parse(
        '{"base_url":"https://events.ilckl.org.my","token":"detevt_abc123xyz"}',
        defaultBaseUrl: defaultBase,
        isDebug: false,
      );
      expect(parsed, isNotNull);
      expect(parsed!.baseUrl, 'https://events.ilckl.org.my/api/v1');
      expect(parsed.token, 'detevt_abc123xyz');
    });

    test('parses URI with query parameters', () {
      final parsed = SetupQrParser.parse(
        'ilckl-admin://setup?base_url=https://events.ilckl.org.my&token=detevt_uri999',
        defaultBaseUrl: defaultBase,
        isDebug: false,
      );
      expect(parsed, isNotNull);
      expect(parsed!.token, 'detevt_uri999');
      expect(parsed.baseUrl, 'https://events.ilckl.org.my/api/v1');
    });

    test('parses plain detevt_* token using default host', () {
      final parsed = SetupQrParser.parse(
        'detevt_plain_token_001',
        defaultBaseUrl: defaultBase,
        isDebug: false,
      );
      expect(parsed, isNotNull);
      expect(parsed!.token, 'detevt_plain_token_001');
      expect(parsed.baseUrl, defaultBase);
    });

    test('rejects insecure HTTP host in release mode', () {
      final parsed = SetupQrParser.parse(
        '{"base_url":"http://insecure.example.com","token":"detevt_abc123"}',
        defaultBaseUrl: defaultBase,
        isDebug: false,
      );
      expect(parsed, isNull);
    });

    test('rejects unrelated garbage strings', () {
      expect(
        SetupQrParser.parse('https://example.com', defaultBaseUrl: defaultBase),
        isNull,
      );
      expect(
        SetupQrParser.parse('hello world', defaultBaseUrl: defaultBase),
        isNull,
      );
    });
  });
}
