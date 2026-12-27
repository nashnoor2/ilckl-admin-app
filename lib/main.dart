import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/app_router.dart';
import 'core/providers/core_providers.dart';
import 'core/storage/app_preferences.dart';
import 'core/storage/secure_token_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final tokenStore = SecureTokenStore();
  String? existingDetToken;
  try {
    existingDetToken = await tokenStore.readDetEventToken();
  } catch (_) {
    existingDetToken = null;
  }

  final initialRoute = (existingDetToken != null && existingDetToken.isNotEmpty)
      ? '/events'
      : '/setup';

  runApp(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
        secureTokenStoreProvider.overrideWithValue(tokenStore),
        initialRouteProvider.overrideWithValue(initialRoute),
      ],
      child: const IlcklAdminApp(),
    ),
  );
}
