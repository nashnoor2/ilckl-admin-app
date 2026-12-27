import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/ticket_code_validator.dart';
import '../domain/models/scan_models.dart';

class ScannerRepository {
  ScannerRepository({required this.dio});

  final Dio dio;

  Future<ScanOutcome> scanTicket({
    required String idOrSlug,
    required String rawToken,
    bool autoCheckIn = true,
  }) async {
    final normalized = TicketCodeValidator.normalizeScanInput(rawToken);
    if (normalized.isEmpty || normalized.length > 1000) {
      return ScanFailure(
        kind: ScanFailureKind.invalidPayload,
        message: 'Scan payload must be between 1 and 1000 characters.',
        rawToken: normalized,
        statusCode: 422,
      );
    }

    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/events/$idOrSlug/check-in/scan',
        data: {
          'token': normalized,
          'auto_check_in': autoCheckIn,
        },
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      final result = ScanResult.fromJson(response.data ?? const {});
      return result.alreadyCheckedIn
          ? ScanAlreadyCheckedIn(result)
          : ScanSuccess(result);
    } on DioException catch (e) {
      final apiErr = ApiException.fromDioException(e);
      return _mapFailure(apiErr, normalized);
    } on FormatException catch (e) {
      return ScanFailure(
        kind: ScanFailureKind.other,
        message: e.message,
        rawToken: normalized,
      );
    }
  }

  ScanFailure _mapFailure(ApiException err, String rawToken) {
    final kind = switch (err) {
      BadRequestException() => ScanFailureKind.invalidOrTampered,
      UnauthorizedException() => ScanFailureKind.unauthorized,
      ForbiddenException() => ScanFailureKind.missingScope,
      NotFoundException() => ScanFailureKind.notFoundOrRotated,
      ConflictException() => ScanFailureKind.wrongEvent,
      ValidationException() => ScanFailureKind.invalidPayload,
      NetworkException() => ScanFailureKind.network,
      _ => ScanFailureKind.other,
    };

    return ScanFailure(
      kind: kind,
      message: err.message,
      rawToken: rawToken,
      statusCode: err.statusCode,
    );
  }
}
