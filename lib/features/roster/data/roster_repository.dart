import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/json_cache_store.dart';
import '../../events/domain/models/event_models.dart';
import '../domain/models/registration_models.dart';

class RosterRepository {
  RosterRepository({
    required this.dio,
    required this.cacheStore,
  });

  final Dio dio;
  final JsonCacheStore cacheStore;

  static String cacheKeyFor(String idOrSlug) => 'roster_$idOrSlug';

  Future<RosterPage> fetchRoster({
    required String idOrSlug,
    RosterStatusFilter status = RosterStatusFilter.all,
    String? groupId,
    String? search,
    int page = 1,
    int perPage = 50,
  }) async {
    final trimmedSearch = search?.trim() ?? '';
    final isDefaultSnapshot = page == 1 &&
        status == RosterStatusFilter.all &&
        (groupId == null || groupId.isEmpty) &&
        trimmedSearch.isEmpty;

    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/events/$idOrSlug/registrations',
        queryParameters: {
          'status': status.apiValue,
          if (groupId != null && groupId.isNotEmpty) 'group_id': groupId,
          if (trimmedSearch.isNotEmpty) 'search': trimmedSearch,
          'page': page,
          'per_page': perPage,
        },
      );

      final body = response.data ?? const <String, dynamic>{};
      final rosterPage = _parseRosterResponse(body, fallbackPage: page, fallbackPerPage: perPage);

      if (isDefaultSnapshot) {
        await cacheStore.write(cacheKeyFor(idOrSlug), body);
      }

      return rosterPage;
    } on DioException catch (e) {
      final apiErr = ApiException.fromDioException(e);
      if (apiErr is NetworkException) {
        final cached = await cacheStore.read(cacheKeyFor(idOrSlug));
        if (cached != null && cached.data is Map) {
          final base = _parseRosterResponse(
            Map<String, dynamic>.from(cached.data as Map),
            fallbackPage: 1,
            fallbackPerPage: perPage,
          );
          final filtered = _filterLocally(
            base.data,
            status: status,
            groupId: groupId,
            search: trimmedSearch,
          );
          return RosterPage(
            event: base.event,
            groups: base.groups,
            summary: base.summary,
            data: filtered,
            page: 1,
            perPage: filtered.length,
            total: filtered.length,
            hasMore: false,
            isFromCache: true,
            cachedAt: cached.cachedAt,
          );
        }
      }
      throw apiErr;
    }
  }

  Future<Registration> updateRegistration({
    required String registrationId,
    String? action, // 'check_in' | 'undo_check_in'
    bool updateGroupId = false,
    String? groupId,
    bool updateDeskNote = false,
    String? deskNote,
  }) async {
    final payload = <String, dynamic>{
      'action': ?action,
      if (updateGroupId) 'group_id': groupId,
      if (updateDeskNote)
        'desk_note': (deskNote == null || deskNote.trim().isEmpty)
            ? null
            : deskNote.trim().substring(0, deskNote.trim().length.clamp(0, 300)),
    };

    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '/registrations/$registrationId',
        data: payload,
      );
      final raw = response.data?['data'];
      if (raw is Map) {
        return Registration.fromJson(Map<String, dynamic>.from(raw));
      }
      throw const ServerException('Unexpected registration update response.');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Registration> createWalkIn({
    required String idOrSlug,
    required WalkInRequest request,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/events/$idOrSlug/walk-in',
        data: request.toJson(),
      );
      final raw = response.data?['data'];
      if (raw is Map) {
        return Registration.fromJson(Map<String, dynamic>.from(raw));
      }
      throw const ServerException('Unexpected walk-in response.');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  RosterPage _parseRosterResponse(
    Map<String, dynamic> body, {
    required int fallbackPage,
    required int fallbackPerPage,
  }) {
    final eventRaw = body['event'];
    final event = eventRaw is Map
        ? DetEvent.fromJson(Map<String, dynamic>.from(eventRaw))
        : null;

    final groupsRaw = body['groups'];
    final groups = groupsRaw is List
        ? groupsRaw
            .whereType<Map>()
            .map((g) => EventGroup.fromJson(Map<String, dynamic>.from(g)))
            .toList()
        : (event?.groups ?? const <EventGroup>[]);

    final summaryRaw = body['summary'];
    final summary = summaryRaw is Map
        ? RegistrationSummary.fromJson(Map<String, dynamic>.from(summaryRaw))
        : const RegistrationSummary(
            total: 0,
            checkedIn: 0,
            pending: 0,
            preReg: 0,
            walkIn: 0,
          );

    final dataRaw = body['data'];
    final items = dataRaw is List
        ? dataRaw
            .whereType<Map>()
            .map((r) => Registration.fromJson(Map<String, dynamic>.from(r)))
            .toList()
        : const <Registration>[];

    final meta = body['meta'] is Map
        ? Map<String, dynamic>.from(body['meta'] as Map)
        : const <String, dynamic>{};

    final page = (meta['page'] as num?)?.toInt() ??
        (meta['current_page'] as num?)?.toInt() ??
        fallbackPage;
    final perPage = (meta['per_page'] as num?)?.toInt() ?? fallbackPerPage;
    final total = (meta['total'] as num?)?.toInt() ?? items.length;
    final lastPage = (meta['last_page'] as num?)?.toInt() ??
        (perPage > 0 ? ((total + perPage - 1) ~/ perPage) : 1);

    return RosterPage(
      event: event,
      groups: groups,
      summary: summary,
      data: items,
      page: page,
      perPage: perPage,
      total: total,
      hasMore: page < lastPage,
    );
  }

  List<Registration> _filterLocally(
    List<Registration> all, {
    required RosterStatusFilter status,
    required String? groupId,
    required String search,
  }) {
    final q = search.toLowerCase();
    return all.where((r) {
      final matchesStatus = switch (status) {
        RosterStatusFilter.all => true,
        RosterStatusFilter.checkedIn => r.isCheckedIn,
        RosterStatusFilter.registered => !r.isCheckedIn,
        RosterStatusFilter.preReg => (r.source ?? '').toLowerCase() == 'pre_reg',
        RosterStatusFilter.walkIn => (r.source ?? '').toLowerCase() == 'walk_in',
      };
      if (!matchesStatus) return false;

      if (groupId != null && groupId.isNotEmpty) {
        if (groupId == 'unassigned') {
          if (r.groupId != null && r.groupId!.isNotEmpty) return false;
        } else if (r.groupId != groupId) {
          return false;
        }
      }

      if (q.isEmpty) return true;
      return r.fullName.toLowerCase().contains(q) ||
          (r.email ?? '').toLowerCase().contains(q) ||
          (r.organization ?? '').toLowerCase().contains(q) ||
          r.ticketCode.toLowerCase().contains(q);
    }).toList();
  }
}
