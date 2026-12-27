import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../storage/secure_token_store.dart';

/// Builds a Dio client exclusively for `det-event` (`events.ilckl.org.my/api/v1`).
/// Isolated from `ilcklAdminDio` so `detevt_*` API keys never leak cross-host.
Dio createDetEventDio({
  required String baseUrl,
  required Future<String?> Function() tokenProvider,
  HttpClientAdapter? httpClientAdapter,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  if (httpClientAdapter != null) {
    dio.httpClientAdapter = httpClientAdapter;
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenProvider();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        } else {
          options.headers.remove('Authorization');
        }
        handler.next(options);
      },
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(_RedactedDebugLogInterceptor(label: 'DET-EVENT'));
  }

  return dio;
}

/// Builds a Dio client exclusively for `ilckl-admin` (`admin.ilckl.org.my/api/v1`)
/// with a single-flight JWT refresh interceptor (`Completer` lock).
Dio createIlcklAdminDio({
  required String baseUrl,
  required SecureTokenStore tokenStore,
  required VoidCallback onSessionExpired,
  HttpClientAdapter? httpClientAdapter,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  // Separate bare Dio avoids recursion during `/auth/refresh`.
  final refreshDio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
      sendTimeout: const Duration(seconds: 12),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  if (httpClientAdapter != null) {
    dio.httpClientAdapter = httpClientAdapter;
    refreshDio.httpClientAdapter = httpClientAdapter;
  }

  dio.interceptors.add(
    SingleFlightRefreshInterceptor(
      dio: dio,
      refreshDio: refreshDio,
      tokenStore: tokenStore,
      onSessionExpired: onSessionExpired,
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(_RedactedDebugLogInterceptor(label: 'ILCKL-ADMIN'));
  }

  return dio;
}

class SingleFlightRefreshInterceptor extends Interceptor {
  SingleFlightRefreshInterceptor({
    required this.dio,
    required this.refreshDio,
    required this.tokenStore,
    required this.onSessionExpired,
  });

  final Dio dio;
  final Dio refreshDio;
  final SecureTokenStore tokenStore;
  final VoidCallback onSessionExpired;

  Completer<String?>? _refreshInFlight;

  bool _isAuthEndpoint(String path) {
    return path.endsWith('/auth/login') ||
        path.endsWith('/auth/refresh') ||
        path.endsWith('/auth/logout');
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] == true) {
      handler.next(options);
      return;
    }

    final existingHeader = options.headers['Authorization'];
    if (existingHeader == null) {
      final tokens = await tokenStore.readIlcklTokens();
      if (tokens.accessToken != null && tokens.accessToken!.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final options = err.requestOptions;

    if (status != 401 ||
        options.extra['_retried'] == true ||
        options.extra['skipRefresh'] == true ||
        _isAuthEndpoint(options.path)) {
      handler.next(err);
      return;
    }

    final newAccessToken = await _refreshSingleFlight();
    if (newAccessToken == null || newAccessToken.isEmpty) {
      handler.next(err);
      return;
    }

    try {
      final retryOptions = options.copyWith(
        headers: {
          ...options.headers,
          'Authorization': 'Bearer $newAccessToken',
        },
        extra: {
          ...options.extra,
          '_retried': true,
        },
      );
      final response = await dio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryErr) {
      handler.next(retryErr);
    }
  }

  Future<String?> _refreshSingleFlight() async {
    final inFlight = _refreshInFlight;
    if (inFlight != null) {
      return inFlight.future;
    }

    final completer = Completer<String?>();
    _refreshInFlight = completer;

    try {
      final current = await tokenStore.readIlcklTokens();
      final refreshToken = current.refreshToken;
      if (refreshToken == null || refreshToken.isEmpty) {
        await tokenStore.clearIlcklTokens();
        onSessionExpired();
        completer.complete(null);
        return null;
      }

      final response = await refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      final body = response.data;
      final access = body?['access_token']?.toString();
      final nextRefresh = body?['refresh_token']?.toString();
      final expiresIn = (body?['expires_in'] as num?)?.toInt() ?? 3600;

      if (access == null || access.isEmpty || nextRefresh == null || nextRefresh.isEmpty) {
        await tokenStore.clearIlcklTokens();
        onSessionExpired();
        completer.complete(null);
        return null;
      }

      await tokenStore.writeIlcklTokens(
        accessToken: access,
        refreshToken: nextRefresh,
        expiresInSeconds: expiresIn,
      );
      completer.complete(access);
      return access;
    } catch (_) {
      await tokenStore.clearIlcklTokens();
      onSessionExpired();
      completer.complete(null);
      return null;
    } finally {
      _refreshInFlight = null;
    }
  }
}

class _RedactedDebugLogInterceptor extends Interceptor {
  _RedactedDebugLogInterceptor({required this.label});

  final String label;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final hasAuth = options.headers.containsKey('Authorization');
    debugPrint('[$label] → ${options.method} ${options.uri} (auth=$hasAuth)');
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    debugPrint(
      '[$label] ← ${response.statusCode} ${response.requestOptions.method} ${response.requestOptions.path}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint(
      '[$label] ✕ ${err.response?.statusCode ?? err.type.name} ${err.requestOptions.method} ${err.requestOptions.path}',
    );
    handler.next(err);
  }
}
