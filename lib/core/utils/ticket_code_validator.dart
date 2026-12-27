/// Normalizes QR payloads (`v1.*`) and manual fallback codes (`PAR-XXXXXX`).
class TicketCodeValidator {
  TicketCodeValidator._();

  /// Unambiguous 32-char alphabet excluding 0, O, 1, I.
  static final RegExp _parRegex = RegExp(
    r'^PAR-?[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{6}$',
  );

  static bool isOpaqueQrToken(String raw) {
    final trimmed = raw.trim();
    return trimmed.startsWith('v1.') && trimmed.split('.').length >= 3;
  }

  /// Trims whitespace, preserves opaque `v1.*` tokens untouched, and
  /// uppercases / hyphen-normalizes `PAR-XXXXXX` codes.
  static String normalizeScanInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('v1.')) return trimmed;

    final upperNoSpaces = trimmed.toUpperCase().replaceAll(RegExp(r'\s+'), '');
    if (upperNoSpaces.startsWith('PAR') &&
        upperNoSpaces.length == 9 &&
        !upperNoSpaces.contains('-')) {
      return 'PAR-${upperNoSpaces.substring(3)}';
    }
    return upperNoSpaces;
  }

  static bool isValidManualCode(String raw) {
    final normalized = normalizeScanInput(raw);
    return _parRegex.hasMatch(normalized);
  }
}
