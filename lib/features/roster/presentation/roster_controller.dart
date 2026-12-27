import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/roster_repository.dart';
import '../domain/models/registration_models.dart';

final rosterRepositoryProvider = Provider<RosterRepository>((ref) {
  return RosterRepository(
    dio: ref.watch(detEventDioProvider),
    cacheStore: ref.watch(jsonCacheStoreProvider),
  );
});

class RosterState {
  const RosterState({
    required this.page,
    required this.selectedGroupId,
    required this.searchQuery,
    this.isLoadingMore = false,
  });

  final RosterPage page;
  final String? selectedGroupId; // null = all, 'unassigned', or group id
  final String searchQuery;
  final bool isLoadingMore;

  RosterState copyWith({
    RosterPage? page,
    String? Function()? selectedGroupId,
    String? searchQuery,
    bool? isLoadingMore,
  }) {
    return RosterState(
      page: page ?? this.page,
      selectedGroupId:
          selectedGroupId != null ? selectedGroupId() : this.selectedGroupId,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final rosterControllerProvider =
    AsyncNotifierProvider.family<RosterController, RosterState, String>(
  RosterController.new,
);

class RosterController extends AsyncNotifier<RosterState> {
  RosterController(this.idOrSlug);

  final String idOrSlug;
  String? _groupId;
  String _search = '';
  Timer? _searchDebounce;

  @override
  Future<RosterState> build() async {
    ref.onDispose(() => _searchDebounce?.cancel());
    final page = await ref.watch(rosterRepositoryProvider).fetchCheckedIn(
          idOrSlug: idOrSlug,
          groupId: _groupId,
          search: _search,
          page: 1,
        );
    return RosterState(
      page: page,
      selectedGroupId: _groupId,
      searchQuery: _search,
    );
  }

  Future<void> refresh({bool silent = false}) async {
    final current = state.value;
    if (!silent || current == null) {
      state = const AsyncLoading();
    }

    try {
      final page = await ref.read(rosterRepositoryProvider).fetchCheckedIn(
            idOrSlug: idOrSlug,
            groupId: _groupId,
            search: _search,
            page: 1,
          );
      state = AsyncData(
        RosterState(
          page: page,
          selectedGroupId: _groupId,
          searchQuery: _search,
        ),
      );
    } catch (e, st) {
      if (silent && current != null) {
        state = AsyncData(current);
      } else {
        state = AsyncError(e, st);
      }
    }
  }

  Future<void> setGroupFilter(String? groupId) async {
    _groupId = groupId;
    await refresh();
  }

  void setSearchQuery(String query) {
    _search = query;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      refresh(silent: state.hasValue);
    });
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.isLoadingMore || !current.page.hasMore) {
      return;
    }
    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final nextPage = await ref.read(rosterRepositoryProvider).fetchCheckedIn(
            idOrSlug: idOrSlug,
            groupId: _groupId,
            search: _search,
            page: current.page.page + 1,
          );
      final combined = RosterPage(
        event: nextPage.event ?? current.page.event,
        groups: nextPage.groups.isNotEmpty ? nextPage.groups : current.page.groups,
        summary: nextPage.summary,
        data: [...current.page.data, ...nextPage.data],
        page: nextPage.page,
        perPage: nextPage.perPage,
        total: nextPage.total,
        hasMore: nextPage.hasMore,
      );
      state = AsyncData(current.copyWith(page: combined, isLoadingMore: false));
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }
}
