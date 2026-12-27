import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/app_router.dart';
import 'core/providers/core_providers.dart';
import 'core/storage/app_preferences.dart';
import 'core/storage/secure_token_store.dart';
import 'features/setup/data/clerk_event_auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final tokenStore = SecureTokenStore();
  final clerkService = ClerkEventAuthService.createDefault();
  var hasSupabaseSession = false;
  var hasClerkSession = false;
  try {
    final tokens = await tokenStore.readSupabaseTokens();
    hasSupabaseSession = tokens.hasAccessToken;
    hasClerkSession = await clerkService.hasPersistedClient();
  } catch (_) {
    hasSupabaseSession = false;
    hasClerkSession = false;
  }

  final initialRoute =
      (hasSupabaseSession || hasClerkSession) ? '/scan' : '/login';

  runApp(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
        secureTokenStoreProvider.overrideWithValue(tokenStore),
        clerkEventAuthServiceProvider.overrideWithValue(clerkService),
        initialRouteProvider.overrideWithValue(initialRoute),
      ],
      child: const IlcklScannerApp(),
    ),
  );
}
