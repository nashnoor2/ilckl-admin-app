/// Production-only configuration for ILCKL Check-In Scanner.
///
/// Zero local/emulator URLs, zero user-editable endpoints, and zero secrets.
class AppEnv {
  AppEnv._();

  static const String appVersion = '1.2.3';

  static const String detEventBaseUrl = 'https://events.ilckl.org.my/api/v1';
  static const String ilcklAuthBaseUrl = 'https://admin.ilckl.org.my/api/v1';

  /// Live production Clerk publishable key (client-safe public identifier).
  static const String clerkPublishableKey =
      'pk_live_Y2xlcmsuZXZlbnRzLmlsY2tsLm9yZy5teSQ';

  static const String organizationName =
      'Pertubuhan Kehidupan Berdikari OKU KL (ILCKL)';
  static const String organizationRegNo = 'PPM-007-14-09062026';
}
