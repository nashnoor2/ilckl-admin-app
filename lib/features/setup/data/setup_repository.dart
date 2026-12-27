import 'package:dio/dio.dart';

import '../../../core/config/app_env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_clients.dart';

class ConnectionCheckResult {
  const ConnectionCheckResult({
    required this.normalizedBaseUrl,
    required this.eventCount,
    this.tokenVerified = false,
  });

  final String normalizedBaseUrl;
  final int eventCount;
  final bool tokenVerified;
}

class SetupRepository {
  /// Validates reachability of `GET /api/v1/events` and, when an event exists
  /// and [apiKey] is provided, probes `registrations?per_page=1` to confirm the
  /// token is not revoked or invalid (`401`).
  Future<ConnectionCheckResult> verifyConnection({
    required String rawBaseUrl,
    required String apiKey,
    HttpClientAdapter? httpClientAdapter,
  }) async {
    final normalized = AppEnv.normalizeApiBaseUrl(rawBaseUrl);
    if (!AppEnv.isAllowedUrl(normalized)) {
      throw const BadRequestException(
        'Invalid or insecure URL. Use https:// for production servers.',
      );
    }

    final dio = createDetEventDio(
      baseUrl: normalized,
      tokenProvider: () async => apiKey.trim(),
      httpClientAdapter: httpClientAdapter,
    );

    try {
      final eventsRes = await dio.get<Map<String, dynamic>>('/events');
      final rawList = eventsRes.data?['data'];
      final events = rawList is List ? rawList : const [];

      var tokenVerified = false;
      final trimmedKey = apiKey.trim();
      if (trimmedKey.isNotEmpty && events.isNotEmpty) {
        final first = events.first;
        final idOrSlug = first is Map ? (first['slug'] ?? first['id'])?.toString() : null;
        if (idOrSlug != null && idOrSlug.isNotEmpty) {
          await dio.get<Map<String, dynamic>>(
            '/events/$idOrSlug/registrations',
            queryParameters: const {'per_page': 1},
          );
          tokenVerified = true;
        }
      } else if (trimmedKey.isNotEmpty) {
        // Fallback probe when there are zero events: hit /audit-logs purely to catch 401.
        try {
          await dio.get<Map<String, dynamic>>('/audit-logs', queryParameters: const {'per_page': 1});
          tokenVerified = true;
        } on DioException catch (probeErr) {
          final status = probeErr.response?.statusCode;
          // 403 means the token IS valid but lacks audit:read scope.
          if (status == 403) {
            tokenVerified = true;
          } else if (status == 401) {
            rethrow;
          }
        }
      }

      return ConnectionCheckResult(
        normalizedBaseUrl: normalized,
        eventCount: events.length,
        tokenVerified: tokenVerified,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } finally {
      dio.close();
    }
  }
}
