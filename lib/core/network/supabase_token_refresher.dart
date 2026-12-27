import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../storage/secure_token_store.dart';

/// Shared single-flight Supabase token refresher used by both `ilcklAdminDio`
/// (`admin.ilckl.org.my`) and `detEventDio` (`events.ilckl.org.my`) when the
/// active DET Event auth mode is `supabaseJwt`.
///
/// Ensures concurrent `401` responses across either backend trigger only ONE
/// `POST /api/v1/auth/refresh` request to `ilckl-admin`.
class SupabaseTokenRefresher {
  SupabaseTokenRefresher({
    required String ilcklAdminBaseUrl,
    required this.tokenStore,
    required this.onSessionExpired,
    HttpClientAdapter? httpClientAdapter,
  }) : _refreshDio = Dio(
          BaseOptions(
            baseUrl: ilcklAdminBaseUrl,
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 12),
            sendTimeout: const Duration(seconds: 12),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    if (httpClientAdapter != null) {
      _refreshDio.httpClientAdapter = httpClientAdapter;
    }
  }

  final Dio _refreshDio;
  final SecureTokenStore tokenStore;
  final VoidCallback onSessionExpired;

  Completer<String?>? _inFlight;

  Future<String?> refresh() async {
    final existing = _inFlight;
    if (existing != null) {
      return existing.future;
    }

    final completer = Completer<String?>();
    _inFlight = completer;

    try {
      final current = await tokenStore.readIlcklTokens();
      final refreshToken = current.refreshToken;
      if (refreshToken == null || refreshToken.isEmpty) {
        await tokenStore.clearIlcklTokens();
        onSessionExpired();
        completer.complete(null);
        return null;
      }

      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      final body = response.data;
      final access = body?['access_token']?.toString();
      final nextRefresh = body?['refresh_token']?.toString();
      final expiresIn = (body?['expires_in'] as num?)?.toInt() ?? 3600;

      if (access == null ||
          access.isEmpty ||
          nextRefresh == null ||
          nextRefresh.isEmpty) {
        await tokenStore.clearIlcklTokens();
        onSessionExpired();
        completer.complete(null);
        return null;
      }

      await tokenStore.writeIlcklTokens(
        accessToken: access,
        refreshToken: nextRefresh,
        expiresInSeconds: expiresIn,
        userId: current.userId,
        email: current.email,
      );
      completer.complete(access);
      return access;
    } catch (_) {
      await tokenStore.clearIlcklTokens();
      onSessionExpired();
      completer.complete(null);
      return null;
    } finally {
      _inFlight = null;
    }
  }

  void dispose() {
    _refreshDio.close();
  }
}
