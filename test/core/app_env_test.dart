import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/config/app_env.dart';

void main() {
  test('AppEnv uses production HTTPS endpoints and live Clerk publishable key', () {
    expect(AppEnv.appVersion, '1.2.3');
    expect(AppEnv.detEventBaseUrl, startsWith('https://'));
    expect(AppEnv.detEventBaseUrl, 'https://events.ilckl.org.my/api/v1');
    expect(AppEnv.ilcklAuthBaseUrl, startsWith('https://'));
    expect(AppEnv.ilcklAuthBaseUrl, 'https://admin.ilckl.org.my/api/v1');
    expect(AppEnv.clerkPublishableKey, startsWith('pk_live_'));
    expect(AppEnv.clerkPublishableKey, isNot(contains('sk_')));
  });
}
