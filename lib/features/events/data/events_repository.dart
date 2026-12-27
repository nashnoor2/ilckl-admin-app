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
}
