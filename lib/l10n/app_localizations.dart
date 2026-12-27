import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ms.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ms'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ILCKL Scanner'**
  String get appTitle;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @navCheckIns.
  ///
  /// In en, this message translates to:
  /// **'Check-Ins'**
  String get navCheckIns;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInTitle;

  /// No description provided for @authTabSupabase.
  ///
  /// In en, this message translates to:
  /// **'ILCKL Login'**
  String get authTabSupabase;

  /// No description provided for @authTabClerk.
  ///
  /// In en, this message translates to:
  /// **'Clerk Sign-In'**
  String get authTabClerk;

  /// No description provided for @supabaseSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your ILCKL staff or admin account to access the check-in scanner.'**
  String get supabaseSignInSubtitle;

  /// No description provided for @clerkSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your staff or admin email using a one-time verification code.'**
  String get clerkSignInSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get sendCode;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @otpCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get otpCodeLabel;

  /// No description provided for @otpCodeHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit code sent to your email'**
  String get otpCodeHint;

  /// No description provided for @otpCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent to {email}.'**
  String otpCodeSent(String email);

  /// No description provided for @verifyAndSignIn.
  ///
  /// In en, this message translates to:
  /// **'Verify & Sign In'**
  String get verifyAndSignIn;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeEmail;

  /// No description provided for @recheckAccess.
  ///
  /// In en, this message translates to:
  /// **'Re-check Access'**
  String get recheckAccess;

  /// No description provided for @recheckCacheHint.
  ///
  /// In en, this message translates to:
  /// **'Role updates take up to 60 seconds to sync.'**
  String get recheckCacheHint;

  /// No description provided for @switchAccount.
  ///
  /// In en, this message translates to:
  /// **'Switch Account'**
  String get switchAccount;

  /// No description provided for @roleRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff or Admin Role Required'**
  String get roleRequiredTitle;

  /// No description provided for @roleRequiredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email} (role: {role}). Ask an ILCKL administrator to grant scanner access.'**
  String roleRequiredSubtitle(String email, String role);

  /// No description provided for @roleMember.
  ///
  /// In en, this message translates to:
  /// **'member'**
  String get roleMember;

  /// No description provided for @roleParticipant.
  ///
  /// In en, this message translates to:
  /// **'participant'**
  String get roleParticipant;

  /// No description provided for @emailUnconfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Confirmation Required'**
  String get emailUnconfirmedTitle;

  /// No description provided for @emailUnconfirmedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email address before accessing the check-in scanner.'**
  String get emailUnconfirmedSubtitle;

  /// No description provided for @verificationFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to Verify Access'**
  String get verificationFailedTitle;

  /// No description provided for @noEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'No events available'**
  String get noEventsTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline mode — showing cached data from {time} MYT'**
  String offlineBanner(String time);

  /// No description provided for @checkedInCountSummary.
  ///
  /// In en, this message translates to:
  /// **'{checkedIn} / {total} checked in'**
  String checkedInCountSummary(int checkedIn, int total);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, email, org, or PAR-XXXXXX'**
  String get searchHint;

  /// No description provided for @groupUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get groupUnassigned;

  /// No description provided for @noCheckInsTitle.
  ///
  /// In en, this message translates to:
  /// **'No checked-in participants yet'**
  String get noCheckInsTitle;

  /// No description provided for @noCheckInsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scanned check-ins for this event will appear here.'**
  String get noCheckInsSubtitle;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get loadMore;

  /// No description provided for @accommodationAlert.
  ///
  /// In en, this message translates to:
  /// **'Accommodation'**
  String get accommodationAlert;

  /// No description provided for @dietaryAlert.
  ///
  /// In en, this message translates to:
  /// **'Dietary'**
  String get dietaryAlert;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'QR Check-In Scanner'**
  String get scannerTitle;

  /// No description provided for @cameraUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get cameraUnavailableTitle;

  /// No description provided for @cameraUnavailableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access in system settings or use the manual / barcode wedge input below.'**
  String get cameraUnavailableSubtitle;

  /// No description provided for @manualCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter PAR-XXXXXX'**
  String get manualCodeHint;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Check In'**
  String get verifyCode;

  /// No description provided for @torchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle flashlight'**
  String get torchTooltip;

  /// No description provided for @switchCameraTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get switchCameraTooltip;

  /// No description provided for @scanSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Checked In'**
  String get scanSuccessTitle;

  /// No description provided for @scanDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Already Checked In'**
  String get scanDuplicateTitle;

  /// No description provided for @scanErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Failed'**
  String get scanErrorTitle;

  /// No description provided for @selectedEventLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected event: {title}'**
  String selectedEventLabel(String title);

  /// No description provided for @checkedInAt.
  ///
  /// In en, this message translates to:
  /// **'Checked in at {time}'**
  String checkedInAt(String time);

  /// No description provided for @methodQr.
  ///
  /// In en, this message translates to:
  /// **'QR HMAC'**
  String get methodQr;

  /// No description provided for @methodManual.
  ///
  /// In en, this message translates to:
  /// **'Manual Code'**
  String get methodManual;

  /// No description provided for @groupLabel.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get groupLabel;

  /// No description provided for @groupNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get groupNone;

  /// No description provided for @deskNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Desk Note'**
  String get deskNoteLabel;

  /// No description provided for @deskNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional note (max 300 characters)'**
  String get deskNoteHint;

  /// No description provided for @savedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get savedSuccessfully;

  /// No description provided for @undoCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Undo Check-In'**
  String get undoCheckIn;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check In'**
  String get checkIn;

  /// No description provided for @scanNext.
  ///
  /// In en, this message translates to:
  /// **'Scan Next'**
  String get scanNext;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @notSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get notSignedIn;

  /// No description provided for @preferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesSection;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get languageSystem;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @languageMs.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Melayu'**
  String get languageMs;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @soundFeedbackLabel.
  ///
  /// In en, this message translates to:
  /// **'Audio Chimes'**
  String get soundFeedbackLabel;

  /// No description provided for @hapticFeedbackLabel.
  ///
  /// In en, this message translates to:
  /// **'Haptic Vibration'**
  String get hapticFeedbackLabel;

  /// No description provided for @wedgeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Continuous Wedge Mode'**
  String get wedgeModeLabel;

  /// No description provided for @wedgeModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-refocus manual input for Bluetooth/USB barcode scanners.'**
  String get wedgeModeSubtitle;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Cached Data'**
  String get clearCache;

  /// No description provided for @cacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Offline cache cleared.'**
  String get cacheCleared;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ms'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ms':
      return AppLocalizationsMs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
