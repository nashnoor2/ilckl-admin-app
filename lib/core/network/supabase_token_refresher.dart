import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../storage/secure_token_store.dart';

/// Single-flight Supabase token refresher calling
/// `POST https://admin.ilckl.org.my/api/v1/auth/refresh`.
///
/// Ensures concurrent `401` responses from `det-event` issue only ONE refresh.
class SupabaseTokenRefresher {
  SupabaseTokenRefresher({
    required String authBaseUrl,
    required this.tokenStore,
    required this.onSessionExpired,
    HttpClientAdapter? httpClientAdapter,
  }) : _refreshDio = Dio(
          BaseOptions(
            baseUrl: authBaseUrl,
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
      final current = await tokenStore.readSupabaseTokens();
      final refreshToken = current.refreshToken;
      if (refreshToken == null || refreshToken.isEmpty) {
        await tokenStore.clearSupabaseTokens();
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
        await tokenStore.clearSupabaseTokens();
        onSessionExpired();
        completer.complete(null);
        return null;
      }

      await tokenStore.writeSupabaseTokens(
        accessToken: access,
        refreshToken: nextRefresh,
        expiresInSeconds: expiresIn,
        email: current.email,
      );
      completer.complete(access);
      return access;
    } catch (_) {
      await tokenStore.clearSupabaseTokens();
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
