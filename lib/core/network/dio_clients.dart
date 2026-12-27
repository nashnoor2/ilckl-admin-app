import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../features/setup/domain/event_auth_provider.dart';
import 'supabase_token_refresher.dart';

/// Builds a Dio client exclusively for `det-event` (`events.ilckl.org.my/api/v1`).
///
/// - Sends the Bearer JWT for the active [EventAuthMode] (`supabaseJwt` or `clerkJwt`).
/// - On `401` in `supabaseJwt` mode, refreshes once via [supabaseRefresher].
/// - Never refreshes on `403`, and never touches Supabase tokens in `clerkJwt` mode.
Dio createDetEventDio({
  required String baseUrl,
  required Future<EventAuthMode?> Function() authModeProvider,
  required Future<String?> Function(EventAuthMode mode) tokenProvider,
  SupabaseTokenRefresher? supabaseRefresher,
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
    _DetEventAuthInterceptor(
      dio: dio,
      authModeProvider: authModeProvider,
      tokenProvider: tokenProvider,
      supabaseRefresher: supabaseRefresher,
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(_RedactedDebugLogInterceptor(label: 'DET-EVENT'));
  }

  return dio;
}

class _DetEventAuthInterceptor extends Interceptor {
  _DetEventAuthInterceptor({
    required this.dio,
    required this.authModeProvider,
    required this.tokenProvider,
    required this.supabaseRefresher,
  });

  final Dio dio;
  final Future<EventAuthMode?> Function() authModeProvider;
  final Future<String?> Function(EventAuthMode mode) tokenProvider;
  final SupabaseTokenRefresher? supabaseRefresher;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final mode = await authModeProvider();
    options.extra['_detAuthMode'] = mode;
    if (mode != null && options.extra['skipAuth'] != true) {
      final token = await tokenProvider(mode);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      } else {
        options.headers.remove('Authorization');
      }
    } else if (options.extra['skipAuth'] == true) {
      options.headers.remove('Authorization');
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
    final mode = options.extra['_detAuthMode'] as EventAuthMode?;

    if (status != 401 ||
        mode != EventAuthMode.supabaseJwt ||
        supabaseRefresher == null ||
        options.extra['_retried'] == true ||
        options.extra['skipRefresh'] == true) {
      handler.next(err);
      return;
    }

    final newAccessToken = await supabaseRefresher!.refresh();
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
