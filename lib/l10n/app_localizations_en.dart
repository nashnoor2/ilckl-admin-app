// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ILCKL Admin';

  @override
  String get navEvents => 'Events';

  @override
  String get navScan => 'Scan';

  @override
  String get navMembers => 'Members';

  @override
  String get navSettings => 'Settings';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get clear => 'Clear';

  @override
  String get search => 'Search';

  @override
  String get loading => 'Loading…';

  @override
  String get optional => 'Optional';

  @override
  String get required => 'Required';

  @override
  String offlineBanner(String time) {
    return 'Offline mode — showing cached data from $time MYT';
  }

  @override
  String get setupTitle => 'Connection Setup';

  @override
  String get setupSubtitle =>
      'Connect this device to DET Event using a revocable desk API key (detevt_*) or scan a Setup QR code.';

  @override
  String get setupPresetLabel => 'Environment';

  @override
  String get presetProduction => 'Production';

  @override
  String get presetLocalIos => 'Local (iOS)';

  @override
  String get presetLocalAndroid => 'Local (Android)';

  @override
  String get presetCustom => 'Custom';

  @override
  String get baseUrlLabel => 'DET Event Base URL';

  @override
  String get baseUrlHint => 'https://events.ilckl.org.my';

  @override
  String get apiKeyLabel => 'Scanner API Key (detevt_*)';

  @override
  String get apiKeyHint => 'detevt_...';

  @override
  String get pasteKey => 'Paste';

  @override
  String get scanSetupQr => 'Scan Setup QR';

  @override
  String get scanSetupQrHint =>
      'Point camera at a Setup QR containing JSON, URI params, or a detevt_* key.';

  @override
  String get setupQrInvalid => 'Unrecognized Setup QR code or insecure URL.';

  @override
  String get verifyAndConnect => 'Verify & Connect';

  @override
  String get skipToPublicEvents => 'Skip to Public Events';

  @override
  String get openIlcklLogin => 'Open ILCKL Membership Login';

  @override
  String get httpsRequiredError =>
      'Release builds require HTTPS for non-localhost URLs.';

  @override
  String connectionSuccess(int count) {
    return 'Connected! Found $count event(s).';
  }

  @override
  String get eventsTitle => 'DET Events';

  @override
  String get eventDayBannerTitle => 'Event Day Active';

  @override
  String get openScanner => 'Open Scanner';

  @override
  String get noEventsTitle => 'No events available';

  @override
  String get noEventsSubtitle =>
      'Pull to refresh or check your DET Event server connection.';

  @override
  String get phaseBefore => 'Upcoming';

  @override
  String get phaseDuring => 'Event Day';

  @override
  String get phaseAfter => 'Ended';

  @override
  String get preRegOpen => 'Pre-reg Open';

  @override
  String get walkInOpen => 'Walk-in Open';

  @override
  String get tabRoster => 'Roster';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabAudit => 'Audit Logs';

  @override
  String get scopeLockedTitle => 'Additional scope required';

  @override
  String get scopeLockedStats =>
      'This desk API key lacks the stats:read scope or admin role.';

  @override
  String get scopeLockedAudit =>
      'This desk API key lacks the audit:read scope or admin role.';

  @override
  String get noAuditLogs => 'No audit logs found.';

  @override
  String get kpiTotal => 'Total';

  @override
  String get kpiCheckedIn => 'Checked In';

  @override
  String get kpiPending => 'Pending';

  @override
  String get kpiPreReg => 'Pre-Reg';

  @override
  String get kpiWalkIn => 'Walk-In';

  @override
  String get filterAll => 'All';

  @override
  String get filterCheckedIn => 'Checked In';

  @override
  String get filterRegistered => 'Pending';

  @override
  String get filterPreReg => 'Pre-Reg';

  @override
  String get filterWalkIn => 'Walk-In';

  @override
  String get groupUnassigned => 'Unassigned';

  @override
  String get rosterSearchHint => 'Search name, email, org, or PAR-XXXXXX';

  @override
  String get rosterEmpty => 'No participants match your filter.';

  @override
  String get rosterNeedsAuthTitle => 'Connect Scanner Key';

  @override
  String get rosterNeedsAuthSubtitle =>
      'Viewing participant rosters requires a detevt_* API key with registrations:read scope.';

  @override
  String get accommodationAlert => 'Accommodation';

  @override
  String get dietaryAlert => 'Dietary';

  @override
  String get checkIn => 'Check In';

  @override
  String get undoCheckIn => 'Undo Check-In';

  @override
  String get deskNoteLabel => 'Desk Note';

  @override
  String get deskNoteHint => 'Optional note (max 300 characters)';

  @override
  String get groupLabel => 'Group';

  @override
  String get groupNone => 'None';

  @override
  String get savedSuccessfully => 'Changes saved.';

  @override
  String get walkInTitle => 'Quick Walk-In';

  @override
  String get walkInAction => 'Walk-In';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get emailLabel => 'Email';

  @override
  String get phoneLabel => 'Phone Number';

  @override
  String get organizationLabel => 'Organization';

  @override
  String get roleTitleLabel => 'Role / Title';

  @override
  String get accessibilityNeedsLabel => 'Accessibility Needs';

  @override
  String get dietaryRequirementsLabel => 'Dietary Requirements';

  @override
  String get checkInNowLabel => 'Check in immediately';

  @override
  String get submitWalkIn => 'Register Walk-In';

  @override
  String get walkInSuccessTitle => 'Walk-In Registered';

  @override
  String get registerAnother => 'Register Another';

  @override
  String get scannerTitle => 'QR Check-In Scanner';

  @override
  String get selectEvent => 'Select Event';

  @override
  String get noEventSelected => 'Choose an event before scanning tickets.';

  @override
  String get manualCodeHint => 'Enter PAR-XXXXXX';

  @override
  String get verifyCode => 'Check In';

  @override
  String get torchTooltip => 'Toggle flashlight';

  @override
  String get switchCameraTooltip => 'Switch camera';

  @override
  String get cameraUnavailableTitle => 'Camera unavailable';

  @override
  String get cameraUnavailableSubtitle =>
      'Allow camera access in system settings or use the manual / barcode wedge input below.';

  @override
  String get scanSuccessTitle => 'Checked In';

  @override
  String get scanDuplicateTitle => 'Already Checked In';

  @override
  String get scanErrorTitle => 'Scan Failed';

  @override
  String checkedInAt(String time) {
    return 'Checked in at $time';
  }

  @override
  String get scanNext => 'Scan Next';

  @override
  String get methodQr => 'QR HMAC';

  @override
  String get methodManual => 'Manual Code';

  @override
  String get wedgeModeLabel => 'Continuous Wedge Mode';

  @override
  String get wedgeModeSubtitle =>
      'Auto-refocus manual input for Bluetooth/USB barcode scanners.';

  @override
  String get membersTitle => 'ILCKL Membership';

  @override
  String get tabMyAccount => 'My Account';

  @override
  String get tabCatalog => 'Catalog & Apply';

  @override
  String get tabMemberAdmin => 'Member Admin';

  @override
  String get ilcklSignInTitle => 'Sign In to ILCKL';

  @override
  String get ilcklSignInSubtitle =>
      'Use your ILCKL Supabase-backed member account.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signIn => 'Sign In';

  @override
  String get signOut => 'Sign Out';

  @override
  String get sessionExpiredMessage =>
      'Your ILCKL session expired. Please sign in again.';

  @override
  String get pendingApprovalBanner =>
      'Your membership application is pending admin approval.';

  @override
  String get noLinkedMemberTitle => 'No linked member profile';

  @override
  String get noLinkedMemberSubtitle =>
      'Submit an application below to link a membership record to this account.';

  @override
  String get digitalCardTitle => 'Digital Membership Card';

  @override
  String get viewDigitalCard => 'View Digital Card';

  @override
  String get cardUnavailable =>
      'Digital membership card is only available for Active or Expired memberships.';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get membershipNoLabel => 'Membership No';

  @override
  String get icNumberLabel => 'IC Number';

  @override
  String get addressLabel => 'Address';

  @override
  String get okuCategoryLabel => 'OKU Category';

  @override
  String get membershipTypeLabel => 'Membership Type';

  @override
  String get titleLabel => 'Title (e.g. Encik / Puan)';

  @override
  String get genderLabel => 'Gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get nationalityLabel => 'Nationality';

  @override
  String get dobLabel => 'Date of Birth (YYYY-MM-DD)';

  @override
  String get expiryDateLabel => 'Expiry Date';

  @override
  String get registrationDateLabel => 'Registration Date';

  @override
  String get applyMembershipTitle => 'New Membership Application';

  @override
  String get submitApplication => 'Submit Application';

  @override
  String get applicationSubmitted =>
      'Application submitted and pending approval.';

  @override
  String get pendingBadge => 'Pending API';

  @override
  String get memberAdminPendingTitle => 'Admin API Pending Backend Rollout';

  @override
  String get memberAdminPendingSubtitle =>
      'The documented ilckl-admin API currently exposes member self-service endpoints only. Member directory, approval, and status management will connect automatically once /api/v1/admin/* endpoints are deployed.';

  @override
  String get memberAdminDebugNotice =>
      'DEBUG PREVIEW — Showing simulated member records. Release builds never use fake data.';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get okuPhysical => 'Physical';

  @override
  String get okuVision => 'Vision';

  @override
  String get okuHearing => 'Hearing';

  @override
  String get okuLearning => 'Learning';

  @override
  String get okuMental => 'Mental';

  @override
  String get okuSpeech => 'Speech';

  @override
  String get okuMultiple => 'Multiple';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusActive => 'Active';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusDeactivated => 'Deactivated';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsDetSection => 'DET Event Connection';

  @override
  String get settingsIlcklSection => 'ILCKL Membership Backend';

  @override
  String get settingsPreferencesSection => 'Preferences';

  @override
  String get settingsOfflineSection => 'Offline Cache';

  @override
  String get settingsDeveloperSection => 'Developer (Debug Only)';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get reconfigureScannerKey => 'Setup / Replace API Key';

  @override
  String get disconnectScannerKey => 'Disconnect Scanner Key';

  @override
  String get disconnectConfirmTitle => 'Disconnect scanner key?';

  @override
  String get disconnectConfirmBody =>
      'This removes the stored detevt_* API key from encrypted device storage.';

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
  String get clearCache => 'Clear Cached Data';

  @override
  String get cacheCleared => 'Offline cache cleared.';

  @override
  String lastCachedLabel(String time) {
    return 'Last cached: $time';
  }

  @override
  String get noCachedData => 'No cached data yet.';

  @override
  String get debugMockToggleLabel => 'Preview Member Admin with fake data';

  @override
  String get debugMockToggleSubtitle => 'Available only in debug builds.';

  @override
  String get accessibilitySummary =>
      'Respects system dynamic text size, high-contrast WCAG AA tokens, 48dp touch targets, and TalkBack / VoiceOver announcements.';

  @override
  String get authTabClerk => 'Clerk Sign-In';

  @override
  String get authTabApiKey => 'Desk API Key';

  @override
  String get clerkSignInSubtitle =>
      'Sign in with your staff or admin email using a one-time verification code (no password needed).';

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
  String get clerkKeyLabel => 'Clerk Publishable Key';

  @override
  String get clerkTestKeyBadge => 'TEST KEY';

  @override
  String get clerkLiveKeyBadge => 'LIVE KEY';

  @override
  String get clerkServerSettings => 'Server & Clerk Key';

  @override
  String get roleRequiredTitle => 'Staff or Admin Role Required';

  @override
  String roleRequiredSubtitle(String email, String role) {
    return 'Signed in as $email (role: $role). Ask an ILCKL administrator to assign the staff or admin role in DET Event.';
  }

  @override
  String get adminRoleRequiredStats =>
      'Event stats require the admin role in DET Event (or a stats:read desk key).';

  @override
  String get adminRoleRequiredAudit =>
      'Audit logs require the admin role in DET Event (or an audit:read desk key).';

  @override
  String clerkConnectedLabel(String email, String role) {
    return 'Clerk · $email ($role)';
  }

  @override
  String get authNotConfiguredTitle => 'Sign In to Access';

  @override
  String get authTabSupabase => 'ILCKL Login';

  @override
  String get supabaseSignInSubtitle =>
      'Sign in once with your ILCKL account to unlock both Events and Membership.';

  @override
  String get supabaseUuidLabel => 'Supabase User UUID';

  @override
  String get copyUuidHint =>
      'Share this UUID with an admin to bind your role in DET Event → Admin Users.';

  @override
  String get recheckAccess => 'Re-check Access';

  @override
  String get recheckCacheHint => 'Role updates take up to 60 seconds to sync.';

  @override
  String get continueToMembers => 'Continue to My Membership';

  @override
  String get emailUnconfirmedTitle => 'Email Confirmation Required';

  @override
  String get emailUnconfirmedSubtitle =>
      'Confirm your email address in Supabase before accessing DET Event check-in tools. You can still use Members.';

  @override
  String get verificationFailedTitle => 'Unable to Verify Event Access';

  @override
  String get switchSignInMethod => 'Switch Sign-In Method';

  @override
  String supabaseConnectedLabel(String email, String role) {
    return 'Supabase · $email ($role)';
  }

  @override
  String get signOutIlcklNote =>
      'Also signs out of DET Event if Supabase login is active.';

  @override
  String get roleMember => 'member';

  @override
  String get roleParticipant => 'participant';

  @override
  String get roleSourceSync => 'Synced from ILCKL';

  @override
  String get roleSourceLocal => 'Local override';

  @override
  String get roleSourceEnv => 'Env admin';

  @override
  String get myTicketsTitle => 'My Event Tickets';

  @override
  String get viewMyTickets => 'View My Event Tickets';

  @override
  String get noTicketsTitle => 'No event tickets found';

  @override
  String get noTicketsSubtitle =>
      'Tickets registered under your email will appear here with QR codes for check-in.';

  @override
  String get expandQr => 'Expand QR';

  @override
  String get ticketQrNote =>
      'Present this QR code or manual code at the registration desk.';

  @override
  String get ticketCodeLabel => 'Ticket Code';

  @override
  String get detEventAuthSection => 'DET Event Sign-In';

  @override
  String get notSignedIn => 'Not signed in';
}
