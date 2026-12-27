import 'package:clerk_auth/clerk_auth.dart' show ClerkError, ClerkErrorCode;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/features/setup/data/clerk_event_auth_service.dart';

void main() {
  test('formatClerkError returns server argument instead of raw {arg} template',
      () {
    const error = ClerkError(
      code: ClerkErrorCode.serverErrorResponse,
      message: '{arg} (ERROR RECEIVED FROM SERVER)',
      argument: "Couldn't find your account.",
    );
    expect(formatClerkError(error), "Couldn't find your account.");
  });

  test('formatClerkError falls back to toString when argument is null or blank',
      () {
    const error = ClerkError(
      code: ClerkErrorCode.noSessionTokenRetrieved,
      message: 'Verification incomplete. Please double-check the code and retry.',
    );
    expect(
      formatClerkError(error),
      'Verification incomplete. Please double-check the code and retry.',
    );
  });
}
