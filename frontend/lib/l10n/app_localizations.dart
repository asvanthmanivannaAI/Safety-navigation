import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SafeRoute'**
  String get appTitle;

  /// No description provided for @languageAndRegionTitle.
  ///
  /// In en, this message translates to:
  /// **'Language & Region'**
  String get languageAndRegionTitle;

  /// No description provided for @languageSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred app language'**
  String get languageSectionSubtitle;

  /// No description provided for @appLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguageLabel;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose App Language'**
  String get chooseLanguageTitle;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Applies immediately across SafeRoute and AI guidance'**
  String get chooseLanguageSubtitle;

  /// No description provided for @languageDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get languageDefaultLabel;

  /// No description provided for @languageActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get languageActiveBadge;

  /// No description provided for @languageChangedBanner.
  ///
  /// In en, this message translates to:
  /// **'App language updated to {languageName}'**
  String languageChangedBanner(String languageName);

  /// No description provided for @languageChangeButtonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change app language'**
  String get languageChangeButtonTooltip;

  /// No description provided for @closeButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButton;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get commonSettings;

  /// No description provided for @commonShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get commonShowPassword;

  /// No description provided for @commonHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get commonHidePassword;

  /// No description provided for @welcomePill.
  ///
  /// In en, this message translates to:
  /// **'Women Safety Navigation'**
  String get welcomePill;

  /// No description provided for @welcomeHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI-Powered Women\'s Safety & Emergency Navigation'**
  String get welcomeHeroSubtitle;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'\"Navigate with confidence. Reach help when it matters.\"'**
  String get welcomeTagline;

  /// No description provided for @welcomeFeature1Title.
  ///
  /// In en, this message translates to:
  /// **'Smart Safety Scoring'**
  String get welcomeFeature1Title;

  /// No description provided for @welcomeFeature1Desc.
  ///
  /// In en, this message translates to:
  /// **'Evaluates lighting, road characteristics, and community hazard notices across alternative walking routes.'**
  String get welcomeFeature1Desc;

  /// No description provided for @welcomeFeature2Title.
  ///
  /// In en, this message translates to:
  /// **'Consent-First Emergency SOS'**
  String get welcomeFeature2Title;

  /// No description provided for @welcomeFeature2Desc.
  ///
  /// In en, this message translates to:
  /// **'Prepares GPS-linked emergency alerts for your trusted contacts with explicit confirmation before sharing.'**
  String get welcomeFeature2Desc;

  /// No description provided for @welcomeFeature3Title.
  ///
  /// In en, this message translates to:
  /// **'Nearby Help Points (OSM)'**
  String get welcomeFeature3Title;

  /// No description provided for @welcomeFeature3Desc.
  ///
  /// In en, this message translates to:
  /// **'Locates nearby police stations and hospitals from OpenStreetMap with walking directions handoff.'**
  String get welcomeFeature3Desc;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get welcomeGetStarted;

  /// No description provided for @welcomeAlreadyAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get welcomeAlreadyAccount;

  /// No description provided for @welcomeExploreGuest.
  ///
  /// In en, this message translates to:
  /// **'Explore as Guest →'**
  String get welcomeExploreGuest;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginTitle;

  /// No description provided for @loginDemoBadge.
  ///
  /// In en, this message translates to:
  /// **'DEMO MODE AUTH'**
  String get loginDemoBadge;

  /// No description provided for @loginHeading.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get loginHeading;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your trusted contacts and safe routes.'**
  String get loginSubtitle;

  /// No description provided for @loginDemoNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Demo Authentication'**
  String get loginDemoNoticeTitle;

  /// No description provided for @loginDemoNoticeMessage.
  ///
  /// In en, this message translates to:
  /// **'Pre-filled sample credentials validate locally on your device for preview purposes. No backend account database is connected.'**
  String get loginDemoNoticeMessage;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get loginEmailEmptyError;

  /// No description provided for @loginEmailInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get loginEmailInvalidError;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordLengthError.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get loginPasswordLengthError;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginForgotPasswordDemoMsg.
  ///
  /// In en, this message translates to:
  /// **'Demo Mode: Password reset is simulated locally and no email is sent.'**
  String get loginForgotPasswordDemoMsg;

  /// No description provided for @loginNoAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get loginNoAccountPrompt;

  /// No description provided for @loginSignUpAction.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get loginSignUpAction;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerTitle;

  /// No description provided for @registerDemoBadge.
  ///
  /// In en, this message translates to:
  /// **'DEMO MODE REGISTRATION'**
  String get registerDemoBadge;

  /// No description provided for @registerHeading.
  ///
  /// In en, this message translates to:
  /// **'Join SafeRoute'**
  String get registerHeading;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your safety profile and configure emergency contacts.'**
  String get registerSubtitle;

  /// No description provided for @registerDemoNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Demo Mode'**
  String get registerDemoNoticeTitle;

  /// No description provided for @registerDemoNoticeMessage.
  ///
  /// In en, this message translates to:
  /// **'Registration validates inputs locally to preview SafeRoute. Account details are not uploaded to a remote auth server.'**
  String get registerDemoNoticeMessage;

  /// No description provided for @registerFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get registerFullNameLabel;

  /// No description provided for @registerFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ananya Sharma'**
  String get registerFullNameHint;

  /// No description provided for @registerFullNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get registerFullNameError;

  /// No description provided for @registerEmailHint.
  ///
  /// In en, this message translates to:
  /// **'ananya@example.com'**
  String get registerEmailHint;

  /// No description provided for @registerEmailError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get registerEmailError;

  /// No description provided for @registerPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Phone Number'**
  String get registerPhoneLabel;

  /// No description provided for @registerPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'+91 98765 43210'**
  String get registerPhoneHint;

  /// No description provided for @registerPhoneError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get registerPhoneError;

  /// No description provided for @registerTermsAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service & Privacy Policy'**
  String get registerTermsAgree;

  /// No description provided for @registerTermsRequiredMsg.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms of Service to continue.'**
  String get registerTermsRequiredMsg;

  /// No description provided for @registerSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Create Safety Account'**
  String get registerSubmitButton;

  /// No description provided for @registerHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get registerHaveAccountPrompt;

  /// No description provided for @homeGuideTooltip.
  ///
  /// In en, this message translates to:
  /// **'Interactive User Guide'**
  String get homeGuideTooltip;

  /// No description provided for @homeAlertsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Safety Alerts'**
  String get homeAlertsTooltip;

  /// No description provided for @homeNoActiveAlertsMsg.
  ///
  /// In en, this message translates to:
  /// **'No active safety alerts in your vicinity.'**
  String get homeNoActiveAlertsMsg;

  /// No description provided for @homeAiFabTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open Safety AI Assistant'**
  String get homeAiFabTooltip;

  /// No description provided for @homeAiFabLabel.
  ///
  /// In en, this message translates to:
  /// **'Safety AI'**
  String get homeAiFabLabel;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, Ananya 👋'**
  String get homeGreeting;

  /// No description provided for @homeGreetingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you want to safely walk today?'**
  String get homeGreetingSubtitle;

  /// No description provided for @homeApiChecking.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get homeApiChecking;

  /// No description provided for @homeApiConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get homeApiConnected;

  /// No description provided for @homeApiOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get homeApiOffline;

  /// No description provided for @homeSosTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency SOS'**
  String get homeSosTitle;

  /// No description provided for @homeSosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare a consent-confirmed alert & GPS link for trusted contacts'**
  String get homeSosSubtitle;

  /// No description provided for @homeSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search safe destination...'**
  String get homeSearchTitle;

  /// No description provided for @homeSearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compare walking routes & safety estimates'**
  String get homeSearchSubtitle;

  /// No description provided for @homeOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Context Overview'**
  String get homeOverviewTitle;

  /// No description provided for @homeOverviewBadge.
  ///
  /// In en, this message translates to:
  /// **'SAFETY OVERVIEW'**
  String get homeOverviewBadge;

  /// No description provided for @homeOverviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Open Map and select a route to calculate route-specific estimates and query live OpenStreetMap help points.'**
  String get homeOverviewDesc;

  /// No description provided for @homeMetricLightingLabel.
  ///
  /// In en, this message translates to:
  /// **'Lighting'**
  String get homeMetricLightingLabel;

  /// No description provided for @homeMetricLightingValue.
  ///
  /// In en, this message translates to:
  /// **'Rule Model'**
  String get homeMetricLightingValue;

  /// No description provided for @homeMetricHelpLabel.
  ///
  /// In en, this message translates to:
  /// **'Help Points'**
  String get homeMetricHelpLabel;

  /// No description provided for @homeMetricHelpValue.
  ///
  /// In en, this message translates to:
  /// **'Live OSM'**
  String get homeMetricHelpValue;

  /// No description provided for @homeMetricReportsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get homeMetricReportsLabel;

  /// No description provided for @homeMetricReportsValue.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get homeMetricReportsValue;

  /// No description provided for @homeFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Navigation Features'**
  String get homeFeaturesTitle;

  /// No description provided for @homeFeaturesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quick access to core SafeRoute tools'**
  String get homeFeaturesSubtitle;

  /// No description provided for @homeFeatureRoutesTitle.
  ///
  /// In en, this message translates to:
  /// **'Safe Routes'**
  String get homeFeatureRoutesTitle;

  /// No description provided for @homeFeatureRoutesSub.
  ///
  /// In en, this message translates to:
  /// **'Compare walking paths'**
  String get homeFeatureRoutesSub;

  /// No description provided for @homeFeatureSosTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS Handoff'**
  String get homeFeatureSosTitle;

  /// No description provided for @homeFeatureSosSub.
  ///
  /// In en, this message translates to:
  /// **'Consent-first alert'**
  String get homeFeatureSosSub;

  /// No description provided for @homeFeatureReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Reports'**
  String get homeFeatureReportsTitle;

  /// No description provided for @homeFeatureReportsSub.
  ///
  /// In en, this message translates to:
  /// **'View & submit hazards'**
  String get homeFeatureReportsSub;

  /// No description provided for @homeFeatureHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby Help'**
  String get homeFeatureHelpTitle;

  /// No description provided for @homeFeatureHelpSub.
  ///
  /// In en, this message translates to:
  /// **'Police & Hospitals (OSM)'**
  String get homeFeatureHelpSub;

  /// No description provided for @homeGuideCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Interactive User Guide'**
  String get homeGuideCardTitle;

  /// No description provided for @homeGuideCardBadge.
  ///
  /// In en, this message translates to:
  /// **'9 STEPS'**
  String get homeGuideCardBadge;

  /// No description provided for @homeGuideCardSub.
  ///
  /// In en, this message translates to:
  /// **'Learn safe routes, hazard reports & SOS handoff step by step'**
  String get homeGuideCardSub;

  /// No description provided for @homeTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Companion Tip'**
  String get homeTipTitle;

  /// No description provided for @homeTipMessage.
  ///
  /// In en, this message translates to:
  /// **'When walking after dark, prefer well-lit main streets with open shops. Safety scores are advisory estimates and do not guarantee personal safety.'**
  String get homeTipMessage;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'User & Safety Profile'**
  String get profileTitle;

  /// No description provided for @profileDemoBadge.
  ///
  /// In en, this message translates to:
  /// **'DEMO PROFILE'**
  String get profileDemoBadge;

  /// No description provided for @profileDemoIdentityNote.
  ///
  /// In en, this message translates to:
  /// **'Sample demo identity stored locally (no cloud account synced).'**
  String get profileDemoIdentityNote;

  /// No description provided for @profileTrustedContactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trusted Emergency Contacts'**
  String get profileTrustedContactsTitle;

  /// No description provided for @profileContactsSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{selectedCount} of {totalCount} selected for SOS alerts (saved on device)'**
  String profileContactsSelectedCount(int selectedCount, int totalCount);

  /// No description provided for @profileAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add Contact'**
  String get profileAddContact;

  /// No description provided for @profileNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No trusted contacts added yet.'**
  String get profileNoContacts;

  /// No description provided for @profileAddContactPrompt.
  ///
  /// In en, this message translates to:
  /// **'Add at least one trusted contact so SOS alerts can be prepared quickly.'**
  String get profileAddContactPrompt;

  /// No description provided for @profileAddFirstContact.
  ///
  /// In en, this message translates to:
  /// **'Add First Contact'**
  String get profileAddFirstContact;

  /// No description provided for @profileRemoveContactTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove contact'**
  String get profileRemoveContactTooltip;

  /// No description provided for @profileSettingsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'App Settings & Diagnostics'**
  String get profileSettingsSectionTitle;

  /// No description provided for @profileSettingsCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings, Preferences & Labs'**
  String get profileSettingsCardTitle;

  /// No description provided for @profileSettingsCardSub.
  ///
  /// In en, this message translates to:
  /// **'Language, safety preferences, backend health & Satellite Map PoC'**
  String get profileSettingsCardSub;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get profileLogout;

  /// No description provided for @contactDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Trusted Contact'**
  String get contactDialogTitle;

  /// No description provided for @contactDialogNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Name'**
  String get contactDialogNameLabel;

  /// No description provided for @contactDialogNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sister'**
  String get contactDialogNameHint;

  /// No description provided for @contactDialogPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get contactDialogPhoneLabel;

  /// No description provided for @contactDialogRelationLabel.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get contactDialogRelationLabel;

  /// No description provided for @contactDialogRelationHint.
  ///
  /// In en, this message translates to:
  /// **'Parent / Friend / Sibling'**
  String get contactDialogRelationHint;

  /// No description provided for @contactDialogSave.
  ///
  /// In en, this message translates to:
  /// **'Save Contact'**
  String get contactDialogSave;

  /// No description provided for @settingsSafetySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Navigation Preferences'**
  String get settingsSafetySectionTitle;

  /// No description provided for @settingsSafetySectionSub.
  ///
  /// In en, this message translates to:
  /// **'Configure how SafeRoute previews safety options'**
  String get settingsSafetySectionSub;

  /// No description provided for @settingsAvoidDarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Prefer Lit & Commercial Streets'**
  String get settingsAvoidDarkTitle;

  /// No description provided for @settingsAvoidDarkSub.
  ///
  /// In en, this message translates to:
  /// **'UI preference preview only (scoring weights stay fixed)'**
  String get settingsAvoidDarkSub;

  /// No description provided for @settingsRequireConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Require Consent Before Location Share'**
  String get settingsRequireConsentTitle;

  /// No description provided for @settingsRequireConsentSub.
  ///
  /// In en, this message translates to:
  /// **'SOS always requires explicit checkbox confirmation'**
  String get settingsRequireConsentSub;

  /// No description provided for @settingsShakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Shake-to-Open SOS Preference'**
  String get settingsShakeTitle;

  /// No description provided for @settingsShakeSub.
  ///
  /// In en, this message translates to:
  /// **'Preview toggle only — hardware shake detection is not active'**
  String get settingsShakeSub;

  /// No description provided for @settingsScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Preference Scope Disclosure'**
  String get settingsScopeTitle;

  /// No description provided for @settingsScopeMessage.
  ///
  /// In en, this message translates to:
  /// **'Preferences here are stored for this session only. Emergency SOS always prompts for explicit consent before preparing or sharing any location link.'**
  String get settingsScopeMessage;

  /// No description provided for @settingsBackendSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Status'**
  String get settingsBackendSectionTitle;

  /// No description provided for @settingsBackendSectionSub.
  ///
  /// In en, this message translates to:
  /// **'Live safety scoring, SOS & report sync'**
  String get settingsBackendSectionSub;

  /// No description provided for @settingsApiStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection Status'**
  String get settingsApiStatusTitle;

  /// No description provided for @settingsStatusChecking.
  ///
  /// In en, this message translates to:
  /// **'CHECKING...'**
  String get settingsStatusChecking;

  /// No description provided for @settingsStatusOnline.
  ///
  /// In en, this message translates to:
  /// **'ONLINE'**
  String get settingsStatusOnline;

  /// No description provided for @settingsStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'OFFLINE'**
  String get settingsStatusOffline;

  /// No description provided for @settingsEndpointLabel.
  ///
  /// In en, this message translates to:
  /// **'Endpoint: {url}'**
  String settingsEndpointLabel(String url);

  /// No description provided for @settingsCheckingBtn.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get settingsCheckingBtn;

  /// No description provided for @settingsTestConnectionBtn.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get settingsTestConnectionBtn;

  /// No description provided for @settingsHelpSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Guided Practice'**
  String get settingsHelpSectionTitle;

  /// No description provided for @settingsHelpSectionSub.
  ///
  /// In en, this message translates to:
  /// **'Beginner walkthroughs and safe SOS simulation'**
  String get settingsHelpSectionSub;

  /// No description provided for @settingsGuideRowTitle.
  ///
  /// In en, this message translates to:
  /// **'User Guide & SOS Practice'**
  String get settingsGuideRowTitle;

  /// No description provided for @settingsGuideRowSub.
  ///
  /// In en, this message translates to:
  /// **'9-step feature walkthrough with SOS practice option'**
  String get settingsGuideRowSub;

  /// No description provided for @settingsPracticeRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice SOS Mode'**
  String get settingsPracticeRowTitle;

  /// No description provided for @settingsPracticeRowSub.
  ///
  /// In en, this message translates to:
  /// **'Dry-run simulation with sample data (never sends SMS)'**
  String get settingsPracticeRowSub;

  /// No description provided for @settingsSimulationBadge.
  ///
  /// In en, this message translates to:
  /// **'SIMULATION'**
  String get settingsSimulationBadge;

  /// No description provided for @settingsLabsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Experimental Labs'**
  String get settingsLabsSectionTitle;

  /// No description provided for @settingsLabsSectionSub.
  ///
  /// In en, this message translates to:
  /// **'Isolated prototypes kept separate from production map'**
  String get settingsLabsSectionSub;

  /// No description provided for @settingsSatelliteTitle.
  ///
  /// In en, this message translates to:
  /// **'Satellite Map PoC (MapLibre)'**
  String get settingsSatelliteTitle;

  /// No description provided for @settingsIsolatedBadge.
  ///
  /// In en, this message translates to:
  /// **'ISOLATED POC'**
  String get settingsIsolatedBadge;

  /// No description provided for @settingsSatelliteDesc.
  ///
  /// In en, this message translates to:
  /// **'Tests OpenAerialMap, Esri World Imagery evaluation tiles, and OpenFreeMap labels separately from the main Stage 1–9 map.'**
  String get settingsSatelliteDesc;

  /// No description provided for @settingsSatelliteBtn.
  ///
  /// In en, this message translates to:
  /// **'Open Satellite Map PoC (MapLibre)'**
  String get settingsSatelliteBtn;

  /// No description provided for @settingsPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Emergency Notice'**
  String get settingsPrivacyTitle;

  /// No description provided for @settingsPrivacyMessage.
  ///
  /// In en, this message translates to:
  /// **'SafeRoute never continuously tracks or transmits your GPS location without explicit permission. In immediate danger, always dial 112 directly.'**
  String get settingsPrivacyMessage;

  /// No description provided for @aiScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Assistant'**
  String get aiScreenTitle;

  /// No description provided for @aiClearChatTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get aiClearChatTooltip;

  /// No description provided for @aiConversationClearedMsg.
  ///
  /// In en, this message translates to:
  /// **'Conversation cleared for this session.'**
  String get aiConversationClearedMsg;

  /// No description provided for @aiStatusCheckingPill.
  ///
  /// In en, this message translates to:
  /// **'CHECKING...'**
  String get aiStatusCheckingPill;

  /// No description provided for @aiStatusLivePill.
  ///
  /// In en, this message translates to:
  /// **'LIVE AI'**
  String get aiStatusLivePill;

  /// No description provided for @aiStatusOfflinePill.
  ///
  /// In en, this message translates to:
  /// **'OFFLINE GUIDANCE'**
  String get aiStatusOfflinePill;

  /// No description provided for @aiOfflineNotLiveBadge.
  ///
  /// In en, this message translates to:
  /// **'OFFLINE GUIDANCE — NOT LIVE AI'**
  String get aiOfflineNotLiveBadge;

  /// No description provided for @aiSafetyBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Informational guidance only — never guarantees safety, contacts police, or triggers SOS/SMS. In danger, dial 112.'**
  String get aiSafetyBannerMessage;

  /// No description provided for @aiNearbyToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby Help Lookup (Consent Opt-In)'**
  String get aiNearbyToggleTitle;

  /// No description provided for @aiNearbyToggleOnSub.
  ///
  /// In en, this message translates to:
  /// **'Consented • Approximate GPS used only for OpenStreetMap help points'**
  String get aiNearbyToggleOnSub;

  /// No description provided for @aiNearbyToggleOffSub.
  ///
  /// In en, this message translates to:
  /// **'OFF by default • No location shared with AI'**
  String get aiNearbyToggleOffSub;

  /// No description provided for @aiConsentDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Location for Nearby Help?'**
  String get aiConsentDialogTitle;

  /// No description provided for @aiConsentDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Only if you allow this, SafeRoute will read a one-time approximate GPS position to look up nearby OpenStreetMap police stations and hospitals.\n\n• Stays OFF unless you turn it on.\n• Raw GPS coordinates, profile info, and trusted contacts are NEVER sent to Gemini.\n• SafeRoute cannot verify live opening hours or staffing.'**
  String get aiConsentDialogBody;

  /// No description provided for @aiConsentKeepOff.
  ///
  /// In en, this message translates to:
  /// **'Keep OFF'**
  String get aiConsentKeepOff;

  /// No description provided for @aiConsentAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow Nearby Lookup'**
  String get aiConsentAllow;

  /// No description provided for @aiGpsErrorFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not acquire GPS location. Nearby location sharing remains OFF.'**
  String get aiGpsErrorFallback;

  /// No description provided for @aiEmptyQueryError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a safety or SafeRoute question first.'**
  String get aiEmptyQueryError;

  /// No description provided for @aiSendErrorFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not complete that request. Try again or ask an offline question.'**
  String get aiSendErrorFallback;

  /// No description provided for @aiWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Hello! I am your SafeRoute Safety Assistant'**
  String get aiWelcomeTitle;

  /// No description provided for @aiWelcomeSubChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking whether live AI or offline guidance is active...'**
  String get aiWelcomeSubChecking;

  /// No description provided for @aiWelcomeSubLive.
  ///
  /// In en, this message translates to:
  /// **'Live AI is ready (with automatic Offline Guidance fallback if offline).'**
  String get aiWelcomeSubLive;

  /// No description provided for @aiWelcomeSubOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline Guidance is active — responses use prewritten SafeRoute help, not live AI.'**
  String get aiWelcomeSubOffline;

  /// No description provided for @aiWelcomeDesc.
  ///
  /// In en, this message translates to:
  /// **'Ask in simple words about route safety scores, using Emergency SOS safely, walking tips, or SafeRoute features. Chat history stays in memory for this session only.'**
  String get aiWelcomeDesc;

  /// No description provided for @aiSuggestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested questions'**
  String get aiSuggestedTitle;

  /// No description provided for @aiChipSafetyScore.
  ///
  /// In en, this message translates to:
  /// **'How does my safety score work?'**
  String get aiChipSafetyScore;

  /// No description provided for @aiChipSos.
  ///
  /// In en, this message translates to:
  /// **'How do I use SOS?'**
  String get aiChipSos;

  /// No description provided for @aiChipNearbyHelp.
  ///
  /// In en, this message translates to:
  /// **'How can I find nearby help?'**
  String get aiChipNearbyHelp;

  /// No description provided for @aiChipTips.
  ///
  /// In en, this message translates to:
  /// **'Give me some safety tips.'**
  String get aiChipTips;

  /// No description provided for @aiInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about safety tips, routes, or SOS...'**
  String get aiInputHint;

  /// No description provided for @aiSendBtn.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get aiSendBtn;

  /// No description provided for @aiVerifiedOsmTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified OpenStreetMap Nearby Help Points'**
  String get aiVerifiedOsmTitle;

  /// No description provided for @aiTypingText.
  ///
  /// In en, this message translates to:
  /// **'SafeRoute Assistant is preparing guidance...'**
  String get aiTypingText;

  /// No description provided for @offlineReasonNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'(Live assistant is currently unavailable; showing prewritten offline guidance.)'**
  String get offlineReasonNotConfigured;

  /// No description provided for @offlineReasonTimeout.
  ///
  /// In en, this message translates to:
  /// **'(Live AI timed out; showing prewritten offline guidance.)'**
  String get offlineReasonTimeout;

  /// No description provided for @offlineReasonRateLimited.
  ///
  /// In en, this message translates to:
  /// **'(Live AI rate limit reached; showing prewritten offline guidance.)'**
  String get offlineReasonRateLimited;

  /// No description provided for @offlineReasonAuthError.
  ///
  /// In en, this message translates to:
  /// **'(Live AI credentials unavailable on the server; showing prewritten offline guidance.)'**
  String get offlineReasonAuthError;

  /// No description provided for @offlineReasonBackendError.
  ///
  /// In en, this message translates to:
  /// **'(Live assistant is temporarily unavailable; showing prewritten offline guidance.)'**
  String get offlineReasonBackendError;

  /// No description provided for @offlineReasonNetwork.
  ///
  /// In en, this message translates to:
  /// **'(No internet connection detected; showing prewritten offline guidance.)'**
  String get offlineReasonNetwork;

  /// No description provided for @offlineReasonDefault.
  ///
  /// In en, this message translates to:
  /// **'(Live AI is currently unavailable; showing prewritten offline guidance.)'**
  String get offlineReasonDefault;

  /// No description provided for @offlineNearbyRefusalBody.
  ///
  /// In en, this message translates to:
  /// **'Live OpenStreetMap lookup is unavailable right now, so I cannot check or invent any nearby police stations, hospitals, addresses, or opening hours while offline.\n\nHow SafeRoute Nearby Help works when online:\n• Tap \"Help Points\" on the Map (or choose the \"Police\" or \"Hospitals\" filter chips at the top).\n• Wait a few seconds for genuine nearby OpenStreetMap Overpass/Nominatim locations to load.\n• Switch cleanly between \"All\", \"Police\", and \"Hospitals\" inside the sheet without closing it.\n• Tap any listing to focus it on the map, or tap \"Open Directions\" to open Google Maps or your browser.\n\nImportant notice: Help Point names, addresses, and hours come from OpenStreetMap contributors. SafeRoute cannot confirm whether a clinic or police post is currently open, staffed, or accepting walk-ins.\n\nIf you need urgent help right now, dial your local emergency helpline directly (for example 112 Emergency, 1091 Women Helpline, or 108 Ambulance).'**
  String get offlineNearbyRefusalBody;

  /// No description provided for @offlineSafetyScoresBody.
  ///
  /// In en, this message translates to:
  /// **'How SafeRoute Route Safety Scores Work (0–100 Scale):\nSafeRoute compares available walking paths using five transparent rule-based factors (weights sum to 100%):\n1. Street Lighting & Visibility — 25% (evaluates street lighting coverage & time-of-day solar model)\n2. Community Safety Reports — 25% (nearby recent user hazard reports & severity)\n3. Road & Area Characteristics — 20% (pedestrian walkways & urban street activity)\n4. Nearby Emergency Services — 20% (proximity to documented police stations & hospitals)\n5. Data Availability & Reliability — 10% (completeness of underlying map data)\n\nRisk Thresholds: Low Risk >= 75 • Medium Risk 50–74 • High Risk < 50.\n\nUsing Alternative Routes:\n• Scroll horizontally across Route 1 (\"SAFEST\") and Route 2 (\"ALT\") cards to compare scores, distances, and walk times.\n• Tap any route card to highlight its path on the map and update the recommendation banner and score index.\n• Tap \"Factors\" inside the Safety Index card to inspect all 5 weighted factor scores (Street Lighting, Community Reports, Road Type, Nearby Help, and Data Coverage).\n• Review the contextual safety tips listed below the factor bars for your chosen path.\n\nImportant Limitation: Safety scores are informational rule-based estimates derived from map attributes, time of day, and unverified/demo hazard notices. They do NOT monitor live CCTV or real-time crime and never guarantee personal safety.'**
  String get offlineSafetyScoresBody;

  /// No description provided for @offlineSosBody.
  ///
  /// In en, this message translates to:
  /// **'How Emergency SOS Works in SafeRoute:\n• In the SOS tab, tap the large red \"SOS — TAP FOR HELP\" button (at least 1 trusted contact must be selected).\n• Review the \"Confirm Emergency SOS\" dialog: check the GPS link, add an optional note, and tick the required explicit consent box.\n• Tap \"Confirm & Prepare Alert\" to generate your formatted emergency message and backend demo record.\n• Tap \"Open Device SMS\" to open your messaging app pre-filled — review the message and press Send yourself, or tap 112 / 1091 / 108 to confirm opening your phone dialer.\n\nCritical Reality Check:\nSafeRoute prepares an SMS handoff and opens your device messaging app — YOU must press Send inside your SMS app for messages to leave your phone. Police or 112 are never contacted automatically; dial 112 directly in immediate danger.\n\nWant to rehearse safely? Open SOS -> \"Start Safe SOS Simulation\" (or Settings -> Practice SOS Mode) to walk through all 5 simulation steps using sample data without sending SMS or calling anyone.'**
  String get offlineSosBody;

  /// No description provided for @offlineWomensSafetyTipsBody.
  ///
  /// In en, this message translates to:
  /// **'Practical Walking Safety Guidance:\n1. Prefer well-lit main streets with open shops and regular pedestrian or commercial activity.\n2. Keep at least one trusted contact informed of your planned route and expected arrival time.\n3. Stay aware of your surroundings — keep phone battery charged and lower headphone volume in quiet areas.\n4. If you feel followed or uncomfortable, step into an open public venue (store, pharmacy, cafe, transit kiosk) and call a trusted contact or 112 / 1091 directly.\n5. In SafeRoute, compare Alternative Routes on the Map before starting and keep Trusted Contacts selected in Profile.\n\nReminder: Safety tips and scores are advisory only and never guarantee personal safety.'**
  String get offlineWomensSafetyTipsBody;

  /// No description provided for @offlineGuideOverviewIntro.
  ///
  /// In en, this message translates to:
  /// **'SafeRoute Interactive User Guide Covers 9 Core Features:'**
  String get offlineGuideOverviewIntro;

  /// No description provided for @offlineGuideOverviewPrompt.
  ///
  /// In en, this message translates to:
  /// **'Ask me about any topic above (for example: \"5 safety score factors\", \"how SOS works\", \"community reports\", or \"night walking safety tips\").'**
  String get offlineGuideOverviewPrompt;

  /// No description provided for @offlineGeneralIntro.
  ///
  /// In en, this message translates to:
  /// **'I can help offline with SafeRoute questions, safety scores, SOS steps, and practical safety tips!'**
  String get offlineGeneralIntro;

  /// No description provided for @guideHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home Dashboard'**
  String get guideHomeTitle;

  /// No description provided for @guideHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your starting point for navigation tools, backend status, and SOS access.'**
  String get guideHomeSubtitle;

  /// No description provided for @guideHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Home Dashboard\nThe Home tab gives you a calm overview without clutter. From here you can jump directly to destination search, open Nearby Help, check community reports, inspect server connectivity, or reach Emergency SOS.\n\nSteps:\n• Check the top-right status pill (\"API Connected\" or \"API Offline\") — tap it anytime to re-check backend connectivity.\n• Tap \"Search safe destination...\" to jump straight to the Map tab and plan a walk.\n• Use the 4 feature cards (\"Safe Routes\", \"SOS Handoff\", \"Safety Reports\", \"Nearby Help\") as one-tap shortcuts.\n• Tap the settings gear icon at the top right to view safety preferences and connectivity diagnostics.\n\nNote (About Sample & Demo Information): Sign-in accounts and profile details use Local Demo Mode on your device. Home overview cards labeled SAMPLE / MODEL INFO explain capabilities rather than showing live crime or street-sensor streams.'**
  String get guideHomeBody;

  /// No description provided for @guideMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Map & Current Location'**
  String get guideMapTitle;

  /// No description provided for @guideMapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View OpenStreetMap streets and request your live GPS position safely.'**
  String get guideMapSubtitle;

  /// No description provided for @guideMapBody.
  ///
  /// In en, this message translates to:
  /// **'Map & Current Location\nSafeRoute displays interactive OpenStreetMap street maps centered around your current position. GPS is requested only when needed for navigation, reporting, or SOS — never tracked secretly in the background.\n\nSteps:\n• Allow location permission when prompted so SafeRoute can center the map on your position.\n• Look at the bottom status card to confirm \"ACQUIRED\" coordinates and accuracy in meters.\n• Use the floating \"+\" and \"-\" buttons on the right to zoom, or tap the target button to recenter on yourself.\n• Tap the top-right location icon anytime if you walked to a new spot and want a fresh GPS reading.\n\nNote (Map & GPS Availability): Map tiles and addresses rely on public OpenStreetMap services and active device GPS permissions. Indoors or on emulators without a mock location fix, GPS may stay pending until granted or set.'**
  String get guideMapBody;

  /// No description provided for @guideSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Destination Search'**
  String get guideSearchTitle;

  /// No description provided for @guideSearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find landmarks, bus stops, stations, and streets before you start walking.'**
  String get guideSearchSubtitle;

  /// No description provided for @guideSearchBody.
  ///
  /// In en, this message translates to:
  /// **'Destination Search\nType any nearby destination in the white search bar at the top of the Map screen. Matching places from OpenStreetMap Nominatim appear automatically after a short pause so you can pick the exact spot.\n\nSteps:\n• Tap the \"Search destination...\" bar at the top of the Map screen and type a landmark, road, or station name.\n• Wait briefly (under a second) for Nominatim suggestions to load below the bar.\n• Tap the matching place in the list to place a red destination flag on the map.\n• Tap the clear (\"X\") icon inside the search bar or \"Clear\" on the bottom card anytime to start over.\n\nNote (Public Search Rate Limits): Public OpenStreetMap Nominatim servers limit rapid requests. If a search fails or returns no matches, wait a few seconds or try a clearer street or landmark name.'**
  String get guideSearchBody;

  /// No description provided for @guideRoutesTitle.
  ///
  /// In en, this message translates to:
  /// **'Walking Route Generation'**
  String get guideRoutesTitle;

  /// No description provided for @guideRoutesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate practical pedestrian walking paths from your live GPS location.'**
  String get guideRoutesSubtitle;

  /// No description provided for @guideRoutesBody.
  ///
  /// In en, this message translates to:
  /// **'Walking Route Generation\nAs soon as you choose a destination with GPS active, SafeRoute requests pedestrian walking routes from OpenStreetMap OSRM and calculates walking distance and estimated walk duration.\n\nSteps:\n• Ensure your live GPS status shows ACQUIRED before or right after selecting a destination.\n• SafeRoute automatically fetches up to two practical walking routes and draws them on the map.\n• Check the Distance and Walk Time metric tiles for the currently selected route.\n• Tap \"Fit Map\" to zoom out smoothly and see your entire walking path from start to finish.\n\nNote (Routing Data Disclosure): Walking directions come from OpenStreetMap road and footpath data. Temporary construction, closed gates, or local obstructions may not appear on the map — always follow real-world sidewalks and signals.'**
  String get guideRoutesBody;

  /// No description provided for @guideSafetyScoresTitle.
  ///
  /// In en, this message translates to:
  /// **'Alternative Routes & Safety Scores'**
  String get guideSafetyScoresTitle;

  /// No description provided for @guideSafetyScoresSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compare alternative walking options with transparent 0–100 estimates.'**
  String get guideSafetyScoresSubtitle;

  /// No description provided for @guideReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Hazard Reports'**
  String get guideReportsTitle;

  /// No description provided for @guideReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View nearby hazard notices and submit anonymous concern reports.'**
  String get guideReportsSubtitle;

  /// No description provided for @guideReportsBody.
  ///
  /// In en, this message translates to:
  /// **'Community Hazard Reports\nTravelers can view nearby hazard pins (like broken streetlights or dark stretches) and anonymously flag new concerns at their current GPS location to inform others nearby.\n\nSteps:\n• Tap the \"Reports\" filter chip on the Map or tap any colored hazard marker on the map to read details.\n• To report an issue where you are standing, tap the amber \"Report\" button on the left side of the Map.\n• Wait for your GPS coordinates to lock, choose a category (e.g., Broken Streetlight), optionally add a brief description without personal details, and tap \"Submit Report\".\n• Look out for \"Pending\", \"DEMO SAMPLE\", and \"Older (>48h)\" badges when reading any report.\n\nNote (Unverified & In-Memory Report Storage): Community reports are user-submitted, NOT automatically verified, and NOT sent to police. Sample reports labeled DEMO SAMPLE exist for demonstration, and backend report storage resets when the server restarts.'**
  String get guideReportsBody;

  /// No description provided for @guideNearbyHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby Police Stations & Hospitals'**
  String get guideNearbyHelpTitle;

  /// No description provided for @guideNearbyHelpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover real OpenStreetMap public help locations and open walking directions.'**
  String get guideNearbyHelpSubtitle;

  /// No description provided for @guideProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & Trusted Contacts'**
  String get guideProfileTitle;

  /// No description provided for @guideProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage the people who will be included when you prepare an SOS alert.'**
  String get guideProfileSubtitle;

  /// No description provided for @guideProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Profile & Trusted Contacts\nYour Profile screen holds your trusted emergency contact list. Choosing who is checked determines whose phone numbers are prefilled if you activate Emergency SOS.\n\nSteps:\n• Open the Profile tab at the bottom right to inspect your Demo Profile card and contact list.\n• Use the checkbox beside each contact to include or exclude them from SOS alert preparation.\n• Tap \"Add Contact\" to save a family member, friend, or guardian with their name, phone, and relation.\n• Keep at least 1 trusted contact checked — Emergency SOS will ask you to select someone before activating.\n\nNote (Demo Profile Disclosure): Sample identity details (\"Ananya Sharma\" / \"DEMO PROFILE\") are stored locally for demonstration without cloud account sync. Always verify real phone numbers when testing with people you trust.'**
  String get guideProfileBody;

  /// No description provided for @guideSosTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency SOS Process'**
  String get guideSosTitle;

  /// No description provided for @guideSosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Consent-first alert preparation, manual SMS handoff, and hotline dialer.'**
  String get guideSosSubtitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navSos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get navSos;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get commonPrevious;

  /// No description provided for @commonFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get commonFinish;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get commonUpdate;

  /// No description provided for @mapScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Navigation Map'**
  String get mapScreenTitle;

  /// No description provided for @mapRefreshGpsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh GPS Position'**
  String get mapRefreshGpsTooltip;

  /// No description provided for @mapZoomInTooltip.
  ///
  /// In en, this message translates to:
  /// **'Zoom In'**
  String get mapZoomInTooltip;

  /// No description provided for @mapZoomOutTooltip.
  ///
  /// In en, this message translates to:
  /// **'Zoom Out'**
  String get mapZoomOutTooltip;

  /// No description provided for @mapRecenterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Recenter on My Location'**
  String get mapRecenterTooltip;

  /// No description provided for @mapSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search destination (e.g. Central Station)...'**
  String get mapSearchHint;

  /// No description provided for @mapFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get mapFilterAll;

  /// No description provided for @mapFilterRoutes.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get mapFilterRoutes;

  /// No description provided for @mapFilterReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get mapFilterReports;

  /// No description provided for @mapFilterHelpPoints.
  ///
  /// In en, this message translates to:
  /// **'Help Points'**
  String get mapFilterHelpPoints;

  /// No description provided for @mapFilterPolice.
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get mapFilterPolice;

  /// No description provided for @mapFilterHospitals.
  ///
  /// In en, this message translates to:
  /// **'Hospitals'**
  String get mapFilterHospitals;

  /// No description provided for @mapNoMatchesFound.
  ///
  /// In en, this message translates to:
  /// **'No matching destinations found. Try another landmark or street.'**
  String get mapNoMatchesFound;

  /// No description provided for @mapDetectGpsFirst.
  ///
  /// In en, this message translates to:
  /// **'Please detect your current GPS location first to generate walking routes.'**
  String get mapDetectGpsFirst;

  /// No description provided for @mapCenteredGpsMsg.
  ///
  /// In en, this message translates to:
  /// **'Map centered to your current GPS position.'**
  String get mapCenteredGpsMsg;

  /// No description provided for @mapSelectDestCompareMsg.
  ///
  /// In en, this message translates to:
  /// **'Select a destination above to compare alternative safe routes.'**
  String get mapSelectDestCompareMsg;

  /// No description provided for @mapActionReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get mapActionReport;

  /// No description provided for @mapActionReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get mapActionReports;

  /// No description provided for @mapActionHelpPoints.
  ///
  /// In en, this message translates to:
  /// **'Help Points'**
  String get mapActionHelpPoints;

  /// No description provided for @mapReportSubmittedMsg.
  ///
  /// In en, this message translates to:
  /// **'Community report ({category}) submitted — unverified.'**
  String mapReportSubmittedMsg(String category);

  /// No description provided for @mapStatusUpdatedMsg.
  ///
  /// In en, this message translates to:
  /// **'Report status updated to {status}.'**
  String mapStatusUpdatedMsg(String status);

  /// No description provided for @mapDirectionsErrorMsg.
  ///
  /// In en, this message translates to:
  /// **'No browser or map app available.'**
  String get mapDirectionsErrorMsg;

  /// No description provided for @mapCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get mapCopyLink;

  /// No description provided for @mapRouteToLabel.
  ///
  /// In en, this message translates to:
  /// **'Route to {destination}'**
  String mapRouteToLabel(String destination);

  /// No description provided for @mapSelectedDestination.
  ///
  /// In en, this message translates to:
  /// **'Selected Destination'**
  String get mapSelectedDestination;

  /// No description provided for @mapGeneratingRoutes.
  ///
  /// In en, this message translates to:
  /// **'Generating walking routes & comparing safety scores...'**
  String get mapGeneratingRoutes;

  /// No description provided for @mapMetricDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get mapMetricDistance;

  /// No description provided for @mapMetricWalkTime.
  ///
  /// In en, this message translates to:
  /// **'Walk Time'**
  String get mapMetricWalkTime;

  /// No description provided for @mapOsrmMultiRoute.
  ///
  /// In en, this message translates to:
  /// **'Multiple Routes'**
  String get mapOsrmMultiRoute;

  /// No description provided for @mapRouteCalcViaOsrm.
  ///
  /// In en, this message translates to:
  /// **'Walking route calculated via OpenStreetMap'**
  String get mapRouteCalcViaOsrm;

  /// No description provided for @mapFitMap.
  ///
  /// In en, this message translates to:
  /// **'Fit Map'**
  String get mapFitMap;

  /// No description provided for @mapClearRoutes.
  ///
  /// In en, this message translates to:
  /// **'Clear Routes'**
  String get mapClearRoutes;

  /// No description provided for @mapCalculateCompare.
  ///
  /// In en, this message translates to:
  /// **'Calculate & Compare Routes...'**
  String get mapCalculateCompare;

  /// No description provided for @mapCompareSafeRoutes.
  ///
  /// In en, this message translates to:
  /// **'Compare Safe Routes'**
  String get mapCompareSafeRoutes;

  /// No description provided for @mapRoutesAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} Walking Routes Available'**
  String mapRoutesAvailable(int count);

  /// No description provided for @mapCompareSafestHint.
  ///
  /// In en, this message translates to:
  /// **'Compare options below — Safest route selected'**
  String get mapCompareSafestHint;

  /// No description provided for @mapCalculatingScores.
  ///
  /// In en, this message translates to:
  /// **'Calculating safety scores...'**
  String get mapCalculatingScores;

  /// No description provided for @mapCompareRoutesTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare Walking Routes ({count})'**
  String mapCompareRoutesTitle(int count);

  /// No description provided for @mapRouteNumber.
  ///
  /// In en, this message translates to:
  /// **'Route {index}'**
  String mapRouteNumber(int index);

  /// No description provided for @mapBadgeSafest.
  ///
  /// In en, this message translates to:
  /// **'SAFEST'**
  String get mapBadgeSafest;

  /// No description provided for @mapBadgeAlt.
  ///
  /// In en, this message translates to:
  /// **'ALT'**
  String get mapBadgeAlt;

  /// No description provided for @mapScoringProgress.
  ///
  /// In en, this message translates to:
  /// **'Scoring...'**
  String get mapScoringProgress;

  /// No description provided for @mapRecommendedBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'RECOMMENDED SAFE ROUTE'**
  String get mapRecommendedBannerTitle;

  /// No description provided for @mapAlternativeBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'ALTERNATIVE ROUTE SELECTED'**
  String get mapAlternativeBannerTitle;

  /// No description provided for @mapSwitchToSafest.
  ///
  /// In en, this message translates to:
  /// **'Switch to Safest'**
  String get mapSwitchToSafest;

  /// No description provided for @mapRouteSafetyIndex.
  ///
  /// In en, this message translates to:
  /// **'{routeName} Safety Index'**
  String mapRouteSafetyIndex(String routeName);

  /// No description provided for @mapScoreOutOf100.
  ///
  /// In en, this message translates to:
  /// **'Score: {score}/100'**
  String mapScoreOutOf100(int score);

  /// No description provided for @mapOfflineEstimate.
  ///
  /// In en, this message translates to:
  /// **'Offline Estimate'**
  String get mapOfflineEstimate;

  /// No description provided for @mapHideFactors.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get mapHideFactors;

  /// No description provided for @mapShowFactors.
  ///
  /// In en, this message translates to:
  /// **'Factors'**
  String get mapShowFactors;

  /// No description provided for @mapFactorContributionsHeading.
  ///
  /// In en, this message translates to:
  /// **'SAFETY FACTOR CONTRIBUTIONS'**
  String get mapFactorContributionsHeading;

  /// No description provided for @mapSafetyTipsHeading.
  ///
  /// In en, this message translates to:
  /// **'Safety Tips for this Route'**
  String get mapSafetyTipsHeading;

  /// No description provided for @mapSafetyNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Advisory & Data Notice'**
  String get mapSafetyNoticeTitle;

  /// No description provided for @mapRecommendationReasonPrefix.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String mapRecommendationReasonPrefix(String reason);

  /// No description provided for @mapRecReasonFormatted.
  ///
  /// In en, this message translates to:
  /// **'Recommended for Safety: Highest safety score ({score}/100, {risk}) with favorable pedestrian lighting ({lighting}/100) and walkway infrastructure.'**
  String mapRecReasonFormatted(int score, String risk, int lighting);

  /// No description provided for @mapAltReasonFormatted.
  ///
  /// In en, this message translates to:
  /// **'Alternative route option ({score}/100 safety score, {diff} pts lower than recommended).'**
  String mapAltReasonFormatted(int score, int diff);

  /// No description provided for @mapWeightTag.
  ///
  /// In en, this message translates to:
  /// **'{percent}% wt'**
  String mapWeightTag(int percent);

  /// No description provided for @factorLightingName.
  ///
  /// In en, this message translates to:
  /// **'Street Lighting & Visibility'**
  String get factorLightingName;

  /// No description provided for @factorReportsName.
  ///
  /// In en, this message translates to:
  /// **'Community Safety Reports'**
  String get factorReportsName;

  /// No description provided for @factorRoadName.
  ///
  /// In en, this message translates to:
  /// **'Road & Area Characteristics'**
  String get factorRoadName;

  /// No description provided for @factorEmergencyName.
  ///
  /// In en, this message translates to:
  /// **'Nearby Emergency Services'**
  String get factorEmergencyName;

  /// No description provided for @factorReliabilityName.
  ///
  /// In en, this message translates to:
  /// **'Data Coverage & Reliability'**
  String get factorReliabilityName;

  /// No description provided for @factorLightingDayDetail.
  ///
  /// In en, this message translates to:
  /// **'Daylight navigation with clear path visibility.'**
  String get factorLightingDayDetail;

  /// No description provided for @factorLightingNightDetail.
  ///
  /// In en, this message translates to:
  /// **'Night-time route estimate with reduced ambient lighting.'**
  String get factorLightingNightDetail;

  /// No description provided for @factorReportsDetail.
  ///
  /// In en, this message translates to:
  /// **'Simulated and unverified community report baseline for pedestrian path.'**
  String get factorReportsDetail;

  /// No description provided for @factorRoadDetail.
  ///
  /// In en, this message translates to:
  /// **'Route follows pedestrian pathways and designated sidewalks.'**
  String get factorRoadDetail;

  /// No description provided for @factorEmergencyDetail.
  ///
  /// In en, this message translates to:
  /// **'Standard proximity to civic emergency and health centers.'**
  String get factorEmergencyDetail;

  /// No description provided for @factorReliabilityDetail.
  ///
  /// In en, this message translates to:
  /// **'Local offline scoring fallback while backend is unreachable.'**
  String get factorReliabilityDetail;

  /// No description provided for @riskLow.
  ///
  /// In en, this message translates to:
  /// **'Low Risk'**
  String get riskLow;

  /// No description provided for @riskMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium Risk'**
  String get riskMedium;

  /// No description provided for @riskHigh.
  ///
  /// In en, this message translates to:
  /// **'High Risk'**
  String get riskHigh;

  /// No description provided for @safetyDefaultDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Safety scores are informational estimates and do not guarantee personal safety. Always remain vigilant.'**
  String get safetyDefaultDisclaimer;

  /// No description provided for @safetyDefaultDataNotice.
  ///
  /// In en, this message translates to:
  /// **'Route comparison uses OpenStreetMap features and simulated community reports for demonstration.'**
  String get safetyDefaultDataNotice;

  /// No description provided for @safetyTipNight.
  ///
  /// In en, this message translates to:
  /// **'Stick to primary lit streets and avoid unlit shortcuts or alleyways.'**
  String get safetyTipNight;

  /// No description provided for @safetyTipContacts.
  ///
  /// In en, this message translates to:
  /// **'Keep trusted contacts informed of your expected arrival time.'**
  String get safetyTipContacts;

  /// No description provided for @safetyTipVigilant.
  ///
  /// In en, this message translates to:
  /// **'Stay attentive, avoid noise-canceling headphones, and keep your phone accessible.'**
  String get safetyTipVigilant;

  /// No description provided for @safetyTipSosReady.
  ///
  /// In en, this message translates to:
  /// **'Have the SafeRoute Emergency SOS button ready on your screen if needed.'**
  String get safetyTipSosReady;

  /// No description provided for @mapYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your Live Location'**
  String get mapYourLocation;

  /// No description provided for @mapAcquiringGps.
  ///
  /// In en, this message translates to:
  /// **'Acquiring GPS Position...'**
  String get mapAcquiringGps;

  /// No description provided for @mapStatusAcquired.
  ///
  /// In en, this message translates to:
  /// **'ACQUIRED'**
  String get mapStatusAcquired;

  /// No description provided for @mapStatusPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get mapStatusPending;

  /// No description provided for @mapCoordsAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Lat: {lat}, Lng: {lng} • Accuracy ±{acc}m'**
  String mapCoordsAccuracy(String lat, String lng, int acc);

  /// No description provided for @mapWaitingGpsFix.
  ///
  /// In en, this message translates to:
  /// **'Waiting for GPS fix...'**
  String get mapWaitingGpsFix;

  /// No description provided for @mapOsmAttribution.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap'**
  String get mapOsmAttribution;

  /// No description provided for @mapOpenDirections.
  ///
  /// In en, this message translates to:
  /// **'Open Directions'**
  String get mapOpenDirections;

  /// No description provided for @mapAllHelpPoints.
  ///
  /// In en, this message translates to:
  /// **'All Help Points'**
  String get mapAllHelpPoints;

  /// No description provided for @mapEnableGps.
  ///
  /// In en, this message translates to:
  /// **'Enable GPS'**
  String get mapEnableGps;

  /// No description provided for @mapAppSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get mapAppSettings;

  /// No description provided for @mapRetryLocation.
  ///
  /// In en, this message translates to:
  /// **'Retry Location'**
  String get mapRetryLocation;

  /// No description provided for @locationDisabledError.
  ///
  /// In en, this message translates to:
  /// **'Location services (GPS) are turned off on your device. Please turn on GPS.'**
  String get locationDisabledError;

  /// No description provided for @locationDeniedError.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied. SafeRoute needs GPS access to detect your live position.'**
  String get locationDeniedError;

  /// No description provided for @locationDeniedForeverError.
  ///
  /// In en, this message translates to:
  /// **'Location permission is permanently denied in settings. Please enable it in App Settings.'**
  String get locationDeniedForeverError;

  /// No description provided for @geocodingRateLimitError.
  ///
  /// In en, this message translates to:
  /// **'Search rate limit reached. Please wait a moment before searching again.'**
  String get geocodingRateLimitError;

  /// No description provided for @geocodingOfflineError.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network to search destinations.'**
  String get geocodingOfflineError;

  /// No description provided for @geocodingTimeoutError.
  ///
  /// In en, this message translates to:
  /// **'Destination search timed out. Please try again.'**
  String get geocodingTimeoutError;

  /// No description provided for @geocodingUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response from search service.'**
  String get geocodingUnexpectedError;

  /// No description provided for @routingNoRouteError.
  ///
  /// In en, this message translates to:
  /// **'No route found between the specified points.'**
  String get routingNoRouteError;

  /// No description provided for @routingOfflineError.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network to calculate walking routes.'**
  String get routingOfflineError;

  /// No description provided for @routingTimeoutError.
  ///
  /// In en, this message translates to:
  /// **'Route calculation timed out. Please try again.'**
  String get routingTimeoutError;

  /// No description provided for @routingServiceError.
  ///
  /// In en, this message translates to:
  /// **'Could not calculate a pedestrian route right now. Try another destination.'**
  String get routingServiceError;

  /// No description provided for @reportCatStreetlight.
  ///
  /// In en, this message translates to:
  /// **'Broken Streetlight'**
  String get reportCatStreetlight;

  /// No description provided for @reportCatDarkRoad.
  ///
  /// In en, this message translates to:
  /// **'Dark Road'**
  String get reportCatDarkRoad;

  /// No description provided for @reportCatHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment Concern'**
  String get reportCatHarassment;

  /// No description provided for @reportCatSuspicious.
  ///
  /// In en, this message translates to:
  /// **'Suspicious Activity'**
  String get reportCatSuspicious;

  /// No description provided for @reportCatObstruction.
  ///
  /// In en, this message translates to:
  /// **'Road Obstruction'**
  String get reportCatObstruction;

  /// No description provided for @reportCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportCatOther;

  /// No description provided for @reportStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get reportStatusPending;

  /// No description provided for @reportStatusReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get reportStatusReviewed;

  /// No description provided for @reportStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get reportStatusResolved;

  /// No description provided for @reportUnverifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Community-submitted (Unverified)'**
  String get reportUnverifiedBadge;

  /// No description provided for @reportDemoSampleBadge.
  ///
  /// In en, this message translates to:
  /// **'DEMO SAMPLE'**
  String get reportDemoSampleBadge;

  /// No description provided for @reportOlderBadge.
  ///
  /// In en, this message translates to:
  /// **'Older (>48h)'**
  String get reportOlderBadge;

  /// No description provided for @reportNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No additional description provided.'**
  String get reportNoDescription;

  /// No description provided for @reportReportedAt.
  ///
  /// In en, this message translates to:
  /// **'Reported: {time}'**
  String reportReportedAt(String time);

  /// No description provided for @reportCoordinatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Coordinates: {lat}, {lng}'**
  String reportCoordinatesLabel(String lat, String lng);

  /// No description provided for @reportModeratorReview.
  ///
  /// In en, this message translates to:
  /// **'Moderator Review'**
  String get reportModeratorReview;

  /// No description provided for @reportModerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Moderate Report Status'**
  String get reportModerateTitle;

  /// No description provided for @reportModerateDesc.
  ///
  /// In en, this message translates to:
  /// **'Status updates require moderator authorization to prevent unverified tampering.'**
  String get reportModerateDesc;

  /// No description provided for @reportStatusFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Report Status'**
  String get reportStatusFieldLabel;

  /// No description provided for @reportModeratorKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Moderator Authorization Key'**
  String get reportModeratorKeyLabel;

  /// No description provided for @reportModeratorKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter moderator key'**
  String get reportModeratorKeyHint;

  /// No description provided for @reportModeratorAuthError.
  ///
  /// In en, this message translates to:
  /// **'Moderator authorization failed. Valid moderator key required.'**
  String get reportModeratorAuthError;

  /// No description provided for @reportsSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Safety Reports'**
  String get reportsSheetTitle;

  /// No description provided for @reportsSheetCount.
  ///
  /// In en, this message translates to:
  /// **'{count} nearby reports'**
  String reportsSheetCount(int count);

  /// No description provided for @reportsRefreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh Reports'**
  String get reportsRefreshTooltip;

  /// No description provided for @reportsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No active community reports nearby.'**
  String get reportsEmptyTitle;

  /// No description provided for @reportsEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Reports are user-submitted and expire automatically.'**
  String get reportsEmptySub;

  /// No description provided for @reportsSubmitBtn.
  ///
  /// In en, this message translates to:
  /// **'Submit a Report'**
  String get reportsSubmitBtn;

  /// No description provided for @reportsDefaultDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Community reports are user-submitted and unverified. They expire automatically and are not sent to police.'**
  String get reportsDefaultDisclaimer;

  /// No description provided for @reportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Safety Concern'**
  String get reportDialogTitle;

  /// No description provided for @reportRequestingGps.
  ///
  /// In en, this message translates to:
  /// **'Requesting GPS permission & location...'**
  String get reportRequestingGps;

  /// No description provided for @reportLocationCoords.
  ///
  /// In en, this message translates to:
  /// **'Report Location: {lat}, {lng}'**
  String reportLocationCoords(String lat, String lng);

  /// No description provided for @reportGpsRequired.
  ///
  /// In en, this message translates to:
  /// **'GPS Location Required'**
  String get reportGpsRequired;

  /// No description provided for @reportRetryGps.
  ///
  /// In en, this message translates to:
  /// **'Retry GPS'**
  String get reportRetryGps;

  /// No description provided for @reportGpsSettings.
  ///
  /// In en, this message translates to:
  /// **'GPS Settings'**
  String get reportGpsSettings;

  /// No description provided for @reportSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get reportSelectCategory;

  /// No description provided for @reportDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Optional Description'**
  String get reportDescLabel;

  /// No description provided for @reportDescHint.
  ///
  /// In en, this message translates to:
  /// **'Describe issue briefly (avoid personal info)'**
  String get reportDescHint;

  /// No description provided for @reportAnonymousNotice.
  ///
  /// In en, this message translates to:
  /// **'Submitted anonymously without your name or phone number. Community reports are unverified and not automatically sent to police.'**
  String get reportAnonymousNotice;

  /// No description provided for @reportSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit Report'**
  String get reportSubmitButton;

  /// No description provided for @reportDuplicateError.
  ///
  /// In en, this message translates to:
  /// **'A \'{category}\' report was already submitted nearby ({meters}m away) within the last 30 minutes.'**
  String reportDuplicateError(String category, int meters);

  /// No description provided for @helpSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby Help Points (OpenStreetMap)'**
  String get helpSheetTitle;

  /// No description provided for @helpSheetCount.
  ///
  /// In en, this message translates to:
  /// **'{count} nearby places shown'**
  String helpSheetCount(int count);

  /// No description provided for @helpSheetGpsNeeded.
  ///
  /// In en, this message translates to:
  /// **'GPS location needed for nearby lookup'**
  String get helpSheetGpsNeeded;

  /// No description provided for @helpRefreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh Help Points'**
  String get helpRefreshTooltip;

  /// No description provided for @helpGpsRequiredMsg.
  ///
  /// In en, this message translates to:
  /// **'GPS location permission is required to search nearby police stations and hospitals.'**
  String get helpGpsRequiredMsg;

  /// No description provided for @helpFetchingMsg.
  ///
  /// In en, this message translates to:
  /// **'Fetching genuine OpenStreetMap locations...'**
  String get helpFetchingMsg;

  /// No description provided for @helpOsmUnavailableMsg.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap data unavailable.'**
  String get helpOsmUnavailableMsg;

  /// No description provided for @helpNoneFoundMsg.
  ///
  /// In en, this message translates to:
  /// **'No police stations or hospitals found in OpenStreetMap near this location.'**
  String get helpNoneFoundMsg;

  /// No description provided for @helpSourceNoticeDefault.
  ///
  /// In en, this message translates to:
  /// **'Locations sourced from OpenStreetMap contributors. SafeRoute cannot verify whether any police station or hospital is currently open or staffed.'**
  String get helpSourceNoticeDefault;

  /// No description provided for @helpCatPoliceStation.
  ///
  /// In en, this message translates to:
  /// **'Police Station'**
  String get helpCatPoliceStation;

  /// No description provided for @helpCatHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get helpCatHospital;

  /// No description provided for @distanceMetersAway.
  ///
  /// In en, this message translates to:
  /// **'{meters} m away'**
  String distanceMetersAway(int meters);

  /// No description provided for @distanceKmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String distanceKmAway(String km);

  /// No description provided for @routeDistanceMeters.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String routeDistanceMeters(int meters);

  /// No description provided for @routeDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String routeDistanceKm(String km);

  /// No description provided for @routeTimeLessOneMin.
  ///
  /// In en, this message translates to:
  /// **'< 1 min'**
  String get routeTimeLessOneMin;

  /// No description provided for @routeTimeMins.
  ///
  /// In en, this message translates to:
  /// **'{mins} mins'**
  String routeTimeMins(int mins);

  /// No description provided for @routeTimeHr.
  ///
  /// In en, this message translates to:
  /// **'{hours} hr'**
  String routeTimeHr(int hours);

  /// No description provided for @routeTimeHrMin.
  ///
  /// In en, this message translates to:
  /// **'{hours} hr {mins} min'**
  String routeTimeHrMin(int hours, int mins);

  /// No description provided for @sosAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency SOS Center'**
  String get sosAppBarTitle;

  /// No description provided for @sosHotlinesTitle.
  ///
  /// In en, this message translates to:
  /// **'National Emergency Hotlines'**
  String get sosHotlinesTitle;

  /// No description provided for @sosHotlinesSub.
  ///
  /// In en, this message translates to:
  /// **'Opens your phone dialer after confirmation (never auto-calls)'**
  String get sosHotlinesSub;

  /// No description provided for @sosHotlineEmergency.
  ///
  /// In en, this message translates to:
  /// **'National Emergency'**
  String get sosHotlineEmergency;

  /// No description provided for @sosHotlineWomen.
  ///
  /// In en, this message translates to:
  /// **'Women Helpline'**
  String get sosHotlineWomen;

  /// No description provided for @sosHotlineAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Ambulance'**
  String get sosHotlineAmbulance;

  /// No description provided for @sosSafeguardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Emergency Safeguards'**
  String get sosSafeguardsTitle;

  /// No description provided for @sosSafeguardsBody.
  ///
  /// In en, this message translates to:
  /// **'SafeRoute does not track your GPS in the background and never sends carrier SMS or calls police/112 automatically. When using Open Device SMS, review the message and press Send inside your messaging app.'**
  String get sosSafeguardsBody;

  /// No description provided for @sosStatusReady.
  ///
  /// In en, this message translates to:
  /// **'READY'**
  String get sosStatusReady;

  /// No description provided for @sosStatusPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get sosStatusPending;

  /// No description provided for @sosStatusDemoOnly.
  ///
  /// In en, this message translates to:
  /// **'DEMO ONLY'**
  String get sosStatusDemoOnly;

  /// No description provided for @sosStatusSent.
  ///
  /// In en, this message translates to:
  /// **'OPENED IN APP (PRESS SEND)'**
  String get sosStatusSent;

  /// No description provided for @sosStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'FAILED'**
  String get sosStatusFailed;

  /// No description provided for @sosStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'CANCELLED'**
  String get sosStatusCancelled;

  /// No description provided for @sosStatusStopped.
  ///
  /// In en, this message translates to:
  /// **'STOPPED'**
  String get sosStatusStopped;

  /// No description provided for @sosBannerIdle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Protected: Location is requested only when you tap SOS ({count} contacts selected).'**
  String sosBannerIdle(int count);

  /// No description provided for @sosBannerPending.
  ///
  /// In en, this message translates to:
  /// **'Pending: Requesting GPS or preparing your SOS alert...'**
  String get sosBannerPending;

  /// No description provided for @sosBannerDemoOnly.
  ///
  /// In en, this message translates to:
  /// **'Demo Only: Alert recorded on backend. Use Open Device SMS below and press Send in your SMS app.'**
  String get sosBannerDemoOnly;

  /// No description provided for @sosBannerSent.
  ///
  /// In en, this message translates to:
  /// **'Handed off to device messaging app. Confirm by pressing Send in your messaging app.'**
  String get sosBannerSent;

  /// No description provided for @sosBannerFailed.
  ///
  /// In en, this message translates to:
  /// **'Server unavailable. Prepared alert & Google Maps link are ready locally for SMS or sharing.'**
  String get sosBannerFailed;

  /// No description provided for @sosBannerCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled: No alert was sent and location sharing is inactive.'**
  String get sosBannerCancelled;

  /// No description provided for @sosBannerStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped: SOS alert ended and no location sharing is active.'**
  String get sosBannerStopped;

  /// No description provided for @sosSirenArmed.
  ///
  /// In en, this message translates to:
  /// **'SIREN INDICATOR ARMED'**
  String get sosSirenArmed;

  /// No description provided for @sosGpsWarningBadge.
  ///
  /// In en, this message translates to:
  /// **'GPS WARNING'**
  String get sosGpsWarningBadge;

  /// No description provided for @sosTapForHelpBadge.
  ///
  /// In en, this message translates to:
  /// **'TAP FOR HELP'**
  String get sosTapForHelpBadge;

  /// No description provided for @sosTriggerAcquiringGps.
  ///
  /// In en, this message translates to:
  /// **'GETTING GPS...'**
  String get sosTriggerAcquiringGps;

  /// No description provided for @sosTriggerPreparing.
  ///
  /// In en, this message translates to:
  /// **'PREPARING...'**
  String get sosTriggerPreparing;

  /// No description provided for @sosHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to Prepare SOS Alert'**
  String get sosHeroTitle;

  /// No description provided for @sosHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Requires your explicit consent before sharing GPS or opening SMS.'**
  String get sosHeroSubtitle;

  /// No description provided for @sosTriggerSemantics.
  ///
  /// In en, this message translates to:
  /// **'Activate Emergency SOS confirmation flow'**
  String get sosTriggerSemantics;

  /// No description provided for @sosPendingGpsCard.
  ///
  /// In en, this message translates to:
  /// **'Pending: Requesting GPS permission & current location...'**
  String get sosPendingGpsCard;

  /// No description provided for @sosNeedContactSnack.
  ///
  /// In en, this message translates to:
  /// **'Select or add at least 1 trusted emergency contact before activating SOS.'**
  String get sosNeedContactSnack;

  /// No description provided for @sosPracticeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice SOS Safely'**
  String get sosPracticeCardTitle;

  /// No description provided for @sosPracticeBadge.
  ///
  /// In en, this message translates to:
  /// **'PRACTICE MODE'**
  String get sosPracticeBadge;

  /// No description provided for @sosPracticeCardDesc.
  ///
  /// In en, this message translates to:
  /// **'Rehearse every SOS step with sample contacts and sample GPS coordinates. Practice Mode never sends SMS or calls emergency services.'**
  String get sosPracticeCardDesc;

  /// No description provided for @sosStartPracticeBtn.
  ///
  /// In en, this message translates to:
  /// **'Start Safe SOS Simulation'**
  String get sosStartPracticeBtn;

  /// No description provided for @sosPreparedMessageHeading.
  ///
  /// In en, this message translates to:
  /// **'PREPARED SOS MESSAGE'**
  String get sosPreparedMessageHeading;

  /// No description provided for @sosOpenMapLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Open Map Link: {url}'**
  String sosOpenMapLinkLabel(String url);

  /// No description provided for @sosContactStatusesHeading.
  ///
  /// In en, this message translates to:
  /// **'CONTACT DELIVERY STATUS'**
  String get sosContactStatusesHeading;

  /// No description provided for @sosHandoffSectionHeading.
  ///
  /// In en, this message translates to:
  /// **'USER-CONFIRMED MESSAGING (PRESS SEND IN APP)'**
  String get sosHandoffSectionHeading;

  /// No description provided for @sosOpenSmsBtn.
  ///
  /// In en, this message translates to:
  /// **'Open Device SMS'**
  String get sosOpenSmsBtn;

  /// No description provided for @sosShareAppsBtn.
  ///
  /// In en, this message translates to:
  /// **'Share via Apps'**
  String get sosShareAppsBtn;

  /// No description provided for @sosCopyAlertBtn.
  ///
  /// In en, this message translates to:
  /// **'Copy Alert'**
  String get sosCopyAlertBtn;

  /// No description provided for @sosStopCancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Stop / Cancel Active Alert'**
  String get sosStopCancelBtn;

  /// No description provided for @sosCopiedSnack.
  ///
  /// In en, this message translates to:
  /// **'SOS message and location link copied to clipboard.'**
  String get sosCopiedSnack;

  /// No description provided for @sosNoSmsSnack.
  ///
  /// In en, this message translates to:
  /// **'No SMS app available on this device. Use Share via Apps or Copy Alert below.'**
  String get sosNoSmsSnack;

  /// No description provided for @sosContactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trusted Emergency Contacts'**
  String get sosContactsTitle;

  /// No description provided for @sosContactsAddFirstSub.
  ///
  /// In en, this message translates to:
  /// **'Select or add at least 1 contact to activate SOS'**
  String get sosContactsAddFirstSub;

  /// No description provided for @sosContactsSelectedSub.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total} selected for SOS'**
  String sosContactsSelectedSub(int selected, int total);

  /// No description provided for @sosAddBtn.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get sosAddBtn;

  /// No description provided for @sosNoContactsBanner.
  ///
  /// In en, this message translates to:
  /// **'No trusted contacts added. Tap \"Add\" above to add someone you trust.'**
  String get sosNoContactsBanner;

  /// No description provided for @sosOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS & Privacy Options'**
  String get sosOptionsTitle;

  /// No description provided for @sosSirenToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'Visual Siren Indicator'**
  String get sosSirenToggleTitle;

  /// No description provided for @sosSirenToggleSub.
  ///
  /// In en, this message translates to:
  /// **'High-visibility emergency banner indicator (on-screen visual only)'**
  String get sosSirenToggleSub;

  /// No description provided for @sosSirenActivatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Visual Siren indicator armed on screen (local visual deterrent).'**
  String get sosSirenActivatedSnack;

  /// No description provided for @sosSirenMutedSnack.
  ///
  /// In en, this message translates to:
  /// **'Deterrent siren muted.'**
  String get sosSirenMutedSnack;

  /// No description provided for @sosIncludeGpsToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'Include GPS Link After Confirmation'**
  String get sosIncludeGpsToggleTitle;

  /// No description provided for @sosIncludeGpsToggleSub.
  ///
  /// In en, this message translates to:
  /// **'Requests GPS only on SOS tap; requires confirmation to share'**
  String get sosIncludeGpsToggleSub;

  /// No description provided for @sosConfirmDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Emergency SOS'**
  String get sosConfirmDialogTitle;

  /// No description provided for @sosConfirmPendingBadge.
  ///
  /// In en, this message translates to:
  /// **'PENDING CONFIRMATION — Nothing sent yet'**
  String get sosConfirmPendingBadge;

  /// No description provided for @sosConfirmGpsReadyCoords.
  ///
  /// In en, this message translates to:
  /// **'GPS Location Ready ({lat}, {lng})'**
  String sosConfirmGpsReadyCoords(String lat, String lng);

  /// No description provided for @sosConfirmGpsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'GPS Location Unavailable'**
  String get sosConfirmGpsUnavailable;

  /// No description provided for @sosConfirmCouldNotAcquire.
  ///
  /// In en, this message translates to:
  /// **'Could not acquire live location.'**
  String get sosConfirmCouldNotAcquire;

  /// No description provided for @sosConfirmMapsLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Maps Link: {url}'**
  String sosConfirmMapsLinkLabel(String url);

  /// No description provided for @sosConfirmGpsWillNotAttach.
  ///
  /// In en, this message translates to:
  /// **'GPS link will NOT be attached unless checked below.'**
  String get sosConfirmGpsWillNotAttach;

  /// No description provided for @sosConfirmSelectedContacts.
  ///
  /// In en, this message translates to:
  /// **'Selected Contacts ({count}): {summary}'**
  String sosConfirmSelectedContacts(int count, String summary);

  /// No description provided for @sosConfirmPreparedHeading.
  ///
  /// In en, this message translates to:
  /// **'PREPARED EMERGENCY MESSAGE'**
  String get sosConfirmPreparedHeading;

  /// No description provided for @sosConfirmNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Optional Situation Note'**
  String get sosConfirmNoteLabel;

  /// No description provided for @sosConfirmNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Walking near MG Road metro exit'**
  String get sosConfirmNoteHint;

  /// No description provided for @sosConfirmIncludeGpsCheckbox.
  ///
  /// In en, this message translates to:
  /// **'Include my GPS coordinates & Google Maps link'**
  String get sosConfirmIncludeGpsCheckbox;

  /// No description provided for @sosConfirmNoGpsCheckbox.
  ///
  /// In en, this message translates to:
  /// **'GPS unavailable — alert prepared without coordinates'**
  String get sosConfirmNoGpsCheckbox;

  /// No description provided for @sosConfirmConsentCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I explicitly consent to share this SOS alert with the selected trusted contacts.'**
  String get sosConfirmConsentCheckbox;

  /// No description provided for @sosConfirmManualNotice.
  ///
  /// In en, this message translates to:
  /// **'Notice: SMS is not sent automatically (press Send in your SMS app). Police/112 are not contacted automatically.'**
  String get sosConfirmManualNotice;

  /// No description provided for @sosConfirmCancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel SOS'**
  String get sosConfirmCancelBtn;

  /// No description provided for @sosConfirmProceedBtn.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Prepare Alert'**
  String get sosConfirmProceedBtn;

  /// No description provided for @sosDialerTitle.
  ///
  /// In en, this message translates to:
  /// **'Call {label} ({number})?'**
  String sosDialerTitle(String number, String label);

  /// No description provided for @sosDialerBody.
  ///
  /// In en, this message translates to:
  /// **'SafeRoute will open your device phone dialer with {number}. SafeRoute never places automatic calls.'**
  String sosDialerBody(String number);

  /// No description provided for @sosDialerOpenBtn.
  ///
  /// In en, this message translates to:
  /// **'Open Dialer'**
  String get sosDialerOpenBtn;

  /// No description provided for @sosDialerFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Could not open phone dialer for {number} on this device.'**
  String sosDialerFailedSnack(String number);

  /// No description provided for @sosStatusLabelCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by User'**
  String get sosStatusLabelCancelled;

  /// No description provided for @sosStatusLabelStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped by User'**
  String get sosStatusLabelStopped;

  /// No description provided for @sosStatusLabelPending.
  ///
  /// In en, this message translates to:
  /// **'Pending — Contacting SafeRoute Service...'**
  String get sosStatusLabelPending;

  /// No description provided for @sosStatusLabelFailedLocal.
  ///
  /// In en, this message translates to:
  /// **'Server Unavailable (Prepared Locally)'**
  String get sosStatusLabelFailedLocal;

  /// No description provided for @sosStatusLabelHandedOff.
  ///
  /// In en, this message translates to:
  /// **'Handed Off to {channel} (User-Confirmed)'**
  String sosStatusLabelHandedOff(String channel);

  /// No description provided for @sosCancelledNotice.
  ///
  /// In en, this message translates to:
  /// **'SOS activation cancelled. No location was shared and no alert was sent.'**
  String get sosCancelledNotice;

  /// No description provided for @sosCancelledBeforeConfirmNotice.
  ///
  /// In en, this message translates to:
  /// **'SOS alert cancelled prior to confirmation. Nothing was sent or shared.'**
  String get sosCancelledBeforeConfirmNotice;

  /// No description provided for @sosPreparingBackendNotice.
  ///
  /// In en, this message translates to:
  /// **'Preparing alert with SafeRoute backend...'**
  String get sosPreparingBackendNotice;

  /// No description provided for @sosNoticeDemoOnly.
  ///
  /// In en, this message translates to:
  /// **'Demo Only: Use Device SMS or Share below to send to trusted contacts.'**
  String get sosNoticeDemoOnly;

  /// No description provided for @sosNoticeFailedLocal.
  ///
  /// In en, this message translates to:
  /// **'Failed to dispatch via backend ({errorDetails}). Your alert and Google Maps link are ready below — tap \"Open Device SMS\" or \"Share via Apps\" to notify contacts directly.'**
  String sosNoticeFailedLocal(String errorDetails);

  /// No description provided for @sosNoticeStopped.
  ///
  /// In en, this message translates to:
  /// **'SOS alert stopped. No background location tracking or alert broadcasting is active.'**
  String get sosNoticeStopped;

  /// No description provided for @sosNoticeCancelled.
  ///
  /// In en, this message translates to:
  /// **'SOS alert cancelled. No alerts were automatically transmitted.'**
  String get sosNoticeCancelled;

  /// No description provided for @sosNoticeHandedOff.
  ///
  /// In en, this message translates to:
  /// **'Prepared alert handed off to {channel}. Please confirm tapping Send inside your device app. Police/112 services are NOT automatically notified.'**
  String sosNoticeHandedOff(String channel);

  /// No description provided for @sosSmsLead.
  ///
  /// In en, this message translates to:
  /// **'EMERGENCY SOS from {userName}: I need urgent help!'**
  String sosSmsLead(String userName);

  /// No description provided for @sosSmsGpsPart.
  ///
  /// In en, this message translates to:
  /// **' My current GPS location: {lat}, {lng}. Google Maps: {link}'**
  String sosSmsGpsPart(String lat, String lng, String link);

  /// No description provided for @sosSmsOmittedPart.
  ///
  /// In en, this message translates to:
  /// **' Location sharing was omitted by sender preference.'**
  String get sosSmsOmittedPart;

  /// No description provided for @sosSmsUnavailablePart.
  ///
  /// In en, this message translates to:
  /// **' Live GPS coordinates were unavailable at this moment.'**
  String get sosSmsUnavailablePart;

  /// No description provided for @sosSmsNotePart.
  ///
  /// In en, this message translates to:
  /// **' Note: {note}'**
  String sosSmsNotePart(String note);

  /// No description provided for @sosSmsTail.
  ///
  /// In en, this message translates to:
  /// **' Please contact me immediately. (Prepared via SafeRoute — manual SMS Send required; not sent automatically)'**
  String get sosSmsTail;

  /// No description provided for @practiceTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS Practice Mode'**
  String get practiceTitle;

  /// No description provided for @practiceExitBtn.
  ///
  /// In en, this message translates to:
  /// **'Exit Practice'**
  String get practiceExitBtn;

  /// No description provided for @practiceBannerBadge.
  ///
  /// In en, this message translates to:
  /// **'PRACTICE MODE — SIMULATION ONLY'**
  String get practiceBannerBadge;

  /// No description provided for @practiceBannerDesc.
  ///
  /// In en, this message translates to:
  /// **'This rehearsal stays 100% on your screen. It uses sample data only and never accesses real GPS, calls emergency services (112), or opens SMS, phone, or sharing apps.'**
  String get practiceBannerDesc;

  /// No description provided for @practiceStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String practiceStepOf(int current, int total);

  /// No description provided for @practiceLocalSimBadge.
  ///
  /// In en, this message translates to:
  /// **'LOCAL SIMULATION'**
  String get practiceLocalSimBadge;

  /// No description provided for @practiceCancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel Practice'**
  String get practiceCancelBtn;

  /// No description provided for @practiceStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Practice Readiness & Contact Preview'**
  String get practiceStep1Title;

  /// No description provided for @practiceStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Simulated GPS Location Preview'**
  String get practiceStep2Title;

  /// No description provided for @practiceStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Simulated Consent Review'**
  String get practiceStep3Title;

  /// No description provided for @practiceStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Simulated Alert Preparation'**
  String get practiceStep4Title;

  /// No description provided for @practiceStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Practice Summary & Reset'**
  String get practiceStep5Title;

  /// No description provided for @practiceSampleContactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sample Contacts Preview'**
  String get practiceSampleContactsTitle;

  /// No description provided for @practiceSampleContactsSub.
  ///
  /// In en, this message translates to:
  /// **'Toggle fictional contacts locally (your real contacts are never changed)'**
  String get practiceSampleContactsSub;

  /// No description provided for @practiceSampleContact1Name.
  ///
  /// In en, this message translates to:
  /// **'Meera (Sample Guardian)'**
  String get practiceSampleContact1Name;

  /// No description provided for @practiceSampleContact1Rel.
  ///
  /// In en, this message translates to:
  /// **'Sample Parent'**
  String get practiceSampleContact1Rel;

  /// No description provided for @practiceSampleContact2Name.
  ///
  /// In en, this message translates to:
  /// **'Kavya (Sample Friend)'**
  String get practiceSampleContact2Name;

  /// No description provided for @practiceSampleContact2Rel.
  ///
  /// In en, this message translates to:
  /// **'Sample Contact'**
  String get practiceSampleContact2Rel;

  /// No description provided for @practiceSelectContactWarn.
  ///
  /// In en, this message translates to:
  /// **'Select at least 1 sample contact above before starting the SOS practice drill.'**
  String get practiceSelectContactWarn;

  /// No description provided for @practiceStartBtn.
  ///
  /// In en, this message translates to:
  /// **'Simulate SOS Tap ({count} Sample Selected)'**
  String practiceStartBtn(int count);

  /// No description provided for @practiceGpsTitle.
  ///
  /// In en, this message translates to:
  /// **'Simulated One-Time GPS Lookup'**
  String get practiceGpsTitle;

  /// No description provided for @practiceGpsReady.
  ///
  /// In en, this message translates to:
  /// **'SAMPLE READY'**
  String get practiceGpsReady;

  /// No description provided for @practiceGpsIdle.
  ///
  /// In en, this message translates to:
  /// **'IDLE'**
  String get practiceGpsIdle;

  /// No description provided for @practiceGpsExplain.
  ///
  /// In en, this message translates to:
  /// **'In real SOS mode, SafeRoute requests your GPS only at the moment you tap SOS. Here in Practice Mode, we display fictional sample coordinates without reading your device GPS.'**
  String get practiceGpsExplain;

  /// No description provided for @practiceSampleCoordsLabel.
  ///
  /// In en, this message translates to:
  /// **'SAMPLE PRACTICE COORDINATES'**
  String get practiceSampleCoordsLabel;

  /// No description provided for @practiceSampleLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample Map Link Preview (Non-interactive)'**
  String get practiceSampleLinkLabel;

  /// No description provided for @practiceConsentReviewBtn.
  ///
  /// In en, this message translates to:
  /// **'Consent Review'**
  String get practiceConsentReviewBtn;

  /// No description provided for @practiceConsentGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Consent Gate'**
  String get practiceConsentGateTitle;

  /// No description provided for @practiceConsentGateSub.
  ///
  /// In en, this message translates to:
  /// **'Just like the real SOS flow, nothing is prepared until you explicitly review and check the consent box.'**
  String get practiceConsentGateSub;

  /// No description provided for @practiceNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Optional Practice Situation Note'**
  String get practiceNoteLabel;

  /// No description provided for @practiceNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Practicing near bus stop'**
  String get practiceNoteHint;

  /// No description provided for @practiceIncludeGpsLabel.
  ///
  /// In en, this message translates to:
  /// **'Include sample GPS coordinates in preview'**
  String get practiceIncludeGpsLabel;

  /// No description provided for @practiceConfirmCheckboxLabel.
  ///
  /// In en, this message translates to:
  /// **'I understand this is Practice Mode and want to preview alert preparation.'**
  String get practiceConfirmCheckboxLabel;

  /// No description provided for @practicePreparePreviewBtn.
  ///
  /// In en, this message translates to:
  /// **'Prepare Preview'**
  String get practicePreparePreviewBtn;

  /// No description provided for @practicePreparedTitle.
  ///
  /// In en, this message translates to:
  /// **'Simulated Prepared Alert'**
  String get practicePreparedTitle;

  /// No description provided for @practiceNotSentBadge.
  ///
  /// In en, this message translates to:
  /// **'PRACTICE ONLY — NOT SENT'**
  String get practiceNotSentBadge;

  /// No description provided for @practiceSmsPreviewHeading.
  ///
  /// In en, this message translates to:
  /// **'SIMULATED SMS PREVIEW'**
  String get practiceSmsPreviewHeading;

  /// No description provided for @practiceSampleGpsLine.
  ///
  /// In en, this message translates to:
  /// **'Sample GPS: {lat}, {lng} (Preview Link: {url}).'**
  String practiceSampleGpsLine(String lat, String lng, String url);

  /// No description provided for @practiceSampleGpsWithheld.
  ///
  /// In en, this message translates to:
  /// **'Sample GPS withheld by your practice choice.'**
  String get practiceSampleGpsWithheld;

  /// No description provided for @practiceSampleSmsBody.
  ///
  /// In en, this message translates to:
  /// **'[PRACTICE SIMULATION — NOT SENT] Sample SOS preview for selected contacts. {locPart}{notePart}'**
  String practiceSampleSmsBody(String locPart, String notePart);

  /// No description provided for @practiceSampleRecipientsHeading.
  ///
  /// In en, this message translates to:
  /// **'Sample Recipients (Not Contacted):'**
  String get practiceSampleRecipientsHeading;

  /// No description provided for @practiceNotSentPill.
  ///
  /// In en, this message translates to:
  /// **'NOT SENT'**
  String get practiceNotSentPill;

  /// No description provided for @practiceSimulateHandoffBtn.
  ///
  /// In en, this message translates to:
  /// **'Simulate SMS Handoff Preview'**
  String get practiceSimulateHandoffBtn;

  /// No description provided for @practiceMockHandoffFeedback.
  ///
  /// In en, this message translates to:
  /// **'Practice Handoff Preview: In real SOS, this opens your SMS app where you must press Send yourself. Nothing was opened or sent here.'**
  String get practiceMockHandoffFeedback;

  /// No description provided for @practiceFinishSimBtn.
  ///
  /// In en, this message translates to:
  /// **'Finish Simulation'**
  String get practiceFinishSimBtn;

  /// No description provided for @practiceCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Simulation Complete'**
  String get practiceCompleteTitle;

  /// No description provided for @practiceCompleteSub.
  ///
  /// In en, this message translates to:
  /// **'You completed every SOS step safely.'**
  String get practiceCompleteSub;

  /// No description provided for @practiceMessagesSentLabel.
  ///
  /// In en, this message translates to:
  /// **'MESSAGES SENT'**
  String get practiceMessagesSentLabel;

  /// No description provided for @practiceMessagesSentVal.
  ///
  /// In en, this message translates to:
  /// **'0 messages sent'**
  String get practiceMessagesSentVal;

  /// No description provided for @practiceCallsPlacedLabel.
  ///
  /// In en, this message translates to:
  /// **'EMERGENCY / HOTLINE CALLS'**
  String get practiceCallsPlacedLabel;

  /// No description provided for @practiceCallsPlacedVal.
  ///
  /// In en, this message translates to:
  /// **'0 calls placed'**
  String get practiceCallsPlacedVal;

  /// No description provided for @practiceRememberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remember for Real Emergencies'**
  String get practiceRememberTitle;

  /// No description provided for @practiceRememberBody.
  ///
  /// In en, this message translates to:
  /// **'Practice Mode does not contact emergency services or trusted contacts. In real SOS mode, you must confirm consent and press Send in your messaging app. If in immediate danger, dial 112 directly.'**
  String get practiceRememberBody;

  /// No description provided for @practiceRestartBtn.
  ///
  /// In en, this message translates to:
  /// **'Restart Practice'**
  String get practiceRestartBtn;

  /// No description provided for @practiceCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Cancelled'**
  String get practiceCancelledTitle;

  /// No description provided for @practiceNoActionBadge.
  ///
  /// In en, this message translates to:
  /// **'NO ACTION TAKEN'**
  String get practiceNoActionBadge;

  /// No description provided for @practiceCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'You exited the simulation early. Real GPS, backend SOS APIs, trusted contacts, SMS, and phone dialers were not accessed.'**
  String get practiceCancelledBody;

  /// No description provided for @practiceResultLabel.
  ///
  /// In en, this message translates to:
  /// **'PRACTICE RESULT'**
  String get practiceResultLabel;

  /// No description provided for @practiceCancelledResultVal.
  ///
  /// In en, this message translates to:
  /// **'0 messages sent • 0 calls placed'**
  String get practiceCancelledResultVal;

  /// No description provided for @guideScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Interactive User Guide'**
  String get guideScreenTitle;

  /// No description provided for @guideAllTopicsTitle.
  ///
  /// In en, this message translates to:
  /// **'All Guide Topics'**
  String get guideAllTopicsTitle;

  /// No description provided for @guideAllTopicsSub.
  ///
  /// In en, this message translates to:
  /// **'Jump to any SafeRoute feature explanation'**
  String get guideAllTopicsSub;

  /// No description provided for @guideNoTopicsMsg.
  ///
  /// In en, this message translates to:
  /// **'No guide topics available.'**
  String get guideNoTopicsMsg;

  /// No description provided for @guideActivePill.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get guideActivePill;

  /// No description provided for @guideStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String guideStepOf(int current, int total);

  /// No description provided for @guidePercentComplete.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Complete'**
  String guidePercentComplete(int percent);

  /// No description provided for @guideTopicOf.
  ///
  /// In en, this message translates to:
  /// **'Topic {step} of {total}'**
  String guideTopicOf(int step, int total);

  /// No description provided for @guideHowItWorksTitle.
  ///
  /// In en, this message translates to:
  /// **'How It Works'**
  String get guideHowItWorksTitle;

  /// No description provided for @guideHowItWorksSub.
  ///
  /// In en, this message translates to:
  /// **'Follow these simple steps inside the app'**
  String get guideHowItWorksSub;

  /// No description provided for @guideRehearseTitle.
  ///
  /// In en, this message translates to:
  /// **'Rehearse Safely First'**
  String get guideRehearseTitle;

  /// No description provided for @guideRehearseBadge.
  ///
  /// In en, this message translates to:
  /// **'PRACTICE MODE'**
  String get guideRehearseBadge;

  /// No description provided for @guideRehearseDesc.
  ///
  /// In en, this message translates to:
  /// **'Try every SOS step with sample contacts and sample GPS coordinates. Practice Mode never contacts emergency services or opens SMS.'**
  String get guideRehearseDesc;

  /// No description provided for @guideTryPracticeBtn.
  ///
  /// In en, this message translates to:
  /// **'Try SOS Practice Mode'**
  String get guideTryPracticeBtn;

  /// No description provided for @guideHomeShort.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get guideHomeShort;

  /// No description provided for @guideHomeBadge.
  ///
  /// In en, this message translates to:
  /// **'OVERVIEW'**
  String get guideHomeBadge;

  /// No description provided for @guideHomeSummary.
  ///
  /// In en, this message translates to:
  /// **'The Home tab gives you a calm overview without clutter. From here you can jump directly to destination search, open Nearby Help, check community reports, inspect server connectivity, or reach Emergency SOS.'**
  String get guideHomeSummary;

  /// No description provided for @guideHomeStep1.
  ///
  /// In en, this message translates to:
  /// **'Check the top-right status pill (\"API Connected\" or \"API Offline\") — tap it anytime to re-check backend connectivity.'**
  String get guideHomeStep1;

  /// No description provided for @guideHomeStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Search safe destination...\" to jump straight to the Map tab and plan a walk.'**
  String get guideHomeStep2;

  /// No description provided for @guideHomeStep3.
  ///
  /// In en, this message translates to:
  /// **'Use the 4 feature cards (\"Safe Routes\", \"SOS Handoff\", \"Safety Reports\", \"Nearby Help\") as one-tap shortcuts.'**
  String get guideHomeStep3;

  /// No description provided for @guideHomeStep4.
  ///
  /// In en, this message translates to:
  /// **'Tap the settings gear icon at the top right to view safety preferences and connectivity diagnostics.'**
  String get guideHomeStep4;

  /// No description provided for @guideHomeHi1Label.
  ///
  /// In en, this message translates to:
  /// **'Status Pill'**
  String get guideHomeHi1Label;

  /// No description provided for @guideHomeHi1Val.
  ///
  /// In en, this message translates to:
  /// **'Live API Check'**
  String get guideHomeHi1Val;

  /// No description provided for @guideHomeHi2Label.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get guideHomeHi2Label;

  /// No description provided for @guideHomeHi2Val.
  ///
  /// In en, this message translates to:
  /// **'4 Core Tools'**
  String get guideHomeHi2Val;

  /// No description provided for @guideHomeNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'About Sample & Demo Information'**
  String get guideHomeNoticeTitle;

  /// No description provided for @guideHomeNoticeMsg.
  ///
  /// In en, this message translates to:
  /// **'Sign-in accounts and profile details use Local Demo Mode on your device. Home overview cards labeled SAMPLE / MODEL INFO explain capabilities rather than showing live crime or street-sensor streams.'**
  String get guideHomeNoticeMsg;

  /// No description provided for @guideMapShort.
  ///
  /// In en, this message translates to:
  /// **'Map & GPS'**
  String get guideMapShort;

  /// No description provided for @guideMapBadge.
  ///
  /// In en, this message translates to:
  /// **'ON-DEMAND GPS'**
  String get guideMapBadge;

  /// No description provided for @guideMapSummary.
  ///
  /// In en, this message translates to:
  /// **'SafeRoute displays interactive OpenStreetMap street maps centered around your current position. GPS is requested only when needed for navigation, reporting, or SOS — never tracked secretly in the background.'**
  String get guideMapSummary;

  /// No description provided for @guideMapStep1.
  ///
  /// In en, this message translates to:
  /// **'Allow location permission when prompted so SafeRoute can center the map on your position.'**
  String get guideMapStep1;

  /// No description provided for @guideMapStep2.
  ///
  /// In en, this message translates to:
  /// **'Look at the bottom status card to confirm \"ACQUIRED\" coordinates and accuracy in meters.'**
  String get guideMapStep2;

  /// No description provided for @guideMapStep3.
  ///
  /// In en, this message translates to:
  /// **'Use the floating \"+\" and \"-\" buttons on the right to zoom, or tap the target button to recenter on yourself.'**
  String get guideMapStep3;

  /// No description provided for @guideMapStep4.
  ///
  /// In en, this message translates to:
  /// **'Tap the top-right location icon anytime if you walked to a new spot and want a fresh GPS reading.'**
  String get guideMapStep4;

  /// No description provided for @guideMapHi1Label.
  ///
  /// In en, this message translates to:
  /// **'Map Tiles'**
  String get guideMapHi1Label;

  /// No description provided for @guideMapHi1Val.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap'**
  String get guideMapHi1Val;

  /// No description provided for @guideMapHi2Label.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get guideMapHi2Label;

  /// No description provided for @guideMapHi2Val.
  ///
  /// In en, this message translates to:
  /// **'No Background Track'**
  String get guideMapHi2Val;

  /// No description provided for @guideMapNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Map & GPS Availability'**
  String get guideMapNoticeTitle;

  /// No description provided for @guideMapNoticeMsg.
  ///
  /// In en, this message translates to:
  /// **'Map tiles and addresses rely on public OpenStreetMap services and active device GPS permissions. Indoors or on emulators without a mock location fix, GPS may stay pending until granted or set.'**
  String get guideMapNoticeMsg;

  /// No description provided for @guideSearchShort.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get guideSearchShort;

  /// No description provided for @guideSearchBadge.
  ///
  /// In en, this message translates to:
  /// **'NOMINATIM SEARCH'**
  String get guideSearchBadge;

  /// No description provided for @guideSearchSummary.
  ///
  /// In en, this message translates to:
  /// **'Type any nearby destination in the white search bar at the top of the Map screen. Matching places from OpenStreetMap Nominatim appear automatically after a short pause so you can pick the exact spot.'**
  String get guideSearchSummary;

  /// No description provided for @guideSearchStep1.
  ///
  /// In en, this message translates to:
  /// **'Tap the \"Search destination...\" bar at the top of the Map screen and type a landmark, road, or station name.'**
  String get guideSearchStep1;

  /// No description provided for @guideSearchStep2.
  ///
  /// In en, this message translates to:
  /// **'Wait briefly (under a second) for Nominatim suggestions to load below the bar.'**
  String get guideSearchStep2;

  /// No description provided for @guideSearchStep3.
  ///
  /// In en, this message translates to:
  /// **'Tap the matching place in the list to place a red destination flag on the map.'**
  String get guideSearchStep3;

  /// No description provided for @guideSearchStep4.
  ///
  /// In en, this message translates to:
  /// **'Tap the clear (\"X\") icon inside the search bar or \"Clear\" on the bottom card anytime to start over.'**
  String get guideSearchStep4;

  /// No description provided for @guideSearchHi1Label.
  ///
  /// In en, this message translates to:
  /// **'Geocoding'**
  String get guideSearchHi1Label;

  /// No description provided for @guideSearchHi1Val.
  ///
  /// In en, this message translates to:
  /// **'OSM Nominatim'**
  String get guideSearchHi1Val;

  /// No description provided for @guideSearchHi2Label.
  ///
  /// In en, this message translates to:
  /// **'Selection'**
  String get guideSearchHi2Label;

  /// No description provided for @guideSearchHi2Val.
  ///
  /// In en, this message translates to:
  /// **'One-Tap Pin'**
  String get guideSearchHi2Val;

  /// No description provided for @guideSearchNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Public Search Rate Limits'**
  String get guideSearchNoticeTitle;

  /// No description provided for @guideSearchNoticeMsg.
  ///
  /// In en, this message translates to:
  /// **'Public OpenStreetMap Nominatim servers limit rapid requests. If a search fails or returns no matches, wait a few seconds or try a clearer street or landmark name.'**
  String get guideSearchNoticeMsg;

  /// No description provided for @guideRoutesShort.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get guideRoutesShort;

  /// No description provided for @guideRoutesBadge.
  ///
  /// In en, this message translates to:
  /// **'OSRM ROUTING'**
  String get guideRoutesBadge;

  /// No description provided for @guideRoutesSummary.
  ///
  /// In en, this message translates to:
  /// **'As soon as you choose a destination with GPS active, SafeRoute requests pedestrian walking routes from OpenStreetMap OSRM and calculates walking distance and estimated walk duration.'**
  String get guideRoutesSummary;

  /// No description provided for @guideRoutesStep1.
  ///
  /// In en, this message translates to:
  /// **'Ensure your live GPS status shows ACQUIRED before or right after selecting a destination.'**
  String get guideRoutesStep1;

  /// No description provided for @guideRoutesStep2.
  ///
  /// In en, this message translates to:
  /// **'SafeRoute automatically fetches up to two practical walking routes and draws them on the map.'**
  String get guideRoutesStep2;

  /// No description provided for @guideRoutesStep3.
  ///
  /// In en, this message translates to:
  /// **'Check the Distance and Walk Time metric tiles for the currently selected route.'**
  String get guideRoutesStep3;

  /// No description provided for @guideRoutesStep4.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Fit Map\" to zoom out smoothly and see your entire walking path from start to finish.'**
  String get guideRoutesStep4;

  /// No description provided for @guideRoutesHi1Label.
  ///
  /// In en, this message translates to:
  /// **'Path Engine'**
  String get guideRoutesHi1Label;

  /// No description provided for @guideRoutesHi1Val.
  ///
  /// In en, this message translates to:
  /// **'OSRM Pedestrian'**
  String get guideRoutesHi1Val;

  /// No description provided for @guideRoutesHi2Label.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get guideRoutesHi2Label;

  /// No description provided for @guideRoutesHi2Val.
  ///
  /// In en, this message translates to:
  /// **'km & Walk Mins'**
  String get guideRoutesHi2Val;

  /// No description provided for @guideRoutesNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Routing Data Disclosure'**
  String get guideRoutesNoticeTitle;

  /// No description provided for @guideRoutesNoticeMsg.
  ///
  /// In en, this message translates to:
  /// **'Walking directions come from OpenStreetMap road and footpath data. Temporary construction, closed gates, or local obstructions may not appear on the map — always follow real-world sidewalks and signals.'**
  String get guideRoutesNoticeMsg;

  /// No description provided for @guideSafetyScoresShort.
  ///
  /// In en, this message translates to:
  /// **'Safety Score'**
  String get guideSafetyScoresShort;

  /// No description provided for @guideSafetyScoresBadge.
  ///
  /// In en, this message translates to:
  /// **'ADVISORY ESTIMATE'**
  String get guideSafetyScoresBadge;

  /// No description provided for @guideSafetyScoresSummary.
  ///
  /// In en, this message translates to:
  /// **'When multiple walking routes exist, SafeRoute compares them side by side so you do not have to guess blindly. Each route gets a transparent rule-based score from 0 to 100 and highlights why the recommended route scored higher.'**
  String get guideSafetyScoresSummary;

  /// No description provided for @guideSafetyScoresStep1.
  ///
  /// In en, this message translates to:
  /// **'Scroll horizontally across Route 1 (\"SAFEST\") and Route 2 (\"ALT\") cards to compare scores, distances, and walk times.'**
  String get guideSafetyScoresStep1;

  /// No description provided for @guideSafetyScoresStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap any route card to highlight its path on the map and update the recommendation banner and score index.'**
  String get guideSafetyScoresStep2;

  /// No description provided for @guideSafetyScoresStep3.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Factors\" inside the Safety Index card to inspect all 5 weighted factor scores (Street Lighting, Community Reports, Road Type, Nearby Help, and Data Coverage).'**
  String get guideSafetyScoresStep3;

  /// No description provided for @guideSafetyScoresStep4.
  ///
  /// In en, this message translates to:
  /// **'Review the contextual safety tips listed below the factor bars for your chosen path.'**
  String get guideSafetyScoresStep4;

  /// No description provided for @guideSafetyScoresHi1Label.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get guideSafetyScoresHi1Label;

  /// No description provided for @guideSafetyScoresHi1Val.
  ///
  /// In en, this message translates to:
  /// **'0 – 100 Score'**
  String get guideSafetyScoresHi1Val;

  /// No description provided for @guideSafetyScoresHi2Label.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get guideSafetyScoresHi2Label;

  /// No description provided for @guideSafetyScoresHi2Val.
  ///
  /// In en, this message translates to:
  /// **'5 Factors'**
  String get guideSafetyScoresHi2Val;

  /// No description provided for @guideSafetyScoresNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Important Safety Score Limitations'**
  String get guideSafetyScoresNoticeTitle;

  /// No description provided for @guideSafetyScoresNoticeMsg.
  ///
  /// In en, this message translates to:
  /// **'Safety scores are informational rule-based estimates derived from map attributes, time of day, and unverified/demo hazard notices. They do NOT monitor live CCTV or real-time crime and never guarantee personal safety.'**
  String get guideSafetyScoresNoticeMsg;

  /// No description provided for @guideReportsShort.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get guideReportsShort;

  /// No description provided for @guideReportsBadge.
  ///
  /// In en, this message translates to:
  /// **'UNVERIFIED DATA'**
  String get guideReportsBadge;

  /// No description provided for @guideReportsSummary.
  ///
  /// In en, this message translates to:
  /// **'Travelers can view nearby hazard pins (like broken streetlights or dark stretches) and anonymously flag new concerns at their current GPS location to inform others nearby.'**
  String get guideReportsSummary;

  /// No description provided for @guideReportsStep1.
  ///
  /// In en, this message translates to:
  /// **'Tap the \"Reports\" filter chip on the Map or tap any colored hazard marker on the map to read details.'**
  String get guideReportsStep1;

  /// No description provided for @guideReportsStep2.
  ///
  /// In en, this message translates to:
  /// **'To report an issue where you are standing, tap the amber \"Report\" button on the left side of the Map.'**
  String get guideReportsStep2;

  /// No description provided for @guideReportsStep3.
  ///
  /// In en, this message translates to:
  /// **'Wait for your GPS coordinates to lock, choose a category (e.g., Broken Streetlight), optionally add a brief description without personal details, and tap \"Submit Report\".'**
  String get guideReportsStep3;

  /// No description provided for @guideReportsStep4.
  ///
  /// In en, this message translates to:
  /// **'Look out for \"Pending\", \"DEMO SAMPLE\", and \"Older (>48h)\" badges when reading any report.'**
  String get guideReportsStep4;

  /// No description provided for @guideReportsHi1Label.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get guideReportsHi1Label;

  /// No description provided for @guideReportsHi1Val.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get guideReportsHi1Val;

  /// No description provided for @guideReportsHi2Label.
  ///
  /// In en, this message translates to:
  /// **'Freshness'**
  String get guideReportsHi2Label;

  /// No description provided for @guideReportsHi2Val.
  ///
  /// In en, this message translates to:
  /// **'Stale >48h Flag'**
  String get guideReportsHi2Val;

  /// No description provided for @guideReportsNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Unverified & In-Memory Report Storage'**
  String get guideReportsNoticeTitle;

  /// No description provided for @guideReportsNoticeMsg.
  ///
  /// In en, this message translates to:
  /// **'Community reports are user-submitted, NOT automatically verified, and NOT sent to police. Sample reports labeled DEMO SAMPLE exist for demonstration, and backend report storage resets when the server restarts.'**
  String get guideReportsNoticeMsg;

  /// No description provided for @guideNearbyHelpShort.
  ///
  /// In en, this message translates to:
  /// **'Help Points'**
  String get guideNearbyHelpShort;

  /// No description provided for @guideNearbyHelpBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE OSM DATA'**
  String get guideNearbyHelpBadge;

  /// No description provided for @guideNearbyHelpSummary.
  ///
  /// In en, this message translates to:
  /// **'Use Help Points to locate documented police stations and hospitals near your GPS location from OpenStreetMap, filter by category, preview distance, and hand off to your maps app for turn-by-turn directions.'**
  String get guideNearbyHelpSummary;

  /// No description provided for @guideNearbyHelpStep1.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Help Points\" on the Map (or choose the \"Police\" or \"Hospitals\" filter chips at the top).'**
  String get guideNearbyHelpStep1;

  /// No description provided for @guideNearbyHelpStep2.
  ///
  /// In en, this message translates to:
  /// **'Wait a few seconds for genuine nearby OpenStreetMap Overpass/Nominatim locations to load.'**
  String get guideNearbyHelpStep2;

  /// No description provided for @guideNearbyHelpStep3.
  ///
  /// In en, this message translates to:
  /// **'Switch cleanly between \"All\", \"Police\", and \"Hospitals\" inside the sheet without closing it.'**
  String get guideNearbyHelpStep3;

  /// No description provided for @guideNearbyHelpStep4.
  ///
  /// In en, this message translates to:
  /// **'Tap any listing to focus it on the map, or tap \"Open Directions\" to open Google Maps or your browser.'**
  String get guideNearbyHelpStep4;

  /// No description provided for @guideNearbyHelpHi1Label.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get guideNearbyHelpHi1Label;

  /// No description provided for @guideNearbyHelpHi1Val.
  ///
  /// In en, this message translates to:
  /// **'Police & Clinics'**
  String get guideNearbyHelpHi1Val;

  /// No description provided for @guideNearbyHelpHi2Label.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get guideNearbyHelpHi2Label;

  /// No description provided for @guideNearbyHelpHi2Val.
  ///
  /// In en, this message translates to:
  /// **'Maps Handoff'**
  String get guideNearbyHelpHi2Val;

  /// No description provided for @guideNearbyHelpNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Availability Not Verified in Real Time'**
  String get guideNearbyHelpNoticeTitle;

  /// No description provided for @guideNearbyHelpNoticeMsg.
  ///
  /// In en, this message translates to:
  /// **'Help Point names, addresses, and hours come from OpenStreetMap contributors. SafeRoute cannot confirm whether a clinic or police post is currently open, staffed, or accepting walk-ins.'**
  String get guideNearbyHelpNoticeMsg;

  /// No description provided for @guideProfileShort.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get guideProfileShort;

  /// No description provided for @guideProfileBadge.
  ///
  /// In en, this message translates to:
  /// **'SAVED ON DEVICE'**
  String get guideProfileBadge;

  /// No description provided for @guideProfileSummary.
  ///
  /// In en, this message translates to:
  /// **'Your Profile screen holds your trusted emergency contact list. Choosing who is checked determines whose phone numbers are prefilled if you activate Emergency SOS.'**
  String get guideProfileSummary;

  /// No description provided for @guideProfileStep1.
  ///
  /// In en, this message translates to:
  /// **'Open the Profile tab at the bottom right to inspect your Demo Profile card and contact list.'**
  String get guideProfileStep1;

  /// No description provided for @guideProfileStep2.
  ///
  /// In en, this message translates to:
  /// **'Use the checkbox beside each contact to include or exclude them from SOS alert preparation.'**
  String get guideProfileStep2;

  /// No description provided for @guideProfileStep3.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add Contact\" to save a family member, friend, or guardian with their name, phone, and relation.'**
  String get guideProfileStep3;

  /// No description provided for @guideProfileStep4.
  ///
  /// In en, this message translates to:
  /// **'Keep at least 1 trusted contact checked — Emergency SOS will ask you to select someone before activating.'**
  String get guideProfileStep4;

  /// No description provided for @guideProfileHi1Label.
  ///
  /// In en, this message translates to:
  /// **'Selection'**
  String get guideProfileHi1Label;

  /// No description provided for @guideProfileHi1Val.
  ///
  /// In en, this message translates to:
  /// **'Check for SOS'**
  String get guideProfileHi1Val;

  /// No description provided for @guideProfileHi2Label.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get guideProfileHi2Label;

  /// No description provided for @guideProfileHi2Val.
  ///
  /// In en, this message translates to:
  /// **'Local Device'**
  String get guideProfileHi2Val;

  /// No description provided for @guideProfileNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo Profile Disclosure'**
  String get guideProfileNoticeTitle;

  /// No description provided for @guideProfileNoticeMsg.
  ///
  /// In en, this message translates to:
  /// **'Sample identity details (\"Ananya Sharma\" / \"DEMO PROFILE\") are stored locally for demonstration without cloud account sync. Always verify real phone numbers when testing with people you trust.'**
  String get guideProfileNoticeMsg;

  /// No description provided for @guideSosShort.
  ///
  /// In en, this message translates to:
  /// **'Emergency SOS'**
  String get guideSosShort;

  /// No description provided for @guideSosBadge.
  ///
  /// In en, this message translates to:
  /// **'MANUAL SEND'**
  String get guideSosBadge;

  /// No description provided for @guideSosSummary.
  ///
  /// In en, this message translates to:
  /// **'SafeRoute is built so you are always in control. Tapping SOS gathers one-time GPS and opens a confirmation dialog where you explicitly decide whether to attach coordinates and share a prepared message.'**
  String get guideSosSummary;

  /// No description provided for @guideSosStep1.
  ///
  /// In en, this message translates to:
  /// **'In the SOS tab, tap the large red \"SOS — TAP FOR HELP\" button (at least 1 trusted contact must be selected).'**
  String get guideSosStep1;

  /// No description provided for @guideSosStep2.
  ///
  /// In en, this message translates to:
  /// **'Review the \"Confirm Emergency SOS\" dialog: check the GPS link, add an optional note, and tick the required explicit consent box.'**
  String get guideSosStep2;

  /// No description provided for @guideSosStep3.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Confirm & Prepare Alert\" to generate your formatted emergency message and backend demo record.'**
  String get guideSosStep3;

  /// No description provided for @guideSosStep4.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Open Device SMS\" to open your messaging app pre-filled — review the message and press Send yourself, or tap 112 / 1091 / 108 to confirm opening your phone dialer.'**
  String get guideSosStep4;

  /// No description provided for @guideSosHi1Label.
  ///
  /// In en, this message translates to:
  /// **'Safety Gate'**
  String get guideSosHi1Label;

  /// No description provided for @guideSosHi1Val.
  ///
  /// In en, this message translates to:
  /// **'Explicit Consent'**
  String get guideSosHi1Val;

  /// No description provided for @guideSosHi2Label.
  ///
  /// In en, this message translates to:
  /// **'SMS Delivery'**
  String get guideSosHi2Label;

  /// No description provided for @guideSosHi2Val.
  ///
  /// In en, this message translates to:
  /// **'You Press Send'**
  String get guideSosHi2Val;

  /// No description provided for @guideSosNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Critical SOS Disclosure (No Automatic Dispatch)'**
  String get guideSosNoticeTitle;

  /// No description provided for @guideSosNoticeMsg.
  ///
  /// In en, this message translates to:
  /// **'SafeRoute prepares an SMS handoff and opens your device messaging app — YOU must press Send inside your SMS app for messages to leave your phone. Police or 112 are never contacted automatically; dial 112 directly in immediate danger.'**
  String get guideSosNoticeMsg;

  /// No description provided for @mapFilterSafeRoutes.
  ///
  /// In en, this message translates to:
  /// **'Safe Routes'**
  String get mapFilterSafeRoutes;

  /// No description provided for @mapFilterWellLit.
  ///
  /// In en, this message translates to:
  /// **'Well-Lit'**
  String get mapFilterWellLit;

  /// No description provided for @mapSearchingOsm.
  ///
  /// In en, this message translates to:
  /// **'Searching OpenStreetMap Nominatim...'**
  String get mapSearchingOsm;

  /// No description provided for @mapAvailableRouteOptions.
  ///
  /// In en, this message translates to:
  /// **'AVAILABLE ROUTE OPTIONS'**
  String get mapAvailableRouteOptions;

  /// No description provided for @mapOptionsFound.
  ///
  /// In en, this message translates to:
  /// **'{count} options found'**
  String mapOptionsFound(int count);

  /// No description provided for @mapFromLiveGps.
  ///
  /// In en, this message translates to:
  /// **'From Live GPS'**
  String get mapFromLiveGps;

  /// No description provided for @mapLiveGpsActive.
  ///
  /// In en, this message translates to:
  /// **'Live GPS Location Active'**
  String get mapLiveGpsActive;

  /// No description provided for @mapGpsPositionPending.
  ///
  /// In en, this message translates to:
  /// **'GPS Position Pending'**
  String get mapGpsPositionPending;

  /// No description provided for @mapDetectGpsHint.
  ///
  /// In en, this message translates to:
  /// **'Type a destination above to search or tap recenter to detect GPS.'**
  String get mapDetectGpsHint;

  /// No description provided for @mapLocationAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Location Access Required'**
  String get mapLocationAccessRequired;

  /// No description provided for @mapOsmHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'OSM Hours: {hours}'**
  String mapOsmHoursLabel(String hours);

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailHeading.
  ///
  /// In en, this message translates to:
  /// **'Enter Verification Code'**
  String get verifyEmailHeading;

  /// No description provided for @verifyEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit verification code sent to {email}'**
  String verifyEmailSubtitle(String email);

  /// No description provided for @verifyEmailCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-Digit Verification Code'**
  String get verifyEmailCodeLabel;

  /// No description provided for @verifyEmailCodeError.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit numeric code'**
  String get verifyEmailCodeError;

  /// No description provided for @verifyEmailSubmitBtn.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyEmailSubmitBtn;

  /// No description provided for @verifyEmailResendBtn.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get verifyEmailResendBtn;

  /// No description provided for @verifyEmailResendCooldown.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String verifyEmailResendCooldown(int seconds);

  /// No description provided for @verifyEmailSuccessMsg.
  ///
  /// In en, this message translates to:
  /// **'Email verified! Signing you in...'**
  String get verifyEmailSuccessMsg;

  /// No description provided for @loginVerifyAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get loginVerifyAccountAction;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordHeading.
  ///
  /// In en, this message translates to:
  /// **'Forgot Your Password?'**
  String get forgotPasswordHeading;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email to receive a 6-digit password reset code.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordSendBtn.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Code'**
  String get forgotPasswordSendBtn;

  /// No description provided for @forgotPasswordCodeSentMsg.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email, a password reset code has been sent.'**
  String get forgotPasswordCodeSentMsg;

  /// No description provided for @forgotPasswordResetHeading.
  ///
  /// In en, this message translates to:
  /// **'Set New Password'**
  String get forgotPasswordResetHeading;

  /// No description provided for @forgotPasswordResetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {email} and choose a new password.'**
  String forgotPasswordResetSubtitle(String email);

  /// No description provided for @forgotPasswordCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-Digit Reset Code'**
  String get forgotPasswordCodeLabel;

  /// No description provided for @forgotPasswordNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get forgotPasswordNewPasswordLabel;

  /// No description provided for @forgotPasswordConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get forgotPasswordConfirmPasswordLabel;

  /// No description provided for @forgotPasswordPasswordLengthError.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get forgotPasswordPasswordLengthError;

  /// No description provided for @forgotPasswordPasswordMismatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get forgotPasswordPasswordMismatchError;

  /// No description provided for @forgotPasswordResetBtn.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get forgotPasswordResetBtn;

  /// No description provided for @forgotPasswordResetSuccessMsg.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully. Please sign in with your new password.'**
  String get forgotPasswordResetSuccessMsg;

  /// No description provided for @forgotPasswordChangeEmailBtn.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get forgotPasswordChangeEmailBtn;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'hi',
    'kn',
    'ml',
    'ta',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ml':
      return AppLocalizationsMl();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
