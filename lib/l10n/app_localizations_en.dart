// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ILCKL Scanner';

  @override
  String get navScan => 'Scan';

  @override
  String get navCheckIns => 'Check-Ins';

  @override
  String get navSettings => 'Settings';

  @override
  String get signInTitle => 'Sign In';

  @override
  String get authTabSupabase => 'ILCKL Login';

  @override
  String get authTabClerk => 'Clerk Sign-In';

  @override
  String get supabaseSignInSubtitle =>
      'Sign in with your ILCKL staff or admin account to access the check-in scanner.';

  @override
  String get clerkSignInSubtitle =>
      'Sign in with your staff or admin email using a one-time verification code.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signIn => 'Sign In';

  @override
  String get signOut => 'Sign Out';

  @override
  String get required => 'Required';

  @override
  String get sendCode => 'Send Code';

  @override
  String get resendCode => 'Resend Code';

  @override
  String get otpCodeLabel => 'Verification Code';

  @override
  String get otpCodeHint => '6-digit code sent to your email';

  @override
  String otpCodeSent(String email) {
    return 'Verification code sent to $email.';
  }

  @override
  String get verifyAndSignIn => 'Verify & Sign In';

  @override
  String get changeEmail => 'Change email';

  @override
  String get recheckAccess => 'Re-check Access';

  @override
  String get recheckCacheHint => 'Role updates take up to 60 seconds to sync.';

  @override
  String get switchAccount => 'Switch Account';

  @override
  String get roleRequiredTitle => 'Staff or Admin Role Required';

  @override
  String roleRequiredSubtitle(String email, String role) {
    return 'Signed in as $email (role: $role). Ask an ILCKL administrator to grant scanner access.';
  }

  @override
  String get roleMember => 'member';

  @override
  String get roleParticipant => 'participant';

  @override
  String get emailUnconfirmedTitle => 'Email Confirmation Required';

  @override
  String get emailUnconfirmedSubtitle =>
      'Confirm your email address before accessing the check-in scanner.';

  @override
  String get verificationFailedTitle => 'Unable to Verify Access';

  @override
  String get noEventsTitle => 'No events available';

  @override
  String get retry => 'Retry';

  @override
  String get clear => 'Clear';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String offlineBanner(String time) {
    return 'Offline mode — showing cached data from $time MYT';
  }

  @override
  String checkedInCountSummary(int checkedIn, int total) {
    return '$checkedIn / $total checked in';
  }

  @override
  String get searchHint => 'Search name, email, org, or PAR-XXXXXX';

  @override
  String get groupUnassigned => 'Unassigned';

  @override
  String get noCheckInsTitle => 'No checked-in participants yet';

  @override
  String get noCheckInsSubtitle =>
      'Scanned check-ins for this event will appear here.';

  @override
  String get loadMore => 'Load More';

  @override
  String get accommodationAlert => 'Accommodation';

  @override
  String get dietaryAlert => 'Dietary';

  @override
  String get scannerTitle => 'QR Check-In Scanner';

  @override
  String get cameraUnavailableTitle => 'Camera unavailable';

  @override
  String get cameraUnavailableSubtitle =>
      'Allow camera access in system settings or use the manual / barcode wedge input below.';

  @override
  String get manualCodeHint => 'Enter PAR-XXXXXX';

  @override
  String get verifyCode => 'Check In';

  @override
  String get torchTooltip => 'Toggle flashlight';

  @override
  String get switchCameraTooltip => 'Switch camera';

  @override
  String get scanSuccessTitle => 'Checked In';

  @override
  String get scanDuplicateTitle => 'Already Checked In';

  @override
  String get scanErrorTitle => 'Scan Failed';

  @override
  String selectedEventLabel(String title) {
    return 'Selected event: $title';
  }

  @override
  String checkedInAt(String time) {
    return 'Checked in at $time';
  }

  @override
  String get methodQr => 'QR HMAC';

  @override
  String get methodManual => 'Manual Code';

  @override
  String get groupLabel => 'Group';

  @override
  String get groupNone => 'None';

  @override
  String get deskNoteLabel => 'Desk Note';

  @override
  String get deskNoteHint => 'Optional note (max 300 characters)';

  @override
  String get savedSuccessfully => 'Changes saved.';

  @override
  String get undoCheckIn => 'Undo Check-In';

  @override
  String get checkIn => 'Check In';

  @override
  String get scanNext => 'Scan Next';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get accountSection => 'Account';

  @override
  String get notSignedIn => 'Not signed in';

  @override
  String get preferencesSection => 'Preferences';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System Default';

  @override
  String get languageEn => 'English';

  @override
  String get languageMs => 'Bahasa Melayu';

  @override
  String get themeLabel => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get soundFeedbackLabel => 'Audio Chimes';

  @override
  String get hapticFeedbackLabel => 'Haptic Vibration';

  @override
  String get wedgeModeLabel => 'Continuous Wedge Mode';

  @override
  String get wedgeModeSubtitle =>
      'Auto-refocus manual input for Bluetooth/USB barcode scanners.';

  @override
  String get clearCache => 'Clear Cached Data';

  @override
  String get cacheCleared => 'Offline cache cleared.';

  @override
  String get aboutSection => 'About';
}
