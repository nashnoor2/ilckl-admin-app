import 'package:dio/dio.dart';

import '../../../core/config/app_env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/secure_token_store.dart';

/// Minimal Supabase authentication client calling ILCKL's production auth
/// endpoints (`/auth/login`, `/auth/logout`) without pulling in extra SDKs.
class SupabaseAuthService {
  SupabaseAuthService({
    required this.tokenStore,
    HttpClientAdapter? httpClientAdapter,
  }) : _dio = Dio(
          BaseOptions(
            baseUrl: AppEnv.ilcklAuthBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    if (httpClientAdapter != null) {
      _dio.httpClientAdapter = httpClientAdapter;
    }
  }

  final Dio _dio;
  final SecureTokenStore tokenStore;

  Future<String> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'email': email.trim().toLowerCase(),
          'password': password,
        },
      );
      final body = response.data ?? const {};
      final accessToken = (body['access_token'] ?? '').toString();
      final refreshToken = (body['refresh_token'] ?? '').toString();
      final expiresIn = (body['expires_in'] as num?)?.toInt() ?? 3600;
      final userEmail =
          ((body['user'] as Map?)?['email'] ?? email).toString().trim();

      if (accessToken.isEmpty || refreshToken.isEmpty) {
        throw const ServerException('Invalid sign-in response from server.');
      }

      await tokenStore.writeSupabaseTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresInSeconds: expiresIn,
        email: userEmail,
      );
      return userEmail;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> logout() async {
    try {
      final tokens = await tokenStore.readSupabaseTokens();
      if (tokens.hasAccessToken) {
        await _dio.post<Map<String, dynamic>>(
          '/auth/logout',
          options: Options(
            headers: {'Authorization': 'Bearer ${tokens.accessToken}'},
          ),
        );
      }
    } on DioException catch (_) {
      // Always clear local credentials even if server revoke fails/expires.
    } finally {
      await tokenStore.clearSupabaseTokens();
    }
  }

  void dispose() {
    _dio.close();
  }
}
