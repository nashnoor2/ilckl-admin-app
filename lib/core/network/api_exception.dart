import 'package:dio/dio.dart';

/// Unified typed exception hierarchy across both backends.
sealed class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';

  factory ApiException.fromDioException(DioException error) {
    final existing = error.error;
    if (existing is ApiException) {
      return existing;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return NetworkException(
          'Unable to reach server. Check your internet connection and try again.',
        );
      case DioExceptionType.cancel:
        return const NetworkException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const NetworkException(
          'TLS certificate verification failed. Ensure the server uses a valid HTTPS certificate.',
        );
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        final response = error.response;
        if (response == null) {
          return NetworkException(
            error.message ?? 'Network error occurred. Please retry.',
          );
        }
        return ApiException.fromResponse(
          response.statusCode ?? 0,
          response.data,
          headers: response.headers,
        );
    }
  }

  factory ApiException.fromResponse(
    int statusCode,
    dynamic data, {
    Headers? headers,
  }) {
    final map = data is Map<String, dynamic>
        ? data
        : (data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{});
    final serverMessage = (map['message'] ?? map['error'] ?? '').toString().trim();

    switch (statusCode) {
      case 400:
        return BadRequestException(
          serverMessage.isEmpty ? 'Invalid request or unrecognized QR code.' : serverMessage,
        );
      case 401:
        return UnauthorizedException(
          serverMessage.isEmpty ? 'Authentication required or session expired.' : serverMessage,
        );
      case 403:
        return ForbiddenException(
          serverMessage.isEmpty ? 'You do not have permission for this action.' : serverMessage,
        );
      case 404:
        return NotFoundException(
          serverMessage.isEmpty ? 'Requested resource was not found.' : serverMessage,
        );
      case 409:
        return ConflictException(
          serverMessage.isEmpty ? 'Request conflicts with current record state.' : serverMessage,
        );
      case 422:
        final rawErrors = map['errors'];
        final parsedErrors = <String, List<String>>{};
        if (rawErrors is Map) {
          rawErrors.forEach((key, value) {
            if (value is List) {
              parsedErrors[key.toString()] = value.map((e) => e.toString()).toList();
            } else if (value != null) {
              parsedErrors[key.toString()] = [value.toString()];
            }
          });
        }
        return ValidationException(
          serverMessage.isEmpty ? 'Please review the highlighted fields.' : serverMessage,
          errors: parsedErrors,
        );
      case 429:
        final retryAfterHeader = headers?.value('retry-after');
        final retrySeconds = int.tryParse(retryAfterHeader ?? '');
        return RateLimitedException(
          serverMessage.isEmpty
              ? 'Too many requests. Please wait a moment and retry.'
              : serverMessage,
          retryAfterSeconds: retrySeconds,
        );
      default:
        return ServerException(
          serverMessage.isEmpty
              ? 'Server error ($statusCode). Please try again later.'
              : serverMessage,
          statusCode: statusCode,
        );
    }
  }
}

final class NetworkException extends ApiException {
  const NetworkException(super.message) : super(statusCode: null);
}

final class BadRequestException extends ApiException {
  const BadRequestException(super.message) : super(statusCode: 400);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException(super.message) : super(statusCode: 401);
}

final class ForbiddenException extends ApiException {
  const ForbiddenException(super.message) : super(statusCode: 403);
}

final class NotFoundException extends ApiException {
  const NotFoundException(super.message) : super(statusCode: 404);
}

final class ConflictException extends ApiException {
  const ConflictException(super.message) : super(statusCode: 409);
}

final class ValidationException extends ApiException {
  const ValidationException(
    super.message, {
    this.errors = const {},
  }) : super(statusCode: 422);

  final Map<String, List<String>> errors;

  String? firstErrorFor(String field) {
    final list = errors[field];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }
}

final class RateLimitedException extends ApiException {
  const RateLimitedException(
    super.message, {
    this.retryAfterSeconds,
  }) : super(statusCode: 429);

  final int? retryAfterSeconds;
}

final class ServerException extends ApiException {
  const ServerException(super.message, {super.statusCode});
}

final class AdminApiUnavailableException extends ApiException {
  const AdminApiUnavailableException([
    super.message = 'Member admin endpoints (/api/v1/admin/*) are not yet deployed on the server.',
  ]) : super(statusCode: 501);
}
