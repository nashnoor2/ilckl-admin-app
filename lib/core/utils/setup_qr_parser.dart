import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../config/app_env.dart';

class ParsedSetupQr {
  const ParsedSetupQr({
    required this.baseUrl,
    required this.token,
  });

  final String baseUrl;
  final String token;
}

/// Flexible parser for DET Event scanner device Setup QR codes:
/// 1. JSON object (`{"base_url": "...", "token": "detevt_..."}` / `baseUrl` / `api_key`)
/// 2. URI with query parameters (`?base_url=...&token=...`)
/// 3. Plain token string (`detevt_*`), falling back to [defaultBaseUrl]
class SetupQrParser {
  SetupQrParser._();

  static ParsedSetupQr? parse(
    String raw, {
    required String defaultBaseUrl,
    bool isDebug = kDebugMode,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    // 1. JSON payload
    if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map) {
          final token = (decoded['token'] ?? decoded['api_key'] ?? decoded['apiKey'])
              ?.toString()
              .trim();
          final rawBase = (decoded['base_url'] ?? decoded['baseUrl'] ?? decoded['url'])
              ?.toString()
              .trim();
          if (token == null || token.isEmpty) return null;
          final resolvedBase = (rawBase == null || rawBase.isEmpty)
              ? AppEnv.normalizeApiBaseUrl(defaultBaseUrl)
              : AppEnv.normalizeApiBaseUrl(rawBase);
          if (!AppEnv.isAllowedUrl(resolvedBase, isDebug: isDebug)) return null;
          return ParsedSetupQr(baseUrl: resolvedBase, token: token);
        }
      } catch (_) {
        return null;
      }
    }

    // 2. URI with query params
    if (trimmed.contains('://') || trimmed.contains('?')) {
      final uri = Uri.tryParse(trimmed);
      if (uri != null && uri.queryParameters.isNotEmpty) {
        final token = (uri.queryParameters['token'] ??
                uri.queryParameters['api_key'] ??
                uri.queryParameters['apiKey'])
            ?.trim();
        if (token != null && token.isNotEmpty) {
          final rawBase = (uri.queryParameters['base_url'] ??
                  uri.queryParameters['baseUrl'] ??
                  uri.queryParameters['url'])
              ?.trim();
          final fallbackOrigin = uri.scheme == 'https' || uri.scheme == 'http'
              ? '${uri.scheme}://${uri.authority}'
              : defaultBaseUrl;
          final resolvedBase = (rawBase == null || rawBase.isEmpty)
              ? AppEnv.normalizeApiBaseUrl(fallbackOrigin)
              : AppEnv.normalizeApiBaseUrl(rawBase);
          if (!AppEnv.isAllowedUrl(resolvedBase, isDebug: isDebug)) return null;
          return ParsedSetupQr(baseUrl: resolvedBase, token: token);
        }
      }
    }

    // 3. Plain detevt_* token
    if (trimmed.startsWith('detevt_') && trimmed.length > 10 && !trimmed.contains(' ')) {
      final resolvedBase = AppEnv.normalizeApiBaseUrl(defaultBaseUrl);
      if (!AppEnv.isAllowedUrl(resolvedBase, isDebug: isDebug)) return null;
      return ParsedSetupQr(baseUrl: resolvedBase, token: trimmed);
    }

    return null;
  }
}
