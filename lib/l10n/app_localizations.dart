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
  /// **'ILCKL Admin'**
  String get appTitle;

  /// No description provided for @navEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get navEvents;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @navMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get navMembers;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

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

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copied;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline mode — showing cached data from {time} MYT'**
  String offlineBanner(String time);

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection Setup'**
  String get setupTitle;

  /// No description provided for @setupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect this device to DET Event using a revocable desk API key (detevt_*) or scan a Setup QR code.'**
  String get setupSubtitle;

  /// No description provided for @setupPresetLabel.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get setupPresetLabel;

  /// No description provided for @presetProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get presetProduction;

  /// No description provided for @presetLocalIos.
  ///
  /// In en, this message translates to:
  /// **'Local (iOS)'**
  String get presetLocalIos;

  /// No description provided for @presetLocalAndroid.
  ///
  /// In en, this message translates to:
  /// **'Local (Android)'**
  String get presetLocalAndroid;

  /// No description provided for @presetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get presetCustom;

  /// No description provided for @baseUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'DET Event Base URL'**
  String get baseUrlLabel;

  /// No description provided for @baseUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://events.ilckl.org.my'**
  String get baseUrlHint;

  /// No description provided for @apiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Scanner API Key (detevt_*)'**
  String get apiKeyLabel;

  /// No description provided for @apiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'detevt_...'**
  String get apiKeyHint;

  /// No description provided for @pasteKey.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get pasteKey;

  /// No description provided for @scanSetupQr.
  ///
  /// In en, this message translates to:
  /// **'Scan Setup QR'**
  String get scanSetupQr;

  /// No description provided for @scanSetupQrHint.
  ///
  /// In en, this message translates to:
  /// **'Point camera at a Setup QR containing JSON, URI params, or a detevt_* key.'**
  String get scanSetupQrHint;

  /// No description provided for @setupQrInvalid.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized Setup QR code or insecure URL.'**
  String get setupQrInvalid;

  /// No description provided for @verifyAndConnect.
  ///
  /// In en, this message translates to:
  /// **'Verify & Connect'**
  String get verifyAndConnect;

  /// No description provided for @skipToPublicEvents.
  ///
  /// In en, this message translates to:
  /// **'Skip to Public Events'**
  String get skipToPublicEvents;

  /// No description provided for @openIlcklLogin.
  ///
  /// In en, this message translates to:
  /// **'Open ILCKL Membership Login'**
  String get openIlcklLogin;

  /// No description provided for @httpsRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Release builds require HTTPS for non-localhost URLs.'**
  String get httpsRequiredError;

  /// No description provided for @connectionSuccess.
  ///
  /// In en, this message translates to:
  /// **'Connected! Found {count} event(s).'**
  String connectionSuccess(int count);

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'DET Events'**
  String get eventsTitle;

  /// No description provided for @eventDayBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Event Day Active'**
  String get eventDayBannerTitle;

  /// No description provided for @openScanner.
  ///
  /// In en, this message translates to:
  /// **'Open Scanner'**
  String get openScanner;

  /// No description provided for @noEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'No events available'**
  String get noEventsTitle;

  /// No description provided for @noEventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh or check your DET Event server connection.'**
  String get noEventsSubtitle;

  /// No description provided for @phaseBefore.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get phaseBefore;

  /// No description provided for @phaseDuring.
  ///
  /// In en, this message translates to:
  /// **'Event Day'**
  String get phaseDuring;

  /// No description provided for @phaseAfter.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get phaseAfter;

  /// No description provided for @preRegOpen.
  ///
  /// In en, this message translates to:
  /// **'Pre-reg Open'**
  String get preRegOpen;

  /// No description provided for @walkInOpen.
  ///
  /// In en, this message translates to:
  /// **'Walk-in Open'**
  String get walkInOpen;

  /// No description provided for @tabRoster.
  ///
  /// In en, this message translates to:
  /// **'Roster'**
  String get tabRoster;

  /// No description provided for @tabStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get tabStats;

  /// No description provided for @tabAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit Logs'**
  String get tabAudit;

  /// No description provided for @scopeLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Additional scope required'**
  String get scopeLockedTitle;

  /// No description provided for @scopeLockedStats.
  ///
  /// In en, this message translates to:
  /// **'This desk API key lacks the stats:read scope or admin role.'**
  String get scopeLockedStats;

  /// No description provided for @scopeLockedAudit.
  ///
  /// In en, this message translates to:
  /// **'This desk API key lacks the audit:read scope or admin role.'**
  String get scopeLockedAudit;

  /// No description provided for @noAuditLogs.
  ///
  /// In en, this message translates to:
  /// **'No audit logs found.'**
  String get noAuditLogs;

  /// No description provided for @kpiTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get kpiTotal;

  /// No description provided for @kpiCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked In'**
  String get kpiCheckedIn;

  /// No description provided for @kpiPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get kpiPending;

  /// No description provided for @kpiPreReg.
  ///
  /// In en, this message translates to:
  /// **'Pre-Reg'**
  String get kpiPreReg;

  /// No description provided for @kpiWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-In'**
  String get kpiWalkIn;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked In'**
  String get filterCheckedIn;

  /// No description provided for @filterRegistered.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get filterRegistered;

  /// No description provided for @filterPreReg.
  ///
  /// In en, this message translates to:
  /// **'Pre-Reg'**
  String get filterPreReg;

  /// No description provided for @filterWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-In'**
  String get filterWalkIn;

  /// No description provided for @groupUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get groupUnassigned;

  /// No description provided for @rosterSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, email, org, or PAR-XXXXXX'**
  String get rosterSearchHint;

  /// No description provided for @rosterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No participants match your filter.'**
  String get rosterEmpty;

  /// No description provided for @rosterNeedsAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect Scanner Key'**
  String get rosterNeedsAuthTitle;

  /// No description provided for @rosterNeedsAuthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Viewing participant rosters requires a detevt_* API key with registrations:read scope.'**
  String get rosterNeedsAuthSubtitle;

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

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check In'**
  String get checkIn;

  /// No description provided for @undoCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Undo Check-In'**
  String get undoCheckIn;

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

  /// No description provided for @savedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get savedSuccessfully;

  /// No description provided for @walkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Walk-In'**
  String get walkInTitle;

  /// No description provided for @walkInAction.
  ///
  /// In en, this message translates to:
  /// **'Walk-In'**
  String get walkInAction;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneLabel;

  /// No description provided for @organizationLabel.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get organizationLabel;

  /// No description provided for @roleTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role / Title'**
  String get roleTitleLabel;

  /// No description provided for @accessibilityNeedsLabel.
  ///
  /// In en, this message translates to:
  /// **'Accessibility Needs'**
  String get accessibilityNeedsLabel;

  /// No description provided for @dietaryRequirementsLabel.
  ///
  /// In en, this message translates to:
  /// **'Dietary Requirements'**
  String get dietaryRequirementsLabel;

  /// No description provided for @checkInNowLabel.
  ///
  /// In en, this message translates to:
  /// **'Check in immediately'**
  String get checkInNowLabel;

  /// No description provided for @submitWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Register Walk-In'**
  String get submitWalkIn;

  /// No description provided for @walkInSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Walk-In Registered'**
  String get walkInSuccessTitle;

  /// No description provided for @registerAnother.
  ///
  /// In en, this message translates to:
  /// **'Register Another'**
  String get registerAnother;

  /// No description provided for @scannerTitle.
  ///
  /// In en, this message translates to:
  /// **'QR Check-In Scanner'**
  String get scannerTitle;

  /// No description provided for @selectEvent.
  ///
  /// In en, this message translates to:
  /// **'Select Event'**
  String get selectEvent;

  /// No description provided for @noEventSelected.
  ///
  /// In en, this message translates to:
  /// **'Choose an event before scanning tickets.'**
  String get noEventSelected;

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

  /// No description provided for @checkedInAt.
  ///
  /// In en, this message translates to:
  /// **'Checked in at {time}'**
  String checkedInAt(String time);

  /// No description provided for @scanNext.
  ///
  /// In en, this message translates to:
  /// **'Scan Next'**
  String get scanNext;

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

  /// No description provided for @membersTitle.
  ///
  /// In en, this message translates to:
  /// **'ILCKL Membership'**
  String get membersTitle;

  /// No description provided for @tabMyAccount.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get tabMyAccount;

  /// No description provided for @tabCatalog.
  ///
  /// In en, this message translates to:
  /// **'Catalog & Apply'**
  String get tabCatalog;

  /// No description provided for @tabMemberAdmin.
  ///
  /// In en, this message translates to:
  /// **'Member Admin'**
  String get tabMemberAdmin;

  /// No description provided for @ilcklSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In to ILCKL'**
  String get ilcklSignInTitle;

  /// No description provided for @ilcklSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your ILCKL Supabase-backed member account.'**
  String get ilcklSignInSubtitle;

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

  /// No description provided for @sessionExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Your ILCKL session expired. Please sign in again.'**
  String get sessionExpiredMessage;

  /// No description provided for @pendingApprovalBanner.
  ///
  /// In en, this message translates to:
  /// **'Your membership application is pending admin approval.'**
  String get pendingApprovalBanner;

  /// No description provided for @noLinkedMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'No linked member profile'**
  String get noLinkedMemberTitle;

  /// No description provided for @noLinkedMemberSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit an application below to link a membership record to this account.'**
  String get noLinkedMemberSubtitle;

  /// No description provided for @digitalCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Membership Card'**
  String get digitalCardTitle;

  /// No description provided for @viewDigitalCard.
  ///
  /// In en, this message translates to:
  /// **'View Digital Card'**
  String get viewDigitalCard;

  /// No description provided for @cardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Digital membership card is only available for Active or Expired memberships.'**
  String get cardUnavailable;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @membershipNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Membership No'**
  String get membershipNoLabel;

  /// No description provided for @icNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'IC Number'**
  String get icNumberLabel;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @okuCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'OKU Category'**
  String get okuCategoryLabel;

  /// No description provided for @membershipTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Membership Type'**
  String get membershipTypeLabel;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title (e.g. Encik / Puan)'**
  String get titleLabel;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderLabel;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @nationalityLabel.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get nationalityLabel;

  /// No description provided for @dobLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth (YYYY-MM-DD)'**
  String get dobLabel;

  /// No description provided for @expiryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDateLabel;

  /// No description provided for @registrationDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Registration Date'**
  String get registrationDateLabel;

  /// No description provided for @applyMembershipTitle.
  ///
  /// In en, this message translates to:
  /// **'New Membership Application'**
  String get applyMembershipTitle;

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit Application'**
  String get submitApplication;

  /// No description provided for @applicationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Application submitted and pending approval.'**
  String get applicationSubmitted;

  /// No description provided for @pendingBadge.
  ///
  /// In en, this message translates to:
  /// **'Pending API'**
  String get pendingBadge;

  /// No description provided for @memberAdminPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin API Pending Backend Rollout'**
  String get memberAdminPendingTitle;

  /// No description provided for @memberAdminPendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The documented ilckl-admin API currently exposes member self-service endpoints only. Member directory, approval, and status management will connect automatically once /api/v1/admin/* endpoints are deployed.'**
  String get memberAdminPendingSubtitle;

  /// No description provided for @memberAdminDebugNotice.
  ///
  /// In en, this message translates to:
  /// **'DEBUG PREVIEW — Showing simulated member records. Release builds never use fake data.'**
  String get memberAdminDebugNotice;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @okuPhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get okuPhysical;

  /// No description provided for @okuVision.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get okuVision;

  /// No description provided for @okuHearing.
  ///
  /// In en, this message translates to:
  /// **'Hearing'**
  String get okuHearing;

  /// No description provided for @okuLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get okuLearning;

  /// No description provided for @okuMental.
  ///
  /// In en, this message translates to:
  /// **'Mental'**
  String get okuMental;

  /// No description provided for @okuSpeech.
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get okuSpeech;

  /// No description provided for @okuMultiple.
  ///
  /// In en, this message translates to:
  /// **'Multiple'**
  String get okuMultiple;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Deactivated'**
  String get statusDeactivated;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsDetSection.
  ///
  /// In en, this message translates to:
  /// **'DET Event Connection'**
  String get settingsDetSection;

  /// No description provided for @settingsIlcklSection.
  ///
  /// In en, this message translates to:
  /// **'ILCKL Membership Backend'**
  String get settingsIlcklSection;

  /// No description provided for @settingsPreferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferencesSection;

  /// No description provided for @settingsOfflineSection.
  ///
  /// In en, this message translates to:
  /// **'Offline Cache'**
  String get settingsOfflineSection;

  /// No description provided for @settingsDeveloperSection.
  ///
  /// In en, this message translates to:
  /// **'Developer (Debug Only)'**
  String get settingsDeveloperSection;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @reconfigureScannerKey.
  ///
  /// In en, this message translates to:
  /// **'Setup / Replace API Key'**
  String get reconfigureScannerKey;

  /// No description provided for @disconnectScannerKey.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Scanner Key'**
  String get disconnectScannerKey;

  /// No description provided for @disconnectConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect scanner key?'**
  String get disconnectConfirmTitle;

  /// No description provided for @disconnectConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the stored detevt_* API key from encrypted device storage.'**
  String get disconnectConfirmBody;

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

  /// No description provided for @lastCachedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last cached: {time}'**
  String lastCachedLabel(String time);

  /// No description provided for @noCachedData.
  ///
  /// In en, this message translates to:
  /// **'No cached data yet.'**
  String get noCachedData;

  /// No description provided for @debugMockToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Preview Member Admin with fake data'**
  String get debugMockToggleLabel;

  /// No description provided for @debugMockToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Available only in debug builds.'**
  String get debugMockToggleSubtitle;

  /// No description provided for @accessibilitySummary.
  ///
  /// In en, this message translates to:
  /// **'Respects system dynamic text size, high-contrast WCAG AA tokens, 48dp touch targets, and TalkBack / VoiceOver announcements.'**
  String get accessibilitySummary;

  /// No description provided for @authTabClerk.
  ///
  /// In en, this message translates to:
  /// **'Clerk Sign-In'**
  String get authTabClerk;

  /// No description provided for @authTabApiKey.
  ///
  /// In en, this message translates to:
  /// **'Desk API Key'**
  String get authTabApiKey;

  /// No description provided for @clerkSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your staff or admin email using a one-time verification code (no password needed).'**
  String get clerkSignInSubtitle;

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

  /// No description provided for @clerkKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Clerk Publishable Key'**
  String get clerkKeyLabel;

  /// No description provided for @clerkTestKeyBadge.
  ///
  /// In en, this message translates to:
  /// **'TEST KEY'**
  String get clerkTestKeyBadge;

  /// No description provided for @clerkLiveKeyBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE KEY'**
  String get clerkLiveKeyBadge;

  /// No description provided for @clerkServerSettings.
  ///
  /// In en, this message translates to:
  /// **'Server & Clerk Key'**
  String get clerkServerSettings;

  /// No description provided for @roleRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff or Admin Role Required'**
  String get roleRequiredTitle;

  /// No description provided for @roleRequiredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email} (role: {role}). Ask an ILCKL administrator to assign the staff or admin role in DET Event.'**
  String roleRequiredSubtitle(String email, String role);

  /// No description provided for @adminRoleRequiredStats.
  ///
  /// In en, this message translates to:
  /// **'Event stats require the admin role in DET Event (or a stats:read desk key).'**
  String get adminRoleRequiredStats;

  /// No description provided for @adminRoleRequiredAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit logs require the admin role in DET Event (or an audit:read desk key).'**
  String get adminRoleRequiredAudit;

  /// No description provided for @clerkConnectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Clerk · {email} ({role})'**
  String clerkConnectedLabel(String email, String role);

  /// No description provided for @authNotConfiguredTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In to Access'**
  String get authNotConfiguredTitle;

  /// No description provided for @authTabSupabase.
  ///
  /// In en, this message translates to:
  /// **'ILCKL Login'**
  String get authTabSupabase;

  /// No description provided for @supabaseSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in once with your ILCKL account to unlock both Events and Membership.'**
  String get supabaseSignInSubtitle;

  /// No description provided for @supabaseUuidLabel.
  ///
  /// In en, this message translates to:
  /// **'Supabase User UUID'**
  String get supabaseUuidLabel;

  /// No description provided for @copyUuidHint.
  ///
  /// In en, this message translates to:
  /// **'Share this UUID with an admin to bind your role in DET Event → Admin Users.'**
  String get copyUuidHint;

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

  /// No description provided for @continueToMembers.
  ///
  /// In en, this message translates to:
  /// **'Continue to My Membership'**
  String get continueToMembers;

  /// No description provided for @emailUnconfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Confirmation Required'**
  String get emailUnconfirmedTitle;

  /// No description provided for @emailUnconfirmedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email address in Supabase before accessing DET Event check-in tools. You can still use Members.'**
  String get emailUnconfirmedSubtitle;

  /// No description provided for @verificationFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to Verify Event Access'**
  String get verificationFailedTitle;

  /// No description provided for @switchSignInMethod.
  ///
  /// In en, this message translates to:
  /// **'Switch Sign-In Method'**
  String get switchSignInMethod;

  /// No description provided for @supabaseConnectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Supabase · {email} ({role})'**
  String supabaseConnectedLabel(String email, String role);

  /// No description provided for @signOutIlcklNote.
  ///
  /// In en, this message translates to:
  /// **'Also signs out of DET Event if Supabase login is active.'**
  String get signOutIlcklNote;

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

  /// No description provided for @roleSourceSync.
  ///
  /// In en, this message translates to:
  /// **'Synced from ILCKL'**
  String get roleSourceSync;

  /// No description provided for @roleSourceLocal.
  ///
  /// In en, this message translates to:
  /// **'Local override'**
  String get roleSourceLocal;

  /// No description provided for @roleSourceEnv.
  ///
  /// In en, this message translates to:
  /// **'Env admin'**
  String get roleSourceEnv;

  /// No description provided for @myTicketsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Event Tickets'**
  String get myTicketsTitle;

  /// No description provided for @viewMyTickets.
  ///
  /// In en, this message translates to:
  /// **'View My Event Tickets'**
  String get viewMyTickets;

  /// No description provided for @noTicketsTitle.
  ///
  /// In en, this message translates to:
  /// **'No event tickets found'**
  String get noTicketsTitle;

  /// No description provided for @noTicketsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tickets registered under your email will appear here with QR codes for check-in.'**
  String get noTicketsSubtitle;

  /// No description provided for @expandQr.
  ///
  /// In en, this message translates to:
  /// **'Expand QR'**
  String get expandQr;

  /// No description provided for @ticketQrNote.
  ///
  /// In en, this message translates to:
  /// **'Present this QR code or manual code at the registration desk.'**
  String get ticketQrNote;

  /// No description provided for @ticketCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Ticket Code'**
  String get ticketCodeLabel;

  /// No description provided for @detEventAuthSection.
  ///
  /// In en, this message translates to:
  /// **'DET Event Sign-In'**
  String get detEventAuthSection;

  /// No description provided for @notSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get notSignedIn;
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
