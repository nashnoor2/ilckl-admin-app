import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/config/app_env.dart';

void main() {
  group('AppEnv.normalizeApiBaseUrl', () {
    test('appends /api/v1 to bare production origins', () {
      expect(
        AppEnv.normalizeApiBaseUrl('https://events.ilckl.org.my'),
        'https://events.ilckl.org.my/api/v1',
      );
      expect(
        AppEnv.normalizeApiBaseUrl('https://admin.ilckl.org.my/'),
        'https://admin.ilckl.org.my/api/v1',
      );
    });

    test('preserves existing /api/v1 and strips trailing slashes', () {
      expect(
        AppEnv.normalizeApiBaseUrl('https://events.ilckl.org.my/api/v1///'),
        'https://events.ilckl.org.my/api/v1',
      );
      expect(
        AppEnv.normalizeApiBaseUrl('http://localhost:8417/api'),
        'http://localhost:8417/api/v1',
      );
    });

    test('adds https scheme when missing', () {
      expect(
        AppEnv.normalizeApiBaseUrl('events.ilckl.org.my'),
        'https://events.ilckl.org.my/api/v1',
      );
    });
  });

  group('AppEnv.isAllowedUrl', () {
    test('enforces HTTPS for non-localhost in release builds', () {
      expect(
        AppEnv.isAllowedUrl('https://events.ilckl.org.my', isDebug: false),
        isTrue,
      );
      expect(
        AppEnv.isAllowedUrl('http://events.ilckl.org.my', isDebug: false),
        isFalse,
      );
      expect(
        AppEnv.isAllowedUrl('http://localhost:8417', isDebug: false),
        isTrue,
      );
      expect(
        AppEnv.isAllowedUrl('http://10.0.2.2:8417', isDebug: false),
        isTrue,
      );
    });

    test('allows http in debug builds', () {
      expect(
        AppEnv.isAllowedUrl('http://192.168.1.10:8417', isDebug: true),
        isTrue,
      );
    });
  });
}
