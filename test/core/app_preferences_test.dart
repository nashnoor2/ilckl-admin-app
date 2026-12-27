import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/config/app_env.dart';
import 'package:ilckl_admin_app/core/storage/app_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('migrates legacy dev Clerk publishable key to live production key',
      () async {
    SharedPreferences.setMockInitialValues({
      'clerk_publishable_key': AppEnv.legacyDevClerkPublishableKey,
    });
    final prefs = await SharedPreferences.getInstance();
    final settings = AppPreferences(prefs).load();

    expect(settings.clerkPublishableKey, AppEnv.clerkDefaultPublishableKey);
    expect(
      prefs.getString('clerk_publishable_key'),
      AppEnv.clerkDefaultPublishableKey,
    );
  });

  test('preserves custom non-legacy Clerk publishable keys', () async {
    SharedPreferences.setMockInitialValues({
      'clerk_publishable_key': 'pk_test_custom_developer_key',
    });
    final prefs = await SharedPreferences.getInstance();
    final settings = AppPreferences(prefs).load();

    expect(settings.clerkPublishableKey, 'pk_test_custom_developer_key');
  });
}
