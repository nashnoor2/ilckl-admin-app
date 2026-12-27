import '../../../roster/domain/models/registration_models.dart';

class ScanResult {
  const ScanResult({
    required this.alreadyCheckedIn,
    required this.method,
    required this.registration,
  });

  final bool alreadyCheckedIn;
  final String method; // 'qr_hmac' | 'manual_code'
  final Registration registration;

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    final regRaw = json['registration'] ?? json['data'];
    if (regRaw is! Map) {
      throw const FormatException('Missing registration in scan response.');
    }
    return ScanResult(
      alreadyCheckedIn: json['already_checked_in'] == true,
      method: (json['method'] ?? 'manual_code').toString(),
      registration: Registration.fromJson(Map<String, dynamic>.from(regRaw)),
    );
  }
}

enum ScanFailureKind {
  invalidOrTampered, // 400
  unauthorized, // 401
  missingScope, // 403
  notFoundOrRotated, // 404
  wrongEvent, // 409
  invalidPayload, // 422 (empty or >1000 chars)
  network, // offline / timeout
  other,
}

sealed class ScanOutcome {
  const ScanOutcome();
}

final class ScanSuccess extends ScanOutcome {
  const ScanSuccess(this.result);
  final ScanResult result;
}

final class ScanAlreadyCheckedIn extends ScanOutcome {
  const ScanAlreadyCheckedIn(this.result);
  final ScanResult result;
}

final class ScanFailure extends ScanOutcome {
  const ScanFailure({
    required this.kind,
    required this.message,
    required this.rawToken,
    this.statusCode,
  });

  final ScanFailureKind kind;
  final String message;
  final String rawToken;
  final int? statusCode;
}
