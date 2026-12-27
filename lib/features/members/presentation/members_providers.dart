import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../data/ilckl_membership_repository.dart';
import '../data/member_admin_repository.dart';
import '../domain/models/member_models.dart';

final ilcklMembershipRepositoryProvider =
    Provider<IlcklMembershipRepository>((ref) {
  return IlcklMembershipRepository(
    dio: ref.watch(ilcklAdminDioProvider),
    tokenStore: ref.watch(secureTokenStoreProvider),
  );
});

final memberAdminRepositoryProvider = Provider<MemberAdminRepository>((ref) {
  final useMock = ref.watch(
    appSettingsProvider.select((s) => s.effectiveMockMemberAdmin),
  );
  if (kDebugMode && useMock) {
    return FakeMemberAdminRepository();
  }
  return const PendingMemberAdminRepository();
});

final membershipTypesProvider =
    FutureProvider<List<MembershipType>>((ref) {
  return ref.watch(ilcklMembershipRepositoryProvider).fetchMembershipTypes();
});

enum IlcklAuthStatus { unauthenticated, authenticated, noLinkedMember }

class IlcklAuthState {
  const IlcklAuthState({
    required this.status,
    this.email,
    this.member,
    this.sessionExpired = false,
  });

  final IlcklAuthStatus status;
  final String? email;
  final Member? member;
  final bool sessionExpired;

  bool get isSignedIn => status != IlcklAuthStatus.unauthenticated;
}

final ilcklAuthControllerProvider =
    AsyncNotifierProvider<IlcklAuthController, IlcklAuthState>(
  IlcklAuthController.new,
);

class IlcklAuthController extends AsyncNotifier<IlcklAuthState> {
  @override
  Future<IlcklAuthState> build() async {
    ref.listen<int>(ilcklSessionExpiredSignalProvider, (prev, next) {
      if (prev != null && next > prev) {
        state = const AsyncData(
          IlcklAuthState(
            status: IlcklAuthStatus.unauthenticated,
            sessionExpired: true,
          ),
        );
      }
    });

    final tokens = await ref.read(secureTokenStoreProvider).readIlcklTokens();
    if (!tokens.hasAccessToken) {
      return const IlcklAuthState(status: IlcklAuthStatus.unauthenticated);
    }

    try {
      final member =
          await ref.read(ilcklMembershipRepositoryProvider).fetchMe();
      return IlcklAuthState(
        status: IlcklAuthStatus.authenticated,
        email: member.email,
        member: member,
      );
    } on NotFoundException {
      return const IlcklAuthState(status: IlcklAuthStatus.noLinkedMember);
    } on UnauthorizedException {
      await ref.read(secureTokenStoreProvider).clearIlcklTokens();
      return const IlcklAuthState(
        status: IlcklAuthStatus.unauthenticated,
        sessionExpired: true,
      );
    } catch (_) {
      return const IlcklAuthState(status: IlcklAuthStatus.unauthenticated);
    }
  }

  Future<void> login(String email, String password) async {
    final session = await ref
        .read(ilcklMembershipRepositoryProvider)
        .login(email: email, password: password);
    if (session.member == null) {
      state = AsyncData(
        IlcklAuthState(
          status: IlcklAuthStatus.noLinkedMember,
          email: session.user.email,
        ),
      );
    } else {
      state = AsyncData(
        IlcklAuthState(
          status: IlcklAuthStatus.authenticated,
          email: session.user.email,
          member: session.member,
        ),
      );
    }
    // Automatically switch DET Event to the same Supabase JWT.
    await ref.read(detEventSessionProvider.notifier).activateSupabaseSession(
          userId: session.user.id,
          email: session.user.email,
        );
  }

  Future<void> refreshProfile() async {
    try {
      final member =
          await ref.read(ilcklMembershipRepositoryProvider).fetchMe();
      state = AsyncData(
        IlcklAuthState(
          status: IlcklAuthStatus.authenticated,
          email: member.email,
          member: member,
        ),
      );
    } on NotFoundException {
      final prevEmail = state.value?.email;
      state = AsyncData(
        IlcklAuthState(
          status: IlcklAuthStatus.noLinkedMember,
          email: prevEmail,
        ),
      );
    }
  }

  Future<Member> updateProfile(MemberProfileUpdateRequest request) async {
    final updated = await ref
        .read(ilcklMembershipRepositoryProvider)
        .updateMe(request);
    state = AsyncData(
      IlcklAuthState(
        status: IlcklAuthStatus.authenticated,
        email: updated.email,
        member: updated,
      ),
    );
    return updated;
  }

  Future<void> logout() async {
    await ref.read(ilcklMembershipRepositoryProvider).logout();
    await ref.read(detEventSessionProvider.notifier).onSupabaseSignedOut();
    state = const AsyncData(
      IlcklAuthState(status: IlcklAuthStatus.unauthenticated),
    );
  }
}

final memberCardProvider = FutureProvider<MembershipCard>((ref) {
  return ref.watch(ilcklMembershipRepositoryProvider).fetchCard();
});
