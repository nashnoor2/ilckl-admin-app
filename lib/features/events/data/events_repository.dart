import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/json_cache_store.dart';
import '../domain/models/event_models.dart';

class EventsRepository {
  EventsRepository({
    required this.dio,
    required this.cacheStore,
  });

  final Dio dio;
  final JsonCacheStore cacheStore;

  static const _eventsCacheKey = 'det_events_list';

  Future<EventsListResult> fetchEvents() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/events');
      final rawList = response.data?['data'];
      final list = rawList is List ? rawList : const [];
      final events = list
          .whereType<Map>()
          .map((e) => DetEvent.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      await cacheStore.write(
        _eventsCacheKey,
        events.map((e) => e.toJson()).toList(),
      );

      return EventsListResult(events: events);
    } on DioException catch (e) {
      final apiErr = ApiException.fromDioException(e);
      if (apiErr is NetworkException) {
        final cached = await cacheStore.read(_eventsCacheKey);
        if (cached != null && cached.data is List) {
          final events = (cached.data as List)
              .whereType<Map>()
              .map((m) => DetEvent.fromJson(Map<String, dynamic>.from(m)))
              .toList();
          return EventsListResult(
            events: events,
            isFromCache: true,
            cachedAt: cached.cachedAt,
          );
        }
      }
      throw apiErr;
    }
  }

  Future<DetEvent> fetchEvent(String idOrSlug) async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/events/$idOrSlug');
      final raw = response.data?['data'];
      if (raw is Map) {
        return DetEvent.fromJson(Map<String, dynamic>.from(raw));
      }
      throw const ServerException('Unexpected event response format.');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<EventStats> fetchStats(String idOrSlug) async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/events/$idOrSlug/stats');
      return EventStats(raw: response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<AuditLogEntry>> fetchAuditLogs({String? eventId}) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/audit-logs',
        queryParameters: {
          if (eventId != null && eventId.isNotEmpty) 'event_id': eventId,
          'per_page': 50,
        },
      );
      final rawList = response.data?['data'];
      if (rawList is List) {
        return rawList
            .whereType<Map>()
            .map((e) => AuditLogEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return const [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
