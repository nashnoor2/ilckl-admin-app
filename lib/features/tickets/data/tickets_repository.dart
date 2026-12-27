import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/json_cache_store.dart';
import '../domain/models/ticket_models.dart';

class TicketsRepository {
  TicketsRepository({
    required this.dio,
    required this.cacheStore,
  });

  final Dio dio;
  final JsonCacheStore cacheStore;

  static String cacheKeyFor(String ownerKey) => 'my_tickets_$ownerKey';

  Future<TicketsResult> fetchMyTickets({required String ownerKey}) async {
    final cacheKey = cacheKeyFor(ownerKey);
    try {
      final response = await dio.get<Map<String, dynamic>>('/me/tickets');
      final body = response.data ?? const <String, dynamic>{};
      final rawList = body['data'] ?? body['tickets'];
      final tickets = rawList is List
          ? rawList
              .whereType<Map>()
              .map((e) => EventTicket.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const <EventTicket>[];

      await cacheStore.write(
        cacheKey,
        tickets.map((t) => t.toJson()).toList(),
      );

      return TicketsResult(tickets: tickets);
    } on DioException catch (e) {
      final apiErr = ApiException.fromDioException(e);
      if (apiErr is NetworkException) {
        final cached = await cacheStore.read(cacheKey);
        if (cached != null && cached.data is List) {
          final tickets = (cached.data as List)
              .whereType<Map>()
              .map((e) => EventTicket.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          return TicketsResult(
            tickets: tickets,
            isFromCache: true,
            cachedAt: cached.cachedAt,
          );
        }
      }
      throw apiErr;
    }
  }
}
