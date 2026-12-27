import 'package:flutter/foundation.dart';

enum EnvironmentPreset {
  production,
  localIos,
  localAndroid,
  custom,
}

class AppEnv {
  AppEnv._();

  static const String detEventDefaultProd = String.fromEnvironment(
    'DET_EVENT_BASE_URL',
    defaultValue: 'https://events.ilckl.org.my/api/v1',
  );

  static const String ilcklAdminDefaultProd = String.fromEnvironment(
    'ILCKL_ADMIN_BASE_URL',
    defaultValue: 'https://admin.ilckl.org.my/api/v1',
  );

  static const String appVersion = '1.2.2';

  /// Client-safe public Supabase references (never embed `sb_secret_*`).
  /// Send `supabasePublishableKey` on `apikey` headers only, never as Bearer.
  static const String supabaseUrl = 'https://livhasrnuadbjbouflbi.supabase.co';
  static const String supabasePublishableKey =
      'sb_publishable_SYIclkWVxjkRQ2e-jvM7qg_9hHk7EZD';
  static const String supabaseJwtIssuer =
      'https://livhasrnuadbjbouflbi.supabase.co/auth/v1';

  /// Live production Clerk Frontend API & publishable key (client-safe;
  /// never embed `sk_*` secret keys).
  static const String clerkFrontendApi = 'https://clerk.events.ilckl.org.my';

  /// Previous development default — migrated automatically to
  /// [clerkDefaultPublishableKey] in [AppPreferences.load].
  static const String legacyDevClerkPublishableKey =
      'pk_test_c3F1YXJlLXRhcGlyLTYzNzYuY2xlcmsuYWNjb3VudHMuZGV2JA';

  static const String clerkDefaultPublishableKey = String.fromEnvironment(
    'CLERK_PUBLISHABLE_KEY',
    defaultValue: 'pk_live_Y2xlcmsuZXZlbnRzLmlsY2tsLm9yZy5teSQ',
  );

  static bool isClerkTestKey(String key) => key.trim().startsWith('pk_test_');
  static bool isValidClerkPublishableKey(String key) {
    final trimmed = key.trim();
    return trimmed.startsWith('pk_test_') || trimmed.startsWith('pk_live_');
  }

  static const String detEventLocalIos = 'http://localhost:8417/api/v1';
  static const String detEventLocalAndroid = 'http://10.0.2.2:8417/api/v1';

  static const String ilcklAdminLocalIos = 'http://localhost:8485/api/v1';
  static const String ilcklAdminLocalAndroid = 'http://10.0.2.2:8485/api/v1';

  static const String organizationName = 'Pertubuhan Kehidupan Berdikari OKU KL (ILCKL)';
  static const String organizationRegNo = 'PPM-007-14-09062026';

  static String detEventUrlForPreset(EnvironmentPreset preset, {String? customUrl}) {
    return switch (preset) {
      EnvironmentPreset.production => normalizeApiBaseUrl(detEventDefaultProd),
      EnvironmentPreset.localIos => detEventLocalIos,
      EnvironmentPreset.localAndroid => detEventLocalAndroid,
      EnvironmentPreset.custom => normalizeApiBaseUrl(customUrl ?? detEventDefaultProd),
    };
  }

  static String ilcklAdminUrlForPreset(EnvironmentPreset preset, {String? customUrl}) {
    return switch (preset) {
      EnvironmentPreset.production => normalizeApiBaseUrl(ilcklAdminDefaultProd),
      EnvironmentPreset.localIos => ilcklAdminLocalIos,
      EnvironmentPreset.localAndroid => ilcklAdminLocalAndroid,
      EnvironmentPreset.custom => normalizeApiBaseUrl(customUrl ?? ilcklAdminDefaultProd),
    };
  }

  /// Accepts either a bare origin (`https://events.ilckl.org.my`) or a full
  /// API base (`https://events.ilckl.org.my/api/v1/`) and normalizes to
  /// `<origin>[<path>]/api/v1` with no trailing slash.
  static String normalizeApiBaseUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';

    var candidate = trimmed;
    if (!candidate.contains('://')) {
      candidate = 'https://$candidate';
    }

    final uri = Uri.tryParse(candidate);
    if (uri == null || uri.host.isEmpty) {
      return '';
    }

    var path = uri.path;
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }

    if (!path.endsWith('/api/v1')) {
      if (path.endsWith('/api')) {
        path = '$path/v1';
      } else {
        path = '$path/api/v1';
      }
    }

    final normalized = uri.replace(path: path, query: null, fragment: null).toString();
    return normalized.endsWith('?') ? normalized.substring(0, normalized.length - 1) : normalized;
  }

  static bool isLocalHost(String host) {
    final lower = host.toLowerCase();
    return lower == 'localhost' || lower == '127.0.0.1' || lower == '10.0.2.2';
  }

  /// Release builds disallow non-localhost cleartext HTTP.
  static bool isAllowedUrl(String rawUrl, {bool isDebug = kDebugMode}) {
    final normalized = normalizeApiBaseUrl(rawUrl);
    if (normalized.isEmpty) return false;
    final uri = Uri.tryParse(normalized);
    if (uri == null || uri.host.isEmpty) return false;
    if (uri.scheme == 'https') return true;
    if (uri.scheme == 'http') {
      return isDebug || isLocalHost(uri.host);
    }
    return false;
  }
}
