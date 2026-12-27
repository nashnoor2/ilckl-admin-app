import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/utils/ticket_code_validator.dart';

void main() {
  group('TicketCodeValidator', () {
    test('detects and preserves opaque v1.* QR tokens untouched', () {
      const token = 'v1.eyJhbGciOiJIUzI1NiJ9.abcdef_123';
      expect(TicketCodeValidator.isOpaqueQrToken(token), isTrue);
      expect(TicketCodeValidator.normalizeScanInput('  $token  '), token);
    });

    test('normalizes lowercase and missing hyphen PAR codes', () {
      expect(
        TicketCodeValidator.normalizeScanInput('par-ab23cd'),
        'PAR-AB23CD',
      );
      expect(
        TicketCodeValidator.normalizeScanInput('par ab23cd'),
        'PAR-AB23CD',
      );
      expect(TicketCodeValidator.isValidManualCode('PAR-AB23CD'), isTrue);
    });

    test('rejects ambiguous characters 0, O, 1, I in manual codes', () {
      expect(TicketCodeValidator.isValidManualCode('PAR-0O1IAB'), isFalse);
      expect(TicketCodeValidator.isValidManualCode('BAD-CODE'), isFalse);
    });
  });
}
