import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/secure_token_store.dart';
import '../domain/models/member_models.dart';

class IlcklMembershipRepository {
  IlcklMembershipRepository({
    required this.dio,
    required this.tokenStore,
  });

  final Dio dio;
  final SecureTokenStore tokenStore;

  Future<List<MembershipType>> fetchMembershipTypes() async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/membership-types',
        options: Options(extra: const {'skipAuth': true}),
      );
      final raw = response.data?['data'];
      if (raw is List) {
        return raw
            .whereType<Map>()
            .map((e) => MembershipType.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return const [];
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<({Member member, String message})> submitApplication(
    MemberApplicationRequest request,
  ) async {
    try {
      // Attaches Bearer token automatically if user is currently signed in.
      final response = await dio.post<Map<String, dynamic>>(
        '/applications',
        data: request.toJson(),
      );
      final data = response.data?['data'];
      final message = (response.data?['message'] ??
              'Application submitted and pending approval.')
          .toString();
      if (data is Map) {
        return (
          member: Member.fromJson(Map<String, dynamic>.from(data)),
          message: message,
        );
      }
      throw const ServerException('Unexpected application response format.');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<IlcklSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'email': email.trim().toLowerCase(),
          'password': password,
        },
        options: Options(extra: const {'skipAuth': true}),
      );
      final session = IlcklSession.fromLoginJson(response.data ?? const {});
      await tokenStore.writeIlcklTokens(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        expiresInSeconds: session.expiresIn,
        userId: session.user.id,
        email: session.user.email,
      );
      return session;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> logout() async {
    try {
      await dio.post<Map<String, dynamic>>(
        '/auth/logout',
        options: Options(extra: const {'skipRefresh': true}),
      );
    } on DioException catch (_) {
      // Always clear local credentials even if server revoke fails/expires.
    } finally {
      await tokenStore.clearIlcklTokens();
    }
  }

  Future<Member> fetchMe() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/me');
      final raw = response.data?['data'];
      if (raw is Map) {
        return Member.fromJson(Map<String, dynamic>.from(raw));
      }
      throw const ServerException('Unexpected profile response format.');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Member> updateMe(MemberProfileUpdateRequest request) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '/me',
        data: request.toAllowlistedJson(),
      );
      final raw = response.data?['data'];
      if (raw is Map) {
        return Member.fromJson(Map<String, dynamic>.from(raw));
      }
      throw const ServerException('Unexpected profile update response format.');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<MembershipCard> fetchCard() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/me/card');
      final raw = response.data?['data'];
      if (raw is Map) {
        return MembershipCard.fromJson(Map<String, dynamic>.from(raw));
      }
      throw const ServerException('Unexpected digital card response format.');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
