// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SafeRoute';

  @override
  String get languageAndRegionTitle => 'Language & Region';

  @override
  String get languageSectionSubtitle => 'Choose your preferred app language';

  @override
  String get appLanguageLabel => 'App Language';

  @override
  String get chooseLanguageTitle => 'Choose App Language';

  @override
  String get chooseLanguageSubtitle =>
      'Applies immediately across SafeRoute and AI guidance';

  @override
  String get languageDefaultLabel => 'Default';

  @override
  String get languageActiveBadge => 'ACTIVE';

  @override
  String languageChangedBanner(String languageName) {
    return 'App language updated to $languageName';
  }

  @override
  String get languageChangeButtonTooltip => 'Change app language';

  @override
  String get closeButton => 'Close';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSettings => 'Settings';

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get welcomePill => 'Women Safety Navigation';

  @override
  String get welcomeHeroSubtitle =>
      'AI-Powered Women\'s Safety & Emergency Navigation';

  @override
  String get welcomeTagline =>
      '\"Navigate with confidence. Reach help when it matters.\"';

  @override
  String get welcomeFeature1Title => 'Smart Safety Scoring';

  @override
  String get welcomeFeature1Desc =>
      'Evaluates lighting, road characteristics, and community hazard notices across alternative walking routes.';

  @override
  String get welcomeFeature2Title => 'Consent-First Emergency SOS';

  @override
  String get welcomeFeature2Desc =>
      'Prepares GPS-linked emergency alerts for your trusted contacts with explicit confirmation before sharing.';

  @override
  String get welcomeFeature3Title => 'Nearby Help Points (OSM)';

  @override
  String get welcomeFeature3Desc =>
      'Locates nearby police stations and hospitals from OpenStreetMap with walking directions handoff.';

  @override
  String get welcomeGetStarted => 'Get Started';

  @override
  String get welcomeAlreadyAccount => 'I already have an account';

  @override
  String get welcomeExploreGuest => 'Explore as Guest →';

  @override
  String get loginTitle => 'Sign In';

  @override
  String get loginDemoBadge => 'DEMO MODE AUTH';

  @override
  String get loginHeading => 'Welcome Back';

  @override
  String get loginSubtitle =>
      'Sign in to access your trusted contacts and safe routes.';

  @override
  String get loginDemoNoticeTitle => 'Local Demo Authentication';

  @override
  String get loginDemoNoticeMessage =>
      'Pre-filled sample credentials validate locally on your device for preview purposes. No backend account database is connected.';

  @override
  String get loginEmailLabel => 'Email Address';

  @override
  String get loginEmailEmptyError => 'Please enter your email';

  @override
  String get loginEmailInvalidError => 'Please enter a valid email address';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordLengthError =>
      'Password must be at least 6 characters';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginForgotPasswordDemoMsg =>
      'Demo Mode: Password reset is simulated locally and no email is sent.';

  @override
  String get loginNoAccountPrompt => 'Don\'t have an account?';

  @override
  String get loginSignUpAction => 'Sign Up';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerDemoBadge => 'DEMO MODE REGISTRATION';

  @override
  String get registerHeading => 'Join SafeRoute';

  @override
  String get registerSubtitle =>
      'Set up your safety profile and configure emergency contacts.';

  @override
  String get registerDemoNoticeTitle => 'Local Demo Mode';

  @override
  String get registerDemoNoticeMessage =>
      'Registration validates inputs locally to preview SafeRoute. Account details are not uploaded to a remote auth server.';

  @override
  String get registerFullNameLabel => 'Full Name';

  @override
  String get registerFullNameHint => 'e.g. Ananya Sharma';

  @override
  String get registerFullNameError => 'Please enter your name';

  @override
  String get registerEmailHint => 'ananya@example.com';

  @override
  String get registerEmailError => 'Please enter a valid email';

  @override
  String get registerPhoneLabel => 'Mobile Phone Number';

  @override
  String get registerPhoneHint => '+91 98765 43210';

  @override
  String get registerPhoneError => 'Please enter a valid phone number';

  @override
  String get registerTermsAgree =>
      'I agree to the Terms of Service & Privacy Policy';

  @override
  String get registerTermsRequiredMsg =>
      'Please accept the Terms of Service to continue.';

  @override
  String get registerSubmitButton => 'Create Safety Account';

  @override
  String get registerHaveAccountPrompt => 'Already have an account?';

  @override
  String get homeGuideTooltip => 'Interactive User Guide';

  @override
  String get homeAlertsTooltip => 'Safety Alerts';

  @override
  String get homeNoActiveAlertsMsg =>
      'No active safety alerts in your vicinity.';

  @override
  String get homeAiFabTooltip => 'Open Safety AI Assistant';

  @override
  String get homeAiFabLabel => 'Safety AI';

  @override
  String get homeGreeting => 'Hello, Ananya 👋';

  @override
  String get homeGreetingSubtitle => 'Where do you want to safely walk today?';

  @override
  String get homeApiChecking => 'Connecting...';

  @override
  String get homeApiConnected => 'Connected';

  @override
  String get homeApiOffline => 'Offline';

  @override
  String get homeSosTitle => 'Emergency SOS';

  @override
  String get homeSosSubtitle =>
      'Prepare a consent-confirmed alert & GPS link for trusted contacts';

  @override
  String get homeSearchTitle => 'Search safe destination...';

  @override
  String get homeSearchSubtitle => 'Compare walking routes & safety estimates';

  @override
  String get homeOverviewTitle => 'Safety Context Overview';

  @override
  String get homeOverviewBadge => 'SAFETY OVERVIEW';

  @override
  String get homeOverviewDesc =>
      'Open Map and select a route to calculate route-specific estimates and query live OpenStreetMap help points.';

  @override
  String get homeMetricLightingLabel => 'Lighting';

  @override
  String get homeMetricLightingValue => 'Rule Model';

  @override
  String get homeMetricHelpLabel => 'Help Points';

  @override
  String get homeMetricHelpValue => 'Live OSM';

  @override
  String get homeMetricReportsLabel => 'Reports';

  @override
  String get homeMetricReportsValue => 'Unverified';

  @override
  String get homeFeaturesTitle => 'Safety Navigation Features';

  @override
  String get homeFeaturesSubtitle => 'Quick access to core SafeRoute tools';

  @override
  String get homeFeatureRoutesTitle => 'Safe Routes';

  @override
  String get homeFeatureRoutesSub => 'Compare walking paths';

  @override
  String get homeFeatureSosTitle => 'SOS Handoff';

  @override
  String get homeFeatureSosSub => 'Consent-first alert';

  @override
  String get homeFeatureReportsTitle => 'Safety Reports';

  @override
  String get homeFeatureReportsSub => 'View & submit hazards';

  @override
  String get homeFeatureHelpTitle => 'Nearby Help';

  @override
  String get homeFeatureHelpSub => 'Police & Hospitals (OSM)';

  @override
  String get homeGuideCardTitle => 'Interactive User Guide';

  @override
  String get homeGuideCardBadge => '9 STEPS';

  @override
  String get homeGuideCardSub =>
      'Learn safe routes, hazard reports & SOS handoff step by step';

  @override
  String get homeTipTitle => 'Safety Companion Tip';

  @override
  String get homeTipMessage =>
      'When walking after dark, prefer well-lit main streets with open shops. Safety scores are advisory estimates and do not guarantee personal safety.';

  @override
  String get profileTitle => 'User & Safety Profile';

  @override
  String get profileDemoBadge => 'DEMO PROFILE';

  @override
  String get profileDemoIdentityNote =>
      'Sample demo identity stored locally (no cloud account synced).';

  @override
  String get profileTrustedContactsTitle => 'Trusted Emergency Contacts';

  @override
  String profileContactsSelectedCount(int selectedCount, int totalCount) {
    return '$selectedCount of $totalCount selected for SOS alerts (saved on device)';
  }

  @override
  String get profileAddContact => 'Add Contact';

  @override
  String get profileNoContacts => 'No trusted contacts added yet.';

  @override
  String get profileAddContactPrompt =>
      'Add at least one trusted contact so SOS alerts can be prepared quickly.';

  @override
  String get profileAddFirstContact => 'Add First Contact';

  @override
  String get profileRemoveContactTooltip => 'Remove contact';

  @override
  String get profileSettingsSectionTitle => 'App Settings & Diagnostics';

  @override
  String get profileSettingsCardTitle => 'Settings, Preferences & Labs';

  @override
  String get profileSettingsCardSub =>
      'Language, safety preferences, backend health & Satellite Map PoC';

  @override
  String get profileLogout => 'Log Out';

  @override
  String get contactDialogTitle => 'Add Trusted Contact';

  @override
  String get contactDialogNameLabel => 'Contact Name';

  @override
  String get contactDialogNameHint => 'e.g. Sister';

  @override
  String get contactDialogPhoneLabel => 'Phone Number';

  @override
  String get contactDialogRelationLabel => 'Relationship';

  @override
  String get contactDialogRelationHint => 'Parent / Friend / Sibling';

  @override
  String get contactDialogSave => 'Save Contact';

  @override
  String get settingsSafetySectionTitle => 'Safety Navigation Preferences';

  @override
  String get settingsSafetySectionSub =>
      'Configure how SafeRoute previews safety options';

  @override
  String get settingsAvoidDarkTitle => 'Prefer Lit & Commercial Streets';

  @override
  String get settingsAvoidDarkSub =>
      'UI preference preview only (scoring weights stay fixed)';

  @override
  String get settingsRequireConsentTitle =>
      'Require Consent Before Location Share';

  @override
  String get settingsRequireConsentSub =>
      'SOS always requires explicit checkbox confirmation';

  @override
  String get settingsShakeTitle => 'Shake-to-Open SOS Preference';

  @override
  String get settingsShakeSub =>
      'Preview toggle only — hardware shake detection is not active';

  @override
  String get settingsScopeTitle => 'Preference Scope Disclosure';

  @override
  String get settingsScopeMessage =>
      'Preferences here are stored for this session only. Emergency SOS always prompts for explicit consent before preparing or sharing any location link.';

  @override
  String get settingsBackendSectionTitle => 'Service Status';

  @override
  String get settingsBackendSectionSub =>
      'Live safety scoring, SOS & report sync';

  @override
  String get settingsApiStatusTitle => 'Connection Status';

  @override
  String get settingsStatusChecking => 'CHECKING...';

  @override
  String get settingsStatusOnline => 'ONLINE';

  @override
  String get settingsStatusOffline => 'OFFLINE';

  @override
  String settingsEndpointLabel(String url) {
    return 'Endpoint: $url';
  }

  @override
  String get settingsCheckingBtn => 'Checking...';

  @override
  String get settingsTestConnectionBtn => 'Test Connection';

  @override
  String get settingsHelpSectionTitle => 'Help & Guided Practice';

  @override
  String get settingsHelpSectionSub =>
      'Beginner walkthroughs and safe SOS simulation';

  @override
  String get settingsGuideRowTitle => 'User Guide & SOS Practice';

  @override
  String get settingsGuideRowSub =>
      '9-step feature walkthrough with SOS practice option';

  @override
  String get settingsPracticeRowTitle => 'Practice SOS Mode';

  @override
  String get settingsPracticeRowSub =>
      'Dry-run simulation with sample data (never sends SMS)';

  @override
  String get settingsSimulationBadge => 'SIMULATION';

  @override
  String get settingsLabsSectionTitle => 'Experimental Labs';

  @override
  String get settingsLabsSectionSub =>
      'Isolated prototypes kept separate from production map';

  @override
  String get settingsSatelliteTitle => 'Satellite Map PoC (MapLibre)';

  @override
  String get settingsIsolatedBadge => 'ISOLATED POC';

  @override
  String get settingsSatelliteDesc =>
      'Tests OpenAerialMap, Esri World Imagery evaluation tiles, and OpenFreeMap labels separately from the main Stage 1–9 map.';

  @override
  String get settingsSatelliteBtn => 'Open Satellite Map PoC (MapLibre)';

  @override
  String get settingsPrivacyTitle => 'Privacy & Emergency Notice';

  @override
  String get settingsPrivacyMessage =>
      'SafeRoute never continuously tracks or transmits your GPS location without explicit permission. In immediate danger, always dial 112 directly.';

  @override
  String get aiScreenTitle => 'Safety Assistant';

  @override
  String get aiClearChatTooltip => 'Clear chat';

  @override
  String get aiConversationClearedMsg =>
      'Conversation cleared for this session.';

  @override
  String get aiStatusCheckingPill => 'CHECKING...';

  @override
  String get aiStatusLivePill => 'LIVE AI';

  @override
  String get aiStatusOfflinePill => 'OFFLINE GUIDANCE';

  @override
  String get aiOfflineNotLiveBadge => 'OFFLINE GUIDANCE — NOT LIVE AI';

  @override
  String get aiSafetyBannerMessage =>
      'Informational guidance only — never guarantees safety, contacts police, or triggers SOS/SMS. In danger, dial 112.';

  @override
  String get aiNearbyToggleTitle => 'Nearby Help Lookup (Consent Opt-In)';

  @override
  String get aiNearbyToggleOnSub =>
      'Consented • Approximate GPS used only for OpenStreetMap help points';

  @override
  String get aiNearbyToggleOffSub =>
      'OFF by default • No location shared with AI';

  @override
  String get aiConsentDialogTitle => 'Share Location for Nearby Help?';

  @override
  String get aiConsentDialogBody =>
      'Only if you allow this, SafeRoute will read a one-time approximate GPS position to look up nearby OpenStreetMap police stations and hospitals.\n\n• Stays OFF unless you turn it on.\n• Raw GPS coordinates, profile info, and trusted contacts are NEVER sent to Gemini.\n• SafeRoute cannot verify live opening hours or staffing.';

  @override
  String get aiConsentKeepOff => 'Keep OFF';

  @override
  String get aiConsentAllow => 'Allow Nearby Lookup';

  @override
  String get aiGpsErrorFallback =>
      'Could not acquire GPS location. Nearby location sharing remains OFF.';

  @override
  String get aiEmptyQueryError =>
      'Please enter a safety or SafeRoute question first.';

  @override
  String get aiSendErrorFallback =>
      'Could not complete that request. Try again or ask an offline question.';

  @override
  String get aiWelcomeTitle => 'Hello! I am your SafeRoute Safety Assistant';

  @override
  String get aiWelcomeSubChecking =>
      'Checking whether live AI or offline guidance is active...';

  @override
  String get aiWelcomeSubLive =>
      'Live AI is ready (with automatic Offline Guidance fallback if offline).';

  @override
  String get aiWelcomeSubOffline =>
      'Offline Guidance is active — responses use prewritten SafeRoute help, not live AI.';

  @override
  String get aiWelcomeDesc =>
      'Ask in simple words about route safety scores, using Emergency SOS safely, walking tips, or SafeRoute features. Chat history stays in memory for this session only.';

  @override
  String get aiSuggestedTitle => 'Suggested questions';

  @override
  String get aiChipSafetyScore => 'How does my safety score work?';

  @override
  String get aiChipSos => 'How do I use SOS?';

  @override
  String get aiChipNearbyHelp => 'How can I find nearby help?';

  @override
  String get aiChipTips => 'Give me some safety tips.';

  @override
  String get aiInputHint => 'Ask about safety tips, routes, or SOS...';

  @override
  String get aiSendBtn => 'Send';

  @override
  String get aiVerifiedOsmTitle => 'Verified OpenStreetMap Nearby Help Points';

  @override
  String get aiTypingText => 'SafeRoute Assistant is preparing guidance...';

  @override
  String get offlineReasonNotConfigured =>
      '(Live assistant is currently unavailable; showing prewritten offline guidance.)';

  @override
  String get offlineReasonTimeout =>
      '(Live AI timed out; showing prewritten offline guidance.)';

  @override
  String get offlineReasonRateLimited =>
      '(Live AI rate limit reached; showing prewritten offline guidance.)';

  @override
  String get offlineReasonAuthError =>
      '(Live AI credentials unavailable on the server; showing prewritten offline guidance.)';

  @override
  String get offlineReasonBackendError =>
      '(Live assistant is temporarily unavailable; showing prewritten offline guidance.)';

  @override
  String get offlineReasonNetwork =>
      '(No internet connection detected; showing prewritten offline guidance.)';

  @override
  String get offlineReasonDefault =>
      '(Live AI is currently unavailable; showing prewritten offline guidance.)';

  @override
  String get offlineNearbyRefusalBody =>
      'Live OpenStreetMap lookup is unavailable right now, so I cannot check or invent any nearby police stations, hospitals, addresses, or opening hours while offline.\n\nHow SafeRoute Nearby Help works when online:\n• Tap \"Help Points\" on the Map (or choose the \"Police\" or \"Hospitals\" filter chips at the top).\n• Wait a few seconds for genuine nearby OpenStreetMap Overpass/Nominatim locations to load.\n• Switch cleanly between \"All\", \"Police\", and \"Hospitals\" inside the sheet without closing it.\n• Tap any listing to focus it on the map, or tap \"Open Directions\" to open Google Maps or your browser.\n\nImportant notice: Help Point names, addresses, and hours come from OpenStreetMap contributors. SafeRoute cannot confirm whether a clinic or police post is currently open, staffed, or accepting walk-ins.\n\nIf you need urgent help right now, dial your local emergency helpline directly (for example 112 Emergency, 1091 Women Helpline, or 108 Ambulance).';

  @override
  String get offlineSafetyScoresBody =>
      'How SafeRoute Route Safety Scores Work (0–100 Scale):\nSafeRoute compares available walking paths using five transparent rule-based factors (weights sum to 100%):\n1. Street Lighting & Visibility — 25% (evaluates street lighting coverage & time-of-day solar model)\n2. Community Safety Reports — 25% (nearby recent user hazard reports & severity)\n3. Road & Area Characteristics — 20% (pedestrian walkways & urban street activity)\n4. Nearby Emergency Services — 20% (proximity to documented police stations & hospitals)\n5. Data Availability & Reliability — 10% (completeness of underlying map data)\n\nRisk Thresholds: Low Risk >= 75 • Medium Risk 50–74 • High Risk < 50.\n\nUsing Alternative Routes:\n• Scroll horizontally across Route 1 (\"SAFEST\") and Route 2 (\"ALT\") cards to compare scores, distances, and walk times.\n• Tap any route card to highlight its path on the map and update the recommendation banner and score index.\n• Tap \"Factors\" inside the Safety Index card to inspect all 5 weighted factor scores (Street Lighting, Community Reports, Road Type, Nearby Help, and Data Coverage).\n• Review the contextual safety tips listed below the factor bars for your chosen path.\n\nImportant Limitation: Safety scores are informational rule-based estimates derived from map attributes, time of day, and unverified/demo hazard notices. They do NOT monitor live CCTV or real-time crime and never guarantee personal safety.';

  @override
  String get offlineSosBody =>
      'How Emergency SOS Works in SafeRoute:\n• In the SOS tab, tap the large red \"SOS — TAP FOR HELP\" button (at least 1 trusted contact must be selected).\n• Review the \"Confirm Emergency SOS\" dialog: check the GPS link, add an optional note, and tick the required explicit consent box.\n• Tap \"Confirm & Prepare Alert\" to generate your formatted emergency message and backend demo record.\n• Tap \"Open Device SMS\" to open your messaging app pre-filled — review the message and press Send yourself, or tap 112 / 1091 / 108 to confirm opening your phone dialer.\n\nCritical Reality Check:\nSafeRoute prepares an SMS handoff and opens your device messaging app — YOU must press Send inside your SMS app for messages to leave your phone. Police or 112 are never contacted automatically; dial 112 directly in immediate danger.\n\nWant to rehearse safely? Open SOS -> \"Start Safe SOS Simulation\" (or Settings -> Practice SOS Mode) to walk through all 5 simulation steps using sample data without sending SMS or calling anyone.';

  @override
  String get offlineWomensSafetyTipsBody =>
      'Practical Walking Safety Guidance:\n1. Prefer well-lit main streets with open shops and regular pedestrian or commercial activity.\n2. Keep at least one trusted contact informed of your planned route and expected arrival time.\n3. Stay aware of your surroundings — keep phone battery charged and lower headphone volume in quiet areas.\n4. If you feel followed or uncomfortable, step into an open public venue (store, pharmacy, cafe, transit kiosk) and call a trusted contact or 112 / 1091 directly.\n5. In SafeRoute, compare Alternative Routes on the Map before starting and keep Trusted Contacts selected in Profile.\n\nReminder: Safety tips and scores are advisory only and never guarantee personal safety.';

  @override
  String get offlineGuideOverviewIntro =>
      'SafeRoute Interactive User Guide Covers 9 Core Features:';

  @override
  String get offlineGuideOverviewPrompt =>
      'Ask me about any topic above (for example: \"5 safety score factors\", \"how SOS works\", \"community reports\", or \"night walking safety tips\").';

  @override
  String get offlineGeneralIntro =>
      'I can help offline with SafeRoute questions, safety scores, SOS steps, and practical safety tips!';

  @override
  String get guideHomeTitle => 'Home Dashboard';

  @override
  String get guideHomeSubtitle =>
      'Your starting point for navigation tools, backend status, and SOS access.';

  @override
  String get guideHomeBody =>
      'Home Dashboard\nThe Home tab gives you a calm overview without clutter. From here you can jump directly to destination search, open Nearby Help, check community reports, inspect server connectivity, or reach Emergency SOS.\n\nSteps:\n• Check the top-right status pill (\"API Connected\" or \"API Offline\") — tap it anytime to re-check backend connectivity.\n• Tap \"Search safe destination...\" to jump straight to the Map tab and plan a walk.\n• Use the 4 feature cards (\"Safe Routes\", \"SOS Handoff\", \"Safety Reports\", \"Nearby Help\") as one-tap shortcuts.\n• Tap the settings gear icon at the top right to view safety preferences and connectivity diagnostics.\n\nNote (About Sample & Demo Information): Sign-in accounts and profile details use Local Demo Mode on your device. Home overview cards labeled SAMPLE / MODEL INFO explain capabilities rather than showing live crime or street-sensor streams.';

  @override
  String get guideMapTitle => 'Map & Current Location';

  @override
  String get guideMapSubtitle =>
      'View OpenStreetMap streets and request your live GPS position safely.';

  @override
  String get guideMapBody =>
      'Map & Current Location\nSafeRoute displays interactive OpenStreetMap street maps centered around your current position. GPS is requested only when needed for navigation, reporting, or SOS — never tracked secretly in the background.\n\nSteps:\n• Allow location permission when prompted so SafeRoute can center the map on your position.\n• Look at the bottom status card to confirm \"ACQUIRED\" coordinates and accuracy in meters.\n• Use the floating \"+\" and \"-\" buttons on the right to zoom, or tap the target button to recenter on yourself.\n• Tap the top-right location icon anytime if you walked to a new spot and want a fresh GPS reading.\n\nNote (Map & GPS Availability): Map tiles and addresses rely on public OpenStreetMap services and active device GPS permissions. Indoors or on emulators without a mock location fix, GPS may stay pending until granted or set.';

  @override
  String get guideSearchTitle => 'Destination Search';

  @override
  String get guideSearchSubtitle =>
      'Find landmarks, bus stops, stations, and streets before you start walking.';

  @override
  String get guideSearchBody =>
      'Destination Search\nType any nearby destination in the white search bar at the top of the Map screen. Matching places from OpenStreetMap Nominatim appear automatically after a short pause so you can pick the exact spot.\n\nSteps:\n• Tap the \"Search destination...\" bar at the top of the Map screen and type a landmark, road, or station name.\n• Wait briefly (under a second) for Nominatim suggestions to load below the bar.\n• Tap the matching place in the list to place a red destination flag on the map.\n• Tap the clear (\"X\") icon inside the search bar or \"Clear\" on the bottom card anytime to start over.\n\nNote (Public Search Rate Limits): Public OpenStreetMap Nominatim servers limit rapid requests. If a search fails or returns no matches, wait a few seconds or try a clearer street or landmark name.';

  @override
  String get guideRoutesTitle => 'Walking Route Generation';

  @override
  String get guideRoutesSubtitle =>
      'Generate practical pedestrian walking paths from your live GPS location.';

  @override
  String get guideRoutesBody =>
      'Walking Route Generation\nAs soon as you choose a destination with GPS active, SafeRoute requests pedestrian walking routes from OpenStreetMap OSRM and calculates walking distance and estimated walk duration.\n\nSteps:\n• Ensure your live GPS status shows ACQUIRED before or right after selecting a destination.\n• SafeRoute automatically fetches up to two practical walking routes and draws them on the map.\n• Check the Distance and Walk Time metric tiles for the currently selected route.\n• Tap \"Fit Map\" to zoom out smoothly and see your entire walking path from start to finish.\n\nNote (Routing Data Disclosure): Walking directions come from OpenStreetMap road and footpath data. Temporary construction, closed gates, or local obstructions may not appear on the map — always follow real-world sidewalks and signals.';

  @override
  String get guideSafetyScoresTitle => 'Alternative Routes & Safety Scores';

  @override
  String get guideSafetyScoresSubtitle =>
      'Compare alternative walking options with transparent 0–100 estimates.';

  @override
  String get guideReportsTitle => 'Community Hazard Reports';

  @override
  String get guideReportsSubtitle =>
      'View nearby hazard notices and submit anonymous concern reports.';

  @override
  String get guideReportsBody =>
      'Community Hazard Reports\nTravelers can view nearby hazard pins (like broken streetlights or dark stretches) and anonymously flag new concerns at their current GPS location to inform others nearby.\n\nSteps:\n• Tap the \"Reports\" filter chip on the Map or tap any colored hazard marker on the map to read details.\n• To report an issue where you are standing, tap the amber \"Report\" button on the left side of the Map.\n• Wait for your GPS coordinates to lock, choose a category (e.g., Broken Streetlight), optionally add a brief description without personal details, and tap \"Submit Report\".\n• Look out for \"Pending\", \"DEMO SAMPLE\", and \"Older (>48h)\" badges when reading any report.\n\nNote (Unverified & In-Memory Report Storage): Community reports are user-submitted, NOT automatically verified, and NOT sent to police. Sample reports labeled DEMO SAMPLE exist for demonstration, and backend report storage resets when the server restarts.';

  @override
  String get guideNearbyHelpTitle => 'Nearby Police Stations & Hospitals';

  @override
  String get guideNearbyHelpSubtitle =>
      'Discover real OpenStreetMap public help locations and open walking directions.';

  @override
  String get guideProfileTitle => 'Profile & Trusted Contacts';

  @override
  String get guideProfileSubtitle =>
      'Manage the people who will be included when you prepare an SOS alert.';

  @override
  String get guideProfileBody =>
      'Profile & Trusted Contacts\nYour Profile screen holds your trusted emergency contact list. Choosing who is checked determines whose phone numbers are prefilled if you activate Emergency SOS.\n\nSteps:\n• Open the Profile tab at the bottom right to inspect your Demo Profile card and contact list.\n• Use the checkbox beside each contact to include or exclude them from SOS alert preparation.\n• Tap \"Add Contact\" to save a family member, friend, or guardian with their name, phone, and relation.\n• Keep at least 1 trusted contact checked — Emergency SOS will ask you to select someone before activating.\n\nNote (Demo Profile Disclosure): Sample identity details (\"Ananya Sharma\" / \"DEMO PROFILE\") are stored locally for demonstration without cloud account sync. Always verify real phone numbers when testing with people you trust.';

  @override
  String get guideSosTitle => 'Emergency SOS Process';

  @override
  String get guideSosSubtitle =>
      'Consent-first alert preparation, manual SMS handoff, and hotline dialer.';

  @override
  String get navHome => 'Home';

  @override
  String get navMap => 'Map';

  @override
  String get navSos => 'SOS';

  @override
  String get navProfile => 'Profile';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNext => 'Next';

  @override
  String get commonPrevious => 'Previous';

  @override
  String get commonFinish => 'Finish';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonUpdate => 'Update';

  @override
  String get mapScreenTitle => 'Safety Navigation Map';

  @override
  String get mapRefreshGpsTooltip => 'Refresh GPS Position';

  @override
  String get mapZoomInTooltip => 'Zoom In';

  @override
  String get mapZoomOutTooltip => 'Zoom Out';

  @override
  String get mapRecenterTooltip => 'Recenter on My Location';

  @override
  String get mapSearchHint => 'Search destination (e.g. Central Station)...';

  @override
  String get mapFilterAll => 'All';

  @override
  String get mapFilterRoutes => 'Routes';

  @override
  String get mapFilterReports => 'Reports';

  @override
  String get mapFilterHelpPoints => 'Help Points';

  @override
  String get mapFilterPolice => 'Police';

  @override
  String get mapFilterHospitals => 'Hospitals';

  @override
  String get mapNoMatchesFound =>
      'No matching destinations found. Try another landmark or street.';

  @override
  String get mapDetectGpsFirst =>
      'Please detect your current GPS location first to generate walking routes.';

  @override
  String get mapCenteredGpsMsg => 'Map centered to your current GPS position.';

  @override
  String get mapSelectDestCompareMsg =>
      'Select a destination above to compare alternative safe routes.';

  @override
  String get mapActionReport => 'Report';

  @override
  String get mapActionReports => 'Reports';

  @override
  String get mapActionHelpPoints => 'Help Points';

  @override
  String mapReportSubmittedMsg(String category) {
    return 'Community report ($category) submitted — unverified.';
  }

  @override
  String mapStatusUpdatedMsg(String status) {
    return 'Report status updated to $status.';
  }

  @override
  String get mapDirectionsErrorMsg => 'No browser or map app available.';

  @override
  String get mapCopyLink => 'Copy Link';

  @override
  String mapRouteToLabel(String destination) {
    return 'Route to $destination';
  }

  @override
  String get mapSelectedDestination => 'Selected Destination';

  @override
  String get mapGeneratingRoutes =>
      'Generating walking routes & comparing safety scores...';

  @override
  String get mapMetricDistance => 'Distance';

  @override
  String get mapMetricWalkTime => 'Walk Time';

  @override
  String get mapOsrmMultiRoute => 'Multiple Routes';

  @override
  String get mapRouteCalcViaOsrm =>
      'Walking route calculated via OpenStreetMap';

  @override
  String get mapFitMap => 'Fit Map';

  @override
  String get mapClearRoutes => 'Clear Routes';

  @override
  String get mapCalculateCompare => 'Calculate & Compare Routes...';

  @override
  String get mapCompareSafeRoutes => 'Compare Safe Routes';

  @override
  String mapRoutesAvailable(int count) {
    return '$count Walking Routes Available';
  }

  @override
  String get mapCompareSafestHint =>
      'Compare options below — Safest route selected';

  @override
  String get mapCalculatingScores => 'Calculating safety scores...';

  @override
  String mapCompareRoutesTitle(int count) {
    return 'Compare Walking Routes ($count)';
  }

  @override
  String mapRouteNumber(int index) {
    return 'Route $index';
  }

  @override
  String get mapBadgeSafest => 'SAFEST';

  @override
  String get mapBadgeAlt => 'ALT';

  @override
  String get mapScoringProgress => 'Scoring...';

  @override
  String get mapRecommendedBannerTitle => 'RECOMMENDED SAFE ROUTE';

  @override
  String get mapAlternativeBannerTitle => 'ALTERNATIVE ROUTE SELECTED';

  @override
  String get mapSwitchToSafest => 'Switch to Safest';

  @override
  String mapRouteSafetyIndex(String routeName) {
    return '$routeName Safety Index';
  }

  @override
  String mapScoreOutOf100(int score) {
    return 'Score: $score/100';
  }

  @override
  String get mapOfflineEstimate => 'Offline Estimate';

  @override
  String get mapHideFactors => 'Hide';

  @override
  String get mapShowFactors => 'Factors';

  @override
  String get mapFactorContributionsHeading => 'SAFETY FACTOR CONTRIBUTIONS';

  @override
  String get mapSafetyTipsHeading => 'Safety Tips for this Route';

  @override
  String get mapSafetyNoticeTitle => 'Safety Advisory & Data Notice';

  @override
  String mapRecommendationReasonPrefix(String reason) {
    return 'Reason: $reason';
  }

  @override
  String mapRecReasonFormatted(int score, String risk, int lighting) {
    return 'Recommended for Safety: Highest safety score ($score/100, $risk) with favorable pedestrian lighting ($lighting/100) and walkway infrastructure.';
  }

  @override
  String mapAltReasonFormatted(int score, int diff) {
    return 'Alternative route option ($score/100 safety score, $diff pts lower than recommended).';
  }

  @override
  String mapWeightTag(int percent) {
    return '$percent% wt';
  }

  @override
  String get factorLightingName => 'Street Lighting & Visibility';

  @override
  String get factorReportsName => 'Community Safety Reports';

  @override
  String get factorRoadName => 'Road & Area Characteristics';

  @override
  String get factorEmergencyName => 'Nearby Emergency Services';

  @override
  String get factorReliabilityName => 'Data Coverage & Reliability';

  @override
  String get factorLightingDayDetail =>
      'Daylight navigation with clear path visibility.';

  @override
  String get factorLightingNightDetail =>
      'Night-time route estimate with reduced ambient lighting.';

  @override
  String get factorReportsDetail =>
      'Simulated and unverified community report baseline for pedestrian path.';

  @override
  String get factorRoadDetail =>
      'Route follows pedestrian pathways and designated sidewalks.';

  @override
  String get factorEmergencyDetail =>
      'Standard proximity to civic emergency and health centers.';

  @override
  String get factorReliabilityDetail =>
      'Local offline scoring fallback while backend is unreachable.';

  @override
  String get riskLow => 'Low Risk';

  @override
  String get riskMedium => 'Medium Risk';

  @override
  String get riskHigh => 'High Risk';

  @override
  String get safetyDefaultDisclaimer =>
      'Safety scores are informational estimates and do not guarantee personal safety. Always remain vigilant.';

  @override
  String get safetyDefaultDataNotice =>
      'Route comparison uses OpenStreetMap features and simulated community reports for demonstration.';

  @override
  String get safetyTipNight =>
      'Stick to primary lit streets and avoid unlit shortcuts or alleyways.';

  @override
  String get safetyTipContacts =>
      'Keep trusted contacts informed of your expected arrival time.';

  @override
  String get safetyTipVigilant =>
      'Stay attentive, avoid noise-canceling headphones, and keep your phone accessible.';

  @override
  String get safetyTipSosReady =>
      'Have the SafeRoute Emergency SOS button ready on your screen if needed.';

  @override
  String get mapYourLocation => 'Your Live Location';

  @override
  String get mapAcquiringGps => 'Acquiring GPS Position...';

  @override
  String get mapStatusAcquired => 'ACQUIRED';

  @override
  String get mapStatusPending => 'PENDING';

  @override
  String mapCoordsAccuracy(String lat, String lng, int acc) {
    return 'Lat: $lat, Lng: $lng • Accuracy ±${acc}m';
  }

  @override
  String get mapWaitingGpsFix => 'Waiting for GPS fix...';

  @override
  String get mapOsmAttribution => 'OpenStreetMap';

  @override
  String get mapOpenDirections => 'Open Directions';

  @override
  String get mapAllHelpPoints => 'All Help Points';

  @override
  String get mapEnableGps => 'Enable GPS';

  @override
  String get mapAppSettings => 'App Settings';

  @override
  String get mapRetryLocation => 'Retry Location';

  @override
  String get locationDisabledError =>
      'Location services (GPS) are turned off on your device. Please turn on GPS.';

  @override
  String get locationDeniedError =>
      'Location permission was denied. SafeRoute needs GPS access to detect your live position.';

  @override
  String get locationDeniedForeverError =>
      'Location permission is permanently denied in settings. Please enable it in App Settings.';

  @override
  String get geocodingRateLimitError =>
      'Search rate limit reached. Please wait a moment before searching again.';

  @override
  String get geocodingOfflineError =>
      'No internet connection. Please check your network to search destinations.';

  @override
  String get geocodingTimeoutError =>
      'Destination search timed out. Please try again.';

  @override
  String get geocodingUnexpectedError =>
      'Unexpected response from search service.';

  @override
  String get routingNoRouteError =>
      'No route found between the specified points.';

  @override
  String get routingOfflineError =>
      'No internet connection. Please check your network to calculate walking routes.';

  @override
  String get routingTimeoutError =>
      'Route calculation timed out. Please try again.';

  @override
  String get routingServiceError =>
      'Could not calculate a pedestrian route right now. Try another destination.';

  @override
  String get reportCatStreetlight => 'Broken Streetlight';

  @override
  String get reportCatDarkRoad => 'Dark Road';

  @override
  String get reportCatHarassment => 'Harassment Concern';

  @override
  String get reportCatSuspicious => 'Suspicious Activity';

  @override
  String get reportCatObstruction => 'Road Obstruction';

  @override
  String get reportCatOther => 'Other';

  @override
  String get reportStatusPending => 'Pending';

  @override
  String get reportStatusReviewed => 'Reviewed';

  @override
  String get reportStatusResolved => 'Resolved';

  @override
  String get reportUnverifiedBadge => 'Community-submitted (Unverified)';

  @override
  String get reportDemoSampleBadge => 'DEMO SAMPLE';

  @override
  String get reportOlderBadge => 'Older (>48h)';

  @override
  String get reportNoDescription => 'No additional description provided.';

  @override
  String reportReportedAt(String time) {
    return 'Reported: $time';
  }

  @override
  String reportCoordinatesLabel(String lat, String lng) {
    return 'Coordinates: $lat, $lng';
  }

  @override
  String get reportModeratorReview => 'Moderator Review';

  @override
  String get reportModerateTitle => 'Moderate Report Status';

  @override
  String get reportModerateDesc =>
      'Status updates require moderator authorization to prevent unverified tampering.';

  @override
  String get reportStatusFieldLabel => 'Report Status';

  @override
  String get reportModeratorKeyLabel => 'Moderator Authorization Key';

  @override
  String get reportModeratorKeyHint => 'Enter moderator key';

  @override
  String get reportModeratorAuthError =>
      'Moderator authorization failed. Valid moderator key required.';

  @override
  String get reportsSheetTitle => 'Community Safety Reports';

  @override
  String reportsSheetCount(int count) {
    return '$count nearby reports';
  }

  @override
  String get reportsRefreshTooltip => 'Refresh Reports';

  @override
  String get reportsEmptyTitle => 'No active community reports nearby.';

  @override
  String get reportsEmptySub =>
      'Reports are user-submitted and expire automatically.';

  @override
  String get reportsSubmitBtn => 'Submit a Report';

  @override
  String get reportsDefaultDisclaimer =>
      'Community reports are user-submitted and unverified. They expire automatically and are not sent to police.';

  @override
  String get reportDialogTitle => 'Report Safety Concern';

  @override
  String get reportRequestingGps => 'Requesting GPS permission & location...';

  @override
  String reportLocationCoords(String lat, String lng) {
    return 'Report Location: $lat, $lng';
  }

  @override
  String get reportGpsRequired => 'GPS Location Required';

  @override
  String get reportRetryGps => 'Retry GPS';

  @override
  String get reportGpsSettings => 'GPS Settings';

  @override
  String get reportSelectCategory => 'Select Category';

  @override
  String get reportDescLabel => 'Optional Description';

  @override
  String get reportDescHint => 'Describe issue briefly (avoid personal info)';

  @override
  String get reportAnonymousNotice =>
      'Submitted anonymously without your name or phone number. Community reports are unverified and not automatically sent to police.';

  @override
  String get reportSubmitButton => 'Submit Report';

  @override
  String reportDuplicateError(String category, int meters) {
    return 'A \'$category\' report was already submitted nearby (${meters}m away) within the last 30 minutes.';
  }

  @override
  String get helpSheetTitle => 'Nearby Help Points (OpenStreetMap)';

  @override
  String helpSheetCount(int count) {
    return '$count nearby places shown';
  }

  @override
  String get helpSheetGpsNeeded => 'GPS location needed for nearby lookup';

  @override
  String get helpRefreshTooltip => 'Refresh Help Points';

  @override
  String get helpGpsRequiredMsg =>
      'GPS location permission is required to search nearby police stations and hospitals.';

  @override
  String get helpFetchingMsg => 'Fetching genuine OpenStreetMap locations...';

  @override
  String get helpOsmUnavailableMsg => 'OpenStreetMap data unavailable.';

  @override
  String get helpNoneFoundMsg =>
      'No police stations or hospitals found in OpenStreetMap near this location.';

  @override
  String get helpSourceNoticeDefault =>
      'Locations sourced from OpenStreetMap contributors. SafeRoute cannot verify whether any police station or hospital is currently open or staffed.';

  @override
  String get helpCatPoliceStation => 'Police Station';

  @override
  String get helpCatHospital => 'Hospital';

  @override
  String distanceMetersAway(int meters) {
    return '$meters m away';
  }

  @override
  String distanceKmAway(String km) {
    return '$km km away';
  }

  @override
  String routeDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String routeDistanceKm(String km) {
    return '$km km';
  }

  @override
  String get routeTimeLessOneMin => '< 1 min';

  @override
  String routeTimeMins(int mins) {
    return '$mins mins';
  }

  @override
  String routeTimeHr(int hours) {
    return '$hours hr';
  }

  @override
  String routeTimeHrMin(int hours, int mins) {
    return '$hours hr $mins min';
  }

  @override
  String get sosAppBarTitle => 'Emergency SOS Center';

  @override
  String get sosHotlinesTitle => 'National Emergency Hotlines';

  @override
  String get sosHotlinesSub =>
      'Opens your phone dialer after confirmation (never auto-calls)';

  @override
  String get sosHotlineEmergency => 'National Emergency';

  @override
  String get sosHotlineWomen => 'Women Helpline';

  @override
  String get sosHotlineAmbulance => 'Ambulance';

  @override
  String get sosSafeguardsTitle => 'Privacy & Emergency Safeguards';

  @override
  String get sosSafeguardsBody =>
      'SafeRoute does not track your GPS in the background and never sends carrier SMS or calls police/112 automatically. When using Open Device SMS, review the message and press Send inside your messaging app.';

  @override
  String get sosStatusReady => 'READY';

  @override
  String get sosStatusPending => 'PENDING';

  @override
  String get sosStatusDemoOnly => 'DEMO ONLY';

  @override
  String get sosStatusSent => 'OPENED IN APP (PRESS SEND)';

  @override
  String get sosStatusFailed => 'FAILED';

  @override
  String get sosStatusCancelled => 'CANCELLED';

  @override
  String get sosStatusStopped => 'STOPPED';

  @override
  String sosBannerIdle(int count) {
    return 'Privacy Protected: Location is requested only when you tap SOS ($count contacts selected).';
  }

  @override
  String get sosBannerPending =>
      'Pending: Requesting GPS or preparing your SOS alert...';

  @override
  String get sosBannerDemoOnly =>
      'Demo Only: Alert recorded on backend. Use Open Device SMS below and press Send in your SMS app.';

  @override
  String get sosBannerSent =>
      'Handed off to device messaging app. Confirm by pressing Send in your messaging app.';

  @override
  String get sosBannerFailed =>
      'Server unavailable. Prepared alert & Google Maps link are ready locally for SMS or sharing.';

  @override
  String get sosBannerCancelled =>
      'Cancelled: No alert was sent and location sharing is inactive.';

  @override
  String get sosBannerStopped =>
      'Stopped: SOS alert ended and no location sharing is active.';

  @override
  String get sosSirenArmed => 'SIREN INDICATOR ARMED';

  @override
  String get sosGpsWarningBadge => 'GPS WARNING';

  @override
  String get sosTapForHelpBadge => 'TAP FOR HELP';

  @override
  String get sosTriggerAcquiringGps => 'GETTING GPS...';

  @override
  String get sosTriggerPreparing => 'PREPARING...';

  @override
  String get sosHeroTitle => 'Tap to Prepare SOS Alert';

  @override
  String get sosHeroSubtitle =>
      'Requires your explicit consent before sharing GPS or opening SMS.';

  @override
  String get sosTriggerSemantics => 'Activate Emergency SOS confirmation flow';

  @override
  String get sosPendingGpsCard =>
      'Pending: Requesting GPS permission & current location...';

  @override
  String get sosNeedContactSnack =>
      'Select or add at least 1 trusted emergency contact before activating SOS.';

  @override
  String get sosPracticeCardTitle => 'Practice SOS Safely';

  @override
  String get sosPracticeBadge => 'PRACTICE MODE';

  @override
  String get sosPracticeCardDesc =>
      'Rehearse every SOS step with sample contacts and sample GPS coordinates. Practice Mode never sends SMS or calls emergency services.';

  @override
  String get sosStartPracticeBtn => 'Start Safe SOS Simulation';

  @override
  String get sosPreparedMessageHeading => 'PREPARED SOS MESSAGE';

  @override
  String sosOpenMapLinkLabel(String url) {
    return 'Open Map Link: $url';
  }

  @override
  String get sosContactStatusesHeading => 'CONTACT DELIVERY STATUS';

  @override
  String get sosHandoffSectionHeading =>
      'USER-CONFIRMED MESSAGING (PRESS SEND IN APP)';

  @override
  String get sosOpenSmsBtn => 'Open Device SMS';

  @override
  String get sosShareAppsBtn => 'Share via Apps';

  @override
  String get sosCopyAlertBtn => 'Copy Alert';

  @override
  String get sosStopCancelBtn => 'Stop / Cancel Active Alert';

  @override
  String get sosCopiedSnack =>
      'SOS message and location link copied to clipboard.';

  @override
  String get sosNoSmsSnack =>
      'No SMS app available on this device. Use Share via Apps or Copy Alert below.';

  @override
  String get sosContactsTitle => 'Trusted Emergency Contacts';

  @override
  String get sosContactsAddFirstSub =>
      'Select or add at least 1 contact to activate SOS';

  @override
  String sosContactsSelectedSub(int selected, int total) {
    return '$selected of $total selected for SOS';
  }

  @override
  String get sosAddBtn => 'Add';

  @override
  String get sosNoContactsBanner =>
      'No trusted contacts added. Tap \"Add\" above to add someone you trust.';

  @override
  String get sosOptionsTitle => 'SOS & Privacy Options';

  @override
  String get sosSirenToggleTitle => 'Visual Siren Indicator';

  @override
  String get sosSirenToggleSub =>
      'High-visibility emergency banner indicator (on-screen visual only)';

  @override
  String get sosSirenActivatedSnack =>
      'Visual Siren indicator armed on screen (local visual deterrent).';

  @override
  String get sosSirenMutedSnack => 'Deterrent siren muted.';

  @override
  String get sosIncludeGpsToggleTitle => 'Include GPS Link After Confirmation';

  @override
  String get sosIncludeGpsToggleSub =>
      'Requests GPS only on SOS tap; requires confirmation to share';

  @override
  String get sosConfirmDialogTitle => 'Confirm Emergency SOS';

  @override
  String get sosConfirmPendingBadge =>
      'PENDING CONFIRMATION — Nothing sent yet';

  @override
  String sosConfirmGpsReadyCoords(String lat, String lng) {
    return 'GPS Location Ready ($lat, $lng)';
  }

  @override
  String get sosConfirmGpsUnavailable => 'GPS Location Unavailable';

  @override
  String get sosConfirmCouldNotAcquire => 'Could not acquire live location.';

  @override
  String sosConfirmMapsLinkLabel(String url) {
    return 'Maps Link: $url';
  }

  @override
  String get sosConfirmGpsWillNotAttach =>
      'GPS link will NOT be attached unless checked below.';

  @override
  String sosConfirmSelectedContacts(int count, String summary) {
    return 'Selected Contacts ($count): $summary';
  }

  @override
  String get sosConfirmPreparedHeading => 'PREPARED EMERGENCY MESSAGE';

  @override
  String get sosConfirmNoteLabel => 'Optional Situation Note';

  @override
  String get sosConfirmNoteHint => 'e.g. Walking near MG Road metro exit';

  @override
  String get sosConfirmIncludeGpsCheckbox =>
      'Include my GPS coordinates & Google Maps link';

  @override
  String get sosConfirmNoGpsCheckbox =>
      'GPS unavailable — alert prepared without coordinates';

  @override
  String get sosConfirmConsentCheckbox =>
      'I explicitly consent to share this SOS alert with the selected trusted contacts.';

  @override
  String get sosConfirmManualNotice =>
      'Notice: SMS is not sent automatically (press Send in your SMS app). Police/112 are not contacted automatically.';

  @override
  String get sosConfirmCancelBtn => 'Cancel SOS';

  @override
  String get sosConfirmProceedBtn => 'Confirm & Prepare Alert';

  @override
  String sosDialerTitle(String number, String label) {
    return 'Call $label ($number)?';
  }

  @override
  String sosDialerBody(String number) {
    return 'SafeRoute will open your device phone dialer with $number. SafeRoute never places automatic calls.';
  }

  @override
  String get sosDialerOpenBtn => 'Open Dialer';

  @override
  String sosDialerFailedSnack(String number) {
    return 'Could not open phone dialer for $number on this device.';
  }

  @override
  String get sosStatusLabelCancelled => 'Cancelled by User';

  @override
  String get sosStatusLabelStopped => 'Stopped by User';

  @override
  String get sosStatusLabelPending =>
      'Pending — Contacting SafeRoute Service...';

  @override
  String get sosStatusLabelFailedLocal =>
      'Server Unavailable (Prepared Locally)';

  @override
  String sosStatusLabelHandedOff(String channel) {
    return 'Handed Off to $channel (User-Confirmed)';
  }

  @override
  String get sosCancelledNotice =>
      'SOS activation cancelled. No location was shared and no alert was sent.';

  @override
  String get sosCancelledBeforeConfirmNotice =>
      'SOS alert cancelled prior to confirmation. Nothing was sent or shared.';

  @override
  String get sosPreparingBackendNotice =>
      'Preparing alert with SafeRoute backend...';

  @override
  String get sosNoticeDemoOnly =>
      'Demo Only: Use Device SMS or Share below to send to trusted contacts.';

  @override
  String sosNoticeFailedLocal(String errorDetails) {
    return 'Failed to dispatch via backend ($errorDetails). Your alert and Google Maps link are ready below — tap \"Open Device SMS\" or \"Share via Apps\" to notify contacts directly.';
  }

  @override
  String get sosNoticeStopped =>
      'SOS alert stopped. No background location tracking or alert broadcasting is active.';

  @override
  String get sosNoticeCancelled =>
      'SOS alert cancelled. No alerts were automatically transmitted.';

  @override
  String sosNoticeHandedOff(String channel) {
    return 'Prepared alert handed off to $channel. Please confirm tapping Send inside your device app. Police/112 services are NOT automatically notified.';
  }

  @override
  String sosSmsLead(String userName) {
    return 'EMERGENCY SOS from $userName: I need urgent help!';
  }

  @override
  String sosSmsGpsPart(String lat, String lng, String link) {
    return ' My current GPS location: $lat, $lng. Google Maps: $link';
  }

  @override
  String get sosSmsOmittedPart =>
      ' Location sharing was omitted by sender preference.';

  @override
  String get sosSmsUnavailablePart =>
      ' Live GPS coordinates were unavailable at this moment.';

  @override
  String sosSmsNotePart(String note) {
    return ' Note: $note';
  }

  @override
  String get sosSmsTail =>
      ' Please contact me immediately. (Prepared via SafeRoute — manual SMS Send required; not sent automatically)';

  @override
  String get practiceTitle => 'SOS Practice Mode';

  @override
  String get practiceExitBtn => 'Exit Practice';

  @override
  String get practiceBannerBadge => 'PRACTICE MODE — SIMULATION ONLY';

  @override
  String get practiceBannerDesc =>
      'This rehearsal stays 100% on your screen. It uses sample data only and never accesses real GPS, calls emergency services (112), or opens SMS, phone, or sharing apps.';

  @override
  String practiceStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get practiceLocalSimBadge => 'LOCAL SIMULATION';

  @override
  String get practiceCancelBtn => 'Cancel Practice';

  @override
  String get practiceStep1Title => 'Practice Readiness & Contact Preview';

  @override
  String get practiceStep2Title => 'Simulated GPS Location Preview';

  @override
  String get practiceStep3Title => 'Simulated Consent Review';

  @override
  String get practiceStep4Title => 'Simulated Alert Preparation';

  @override
  String get practiceStep5Title => 'Practice Summary & Reset';

  @override
  String get practiceSampleContactsTitle => 'Sample Contacts Preview';

  @override
  String get practiceSampleContactsSub =>
      'Toggle fictional contacts locally (your real contacts are never changed)';

  @override
  String get practiceSampleContact1Name => 'Meera (Sample Guardian)';

  @override
  String get practiceSampleContact1Rel => 'Sample Parent';

  @override
  String get practiceSampleContact2Name => 'Kavya (Sample Friend)';

  @override
  String get practiceSampleContact2Rel => 'Sample Contact';

  @override
  String get practiceSelectContactWarn =>
      'Select at least 1 sample contact above before starting the SOS practice drill.';

  @override
  String practiceStartBtn(int count) {
    return 'Simulate SOS Tap ($count Sample Selected)';
  }

  @override
  String get practiceGpsTitle => 'Simulated One-Time GPS Lookup';

  @override
  String get practiceGpsReady => 'SAMPLE READY';

  @override
  String get practiceGpsIdle => 'IDLE';

  @override
  String get practiceGpsExplain =>
      'In real SOS mode, SafeRoute requests your GPS only at the moment you tap SOS. Here in Practice Mode, we display fictional sample coordinates without reading your device GPS.';

  @override
  String get practiceSampleCoordsLabel => 'SAMPLE PRACTICE COORDINATES';

  @override
  String get practiceSampleLinkLabel =>
      'Sample Map Link Preview (Non-interactive)';

  @override
  String get practiceConsentReviewBtn => 'Consent Review';

  @override
  String get practiceConsentGateTitle => 'Practice Consent Gate';

  @override
  String get practiceConsentGateSub =>
      'Just like the real SOS flow, nothing is prepared until you explicitly review and check the consent box.';

  @override
  String get practiceNoteLabel => 'Optional Practice Situation Note';

  @override
  String get practiceNoteHint => 'e.g. Practicing near bus stop';

  @override
  String get practiceIncludeGpsLabel =>
      'Include sample GPS coordinates in preview';

  @override
  String get practiceConfirmCheckboxLabel =>
      'I understand this is Practice Mode and want to preview alert preparation.';

  @override
  String get practicePreparePreviewBtn => 'Prepare Preview';

  @override
  String get practicePreparedTitle => 'Simulated Prepared Alert';

  @override
  String get practiceNotSentBadge => 'PRACTICE ONLY — NOT SENT';

  @override
  String get practiceSmsPreviewHeading => 'SIMULATED SMS PREVIEW';

  @override
  String practiceSampleGpsLine(String lat, String lng, String url) {
    return 'Sample GPS: $lat, $lng (Preview Link: $url).';
  }

  @override
  String get practiceSampleGpsWithheld =>
      'Sample GPS withheld by your practice choice.';

  @override
  String practiceSampleSmsBody(String locPart, String notePart) {
    return '[PRACTICE SIMULATION — NOT SENT] Sample SOS preview for selected contacts. $locPart$notePart';
  }

  @override
  String get practiceSampleRecipientsHeading =>
      'Sample Recipients (Not Contacted):';

  @override
  String get practiceNotSentPill => 'NOT SENT';

  @override
  String get practiceSimulateHandoffBtn => 'Simulate SMS Handoff Preview';

  @override
  String get practiceMockHandoffFeedback =>
      'Practice Handoff Preview: In real SOS, this opens your SMS app where you must press Send yourself. Nothing was opened or sent here.';

  @override
  String get practiceFinishSimBtn => 'Finish Simulation';

  @override
  String get practiceCompleteTitle => 'Practice Simulation Complete';

  @override
  String get practiceCompleteSub => 'You completed every SOS step safely.';

  @override
  String get practiceMessagesSentLabel => 'MESSAGES SENT';

  @override
  String get practiceMessagesSentVal => '0 messages sent';

  @override
  String get practiceCallsPlacedLabel => 'EMERGENCY / HOTLINE CALLS';

  @override
  String get practiceCallsPlacedVal => '0 calls placed';

  @override
  String get practiceRememberTitle => 'Remember for Real Emergencies';

  @override
  String get practiceRememberBody =>
      'Practice Mode does not contact emergency services or trusted contacts. In real SOS mode, you must confirm consent and press Send in your messaging app. If in immediate danger, dial 112 directly.';

  @override
  String get practiceRestartBtn => 'Restart Practice';

  @override
  String get practiceCancelledTitle => 'Practice Cancelled';

  @override
  String get practiceNoActionBadge => 'NO ACTION TAKEN';

  @override
  String get practiceCancelledBody =>
      'You exited the simulation early. Real GPS, backend SOS APIs, trusted contacts, SMS, and phone dialers were not accessed.';

  @override
  String get practiceResultLabel => 'PRACTICE RESULT';

  @override
  String get practiceCancelledResultVal => '0 messages sent • 0 calls placed';

  @override
  String get guideScreenTitle => 'Interactive User Guide';

  @override
  String get guideAllTopicsTitle => 'All Guide Topics';

  @override
  String get guideAllTopicsSub => 'Jump to any SafeRoute feature explanation';

  @override
  String get guideNoTopicsMsg => 'No guide topics available.';

  @override
  String get guideActivePill => 'ACTIVE';

  @override
  String guideStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String guidePercentComplete(int percent) {
    return '$percent% Complete';
  }

  @override
  String guideTopicOf(int step, int total) {
    return 'Topic $step of $total';
  }

  @override
  String get guideHowItWorksTitle => 'How It Works';

  @override
  String get guideHowItWorksSub => 'Follow these simple steps inside the app';

  @override
  String get guideRehearseTitle => 'Rehearse Safely First';

  @override
  String get guideRehearseBadge => 'PRACTICE MODE';

  @override
  String get guideRehearseDesc =>
      'Try every SOS step with sample contacts and sample GPS coordinates. Practice Mode never contacts emergency services or opens SMS.';

  @override
  String get guideTryPracticeBtn => 'Try SOS Practice Mode';

  @override
  String get guideHomeShort => 'Home';

  @override
  String get guideHomeBadge => 'OVERVIEW';

  @override
  String get guideHomeSummary =>
      'The Home tab gives you a calm overview without clutter. From here you can jump directly to destination search, open Nearby Help, check community reports, inspect server connectivity, or reach Emergency SOS.';

  @override
  String get guideHomeStep1 =>
      'Check the top-right status pill (\"API Connected\" or \"API Offline\") — tap it anytime to re-check backend connectivity.';

  @override
  String get guideHomeStep2 =>
      'Tap \"Search safe destination...\" to jump straight to the Map tab and plan a walk.';

  @override
  String get guideHomeStep3 =>
      'Use the 4 feature cards (\"Safe Routes\", \"SOS Handoff\", \"Safety Reports\", \"Nearby Help\") as one-tap shortcuts.';

  @override
  String get guideHomeStep4 =>
      'Tap the settings gear icon at the top right to view safety preferences and connectivity diagnostics.';

  @override
  String get guideHomeHi1Label => 'Status Pill';

  @override
  String get guideHomeHi1Val => 'Live API Check';

  @override
  String get guideHomeHi2Label => 'Shortcuts';

  @override
  String get guideHomeHi2Val => '4 Core Tools';

  @override
  String get guideHomeNoticeTitle => 'About Sample & Demo Information';

  @override
  String get guideHomeNoticeMsg =>
      'Sign-in accounts and profile details use Local Demo Mode on your device. Home overview cards labeled SAMPLE / MODEL INFO explain capabilities rather than showing live crime or street-sensor streams.';

  @override
  String get guideMapShort => 'Map & GPS';

  @override
  String get guideMapBadge => 'ON-DEMAND GPS';

  @override
  String get guideMapSummary =>
      'SafeRoute displays interactive OpenStreetMap street maps centered around your current position. GPS is requested only when needed for navigation, reporting, or SOS — never tracked secretly in the background.';

  @override
  String get guideMapStep1 =>
      'Allow location permission when prompted so SafeRoute can center the map on your position.';

  @override
  String get guideMapStep2 =>
      'Look at the bottom status card to confirm \"ACQUIRED\" coordinates and accuracy in meters.';

  @override
  String get guideMapStep3 =>
      'Use the floating \"+\" and \"-\" buttons on the right to zoom, or tap the target button to recenter on yourself.';

  @override
  String get guideMapStep4 =>
      'Tap the top-right location icon anytime if you walked to a new spot and want a fresh GPS reading.';

  @override
  String get guideMapHi1Label => 'Map Tiles';

  @override
  String get guideMapHi1Val => 'OpenStreetMap';

  @override
  String get guideMapHi2Label => 'Privacy';

  @override
  String get guideMapHi2Val => 'No Background Track';

  @override
  String get guideMapNoticeTitle => 'Map & GPS Availability';

  @override
  String get guideMapNoticeMsg =>
      'Map tiles and addresses rely on public OpenStreetMap services and active device GPS permissions. Indoors or on emulators without a mock location fix, GPS may stay pending until granted or set.';

  @override
  String get guideSearchShort => 'Search';

  @override
  String get guideSearchBadge => 'NOMINATIM SEARCH';

  @override
  String get guideSearchSummary =>
      'Type any nearby destination in the white search bar at the top of the Map screen. Matching places from OpenStreetMap Nominatim appear automatically after a short pause so you can pick the exact spot.';

  @override
  String get guideSearchStep1 =>
      'Tap the \"Search destination...\" bar at the top of the Map screen and type a landmark, road, or station name.';

  @override
  String get guideSearchStep2 =>
      'Wait briefly (under a second) for Nominatim suggestions to load below the bar.';

  @override
  String get guideSearchStep3 =>
      'Tap the matching place in the list to place a red destination flag on the map.';

  @override
  String get guideSearchStep4 =>
      'Tap the clear (\"X\") icon inside the search bar or \"Clear\" on the bottom card anytime to start over.';

  @override
  String get guideSearchHi1Label => 'Geocoding';

  @override
  String get guideSearchHi1Val => 'OSM Nominatim';

  @override
  String get guideSearchHi2Label => 'Selection';

  @override
  String get guideSearchHi2Val => 'One-Tap Pin';

  @override
  String get guideSearchNoticeTitle => 'Public Search Rate Limits';

  @override
  String get guideSearchNoticeMsg =>
      'Public OpenStreetMap Nominatim servers limit rapid requests. If a search fails or returns no matches, wait a few seconds or try a clearer street or landmark name.';

  @override
  String get guideRoutesShort => 'Routes';

  @override
  String get guideRoutesBadge => 'OSRM ROUTING';

  @override
  String get guideRoutesSummary =>
      'As soon as you choose a destination with GPS active, SafeRoute requests pedestrian walking routes from OpenStreetMap OSRM and calculates walking distance and estimated walk duration.';

  @override
  String get guideRoutesStep1 =>
      'Ensure your live GPS status shows ACQUIRED before or right after selecting a destination.';

  @override
  String get guideRoutesStep2 =>
      'SafeRoute automatically fetches up to two practical walking routes and draws them on the map.';

  @override
  String get guideRoutesStep3 =>
      'Check the Distance and Walk Time metric tiles for the currently selected route.';

  @override
  String get guideRoutesStep4 =>
      'Tap \"Fit Map\" to zoom out smoothly and see your entire walking path from start to finish.';

  @override
  String get guideRoutesHi1Label => 'Path Engine';

  @override
  String get guideRoutesHi1Val => 'OSRM Pedestrian';

  @override
  String get guideRoutesHi2Label => 'Metrics';

  @override
  String get guideRoutesHi2Val => 'km & Walk Mins';

  @override
  String get guideRoutesNoticeTitle => 'Routing Data Disclosure';

  @override
  String get guideRoutesNoticeMsg =>
      'Walking directions come from OpenStreetMap road and footpath data. Temporary construction, closed gates, or local obstructions may not appear on the map — always follow real-world sidewalks and signals.';

  @override
  String get guideSafetyScoresShort => 'Safety Score';

  @override
  String get guideSafetyScoresBadge => 'ADVISORY ESTIMATE';

  @override
  String get guideSafetyScoresSummary =>
      'When multiple walking routes exist, SafeRoute compares them side by side so you do not have to guess blindly. Each route gets a transparent rule-based score from 0 to 100 and highlights why the recommended route scored higher.';

  @override
  String get guideSafetyScoresStep1 =>
      'Scroll horizontally across Route 1 (\"SAFEST\") and Route 2 (\"ALT\") cards to compare scores, distances, and walk times.';

  @override
  String get guideSafetyScoresStep2 =>
      'Tap any route card to highlight its path on the map and update the recommendation banner and score index.';

  @override
  String get guideSafetyScoresStep3 =>
      'Tap \"Factors\" inside the Safety Index card to inspect all 5 weighted factor scores (Street Lighting, Community Reports, Road Type, Nearby Help, and Data Coverage).';

  @override
  String get guideSafetyScoresStep4 =>
      'Review the contextual safety tips listed below the factor bars for your chosen path.';

  @override
  String get guideSafetyScoresHi1Label => 'Scale';

  @override
  String get guideSafetyScoresHi1Val => '0 – 100 Score';

  @override
  String get guideSafetyScoresHi2Label => 'Breakdown';

  @override
  String get guideSafetyScoresHi2Val => '5 Factors';

  @override
  String get guideSafetyScoresNoticeTitle =>
      'Important Safety Score Limitations';

  @override
  String get guideSafetyScoresNoticeMsg =>
      'Safety scores are informational rule-based estimates derived from map attributes, time of day, and unverified/demo hazard notices. They do NOT monitor live CCTV or real-time crime and never guarantee personal safety.';

  @override
  String get guideReportsShort => 'Reports';

  @override
  String get guideReportsBadge => 'UNVERIFIED DATA';

  @override
  String get guideReportsSummary =>
      'Travelers can view nearby hazard pins (like broken streetlights or dark stretches) and anonymously flag new concerns at their current GPS location to inform others nearby.';

  @override
  String get guideReportsStep1 =>
      'Tap the \"Reports\" filter chip on the Map or tap any colored hazard marker on the map to read details.';

  @override
  String get guideReportsStep2 =>
      'To report an issue where you are standing, tap the amber \"Report\" button on the left side of the Map.';

  @override
  String get guideReportsStep3 =>
      'Wait for your GPS coordinates to lock, choose a category (e.g., Broken Streetlight), optionally add a brief description without personal details, and tap \"Submit Report\".';

  @override
  String get guideReportsStep4 =>
      'Look out for \"Pending\", \"DEMO SAMPLE\", and \"Older (>48h)\" badges when reading any report.';

  @override
  String get guideReportsHi1Label => 'Identity';

  @override
  String get guideReportsHi1Val => 'Anonymous';

  @override
  String get guideReportsHi2Label => 'Freshness';

  @override
  String get guideReportsHi2Val => 'Stale >48h Flag';

  @override
  String get guideReportsNoticeTitle => 'Unverified & In-Memory Report Storage';

  @override
  String get guideReportsNoticeMsg =>
      'Community reports are user-submitted, NOT automatically verified, and NOT sent to police. Sample reports labeled DEMO SAMPLE exist for demonstration, and backend report storage resets when the server restarts.';

  @override
  String get guideNearbyHelpShort => 'Help Points';

  @override
  String get guideNearbyHelpBadge => 'LIVE OSM DATA';

  @override
  String get guideNearbyHelpSummary =>
      'Use Help Points to locate documented police stations and hospitals near your GPS location from OpenStreetMap, filter by category, preview distance, and hand off to your maps app for turn-by-turn directions.';

  @override
  String get guideNearbyHelpStep1 =>
      'Tap \"Help Points\" on the Map (or choose the \"Police\" or \"Hospitals\" filter chips at the top).';

  @override
  String get guideNearbyHelpStep2 =>
      'Wait a few seconds for genuine nearby OpenStreetMap Overpass/Nominatim locations to load.';

  @override
  String get guideNearbyHelpStep3 =>
      'Switch cleanly between \"All\", \"Police\", and \"Hospitals\" inside the sheet without closing it.';

  @override
  String get guideNearbyHelpStep4 =>
      'Tap any listing to focus it on the map, or tap \"Open Directions\" to open Google Maps or your browser.';

  @override
  String get guideNearbyHelpHi1Label => 'Categories';

  @override
  String get guideNearbyHelpHi1Val => 'Police & Clinics';

  @override
  String get guideNearbyHelpHi2Label => 'Navigation';

  @override
  String get guideNearbyHelpHi2Val => 'Maps Handoff';

  @override
  String get guideNearbyHelpNoticeTitle =>
      'Availability Not Verified in Real Time';

  @override
  String get guideNearbyHelpNoticeMsg =>
      'Help Point names, addresses, and hours come from OpenStreetMap contributors. SafeRoute cannot confirm whether a clinic or police post is currently open, staffed, or accepting walk-ins.';

  @override
  String get guideProfileShort => 'Contacts';

  @override
  String get guideProfileBadge => 'SAVED ON DEVICE';

  @override
  String get guideProfileSummary =>
      'Your Profile screen holds your trusted emergency contact list. Choosing who is checked determines whose phone numbers are prefilled if you activate Emergency SOS.';

  @override
  String get guideProfileStep1 =>
      'Open the Profile tab at the bottom right to inspect your Demo Profile card and contact list.';

  @override
  String get guideProfileStep2 =>
      'Use the checkbox beside each contact to include or exclude them from SOS alert preparation.';

  @override
  String get guideProfileStep3 =>
      'Tap \"Add Contact\" to save a family member, friend, or guardian with their name, phone, and relation.';

  @override
  String get guideProfileStep4 =>
      'Keep at least 1 trusted contact checked — Emergency SOS will ask you to select someone before activating.';

  @override
  String get guideProfileHi1Label => 'Selection';

  @override
  String get guideProfileHi1Val => 'Check for SOS';

  @override
  String get guideProfileHi2Label => 'Storage';

  @override
  String get guideProfileHi2Val => 'Local Device';

  @override
  String get guideProfileNoticeTitle => 'Demo Profile Disclosure';

  @override
  String get guideProfileNoticeMsg =>
      'Sample identity details (\"Ananya Sharma\" / \"DEMO PROFILE\") are stored locally for demonstration without cloud account sync. Always verify real phone numbers when testing with people you trust.';

  @override
  String get guideSosShort => 'Emergency SOS';

  @override
  String get guideSosBadge => 'MANUAL SEND';

  @override
  String get guideSosSummary =>
      'SafeRoute is built so you are always in control. Tapping SOS gathers one-time GPS and opens a confirmation dialog where you explicitly decide whether to attach coordinates and share a prepared message.';

  @override
  String get guideSosStep1 =>
      'In the SOS tab, tap the large red \"SOS — TAP FOR HELP\" button (at least 1 trusted contact must be selected).';

  @override
  String get guideSosStep2 =>
      'Review the \"Confirm Emergency SOS\" dialog: check the GPS link, add an optional note, and tick the required explicit consent box.';

  @override
  String get guideSosStep3 =>
      'Tap \"Confirm & Prepare Alert\" to generate your formatted emergency message and backend demo record.';

  @override
  String get guideSosStep4 =>
      'Tap \"Open Device SMS\" to open your messaging app pre-filled — review the message and press Send yourself, or tap 112 / 1091 / 108 to confirm opening your phone dialer.';

  @override
  String get guideSosHi1Label => 'Safety Gate';

  @override
  String get guideSosHi1Val => 'Explicit Consent';

  @override
  String get guideSosHi2Label => 'SMS Delivery';

  @override
  String get guideSosHi2Val => 'You Press Send';

  @override
  String get guideSosNoticeTitle =>
      'Critical SOS Disclosure (No Automatic Dispatch)';

  @override
  String get guideSosNoticeMsg =>
      'SafeRoute prepares an SMS handoff and opens your device messaging app — YOU must press Send inside your SMS app for messages to leave your phone. Police or 112 are never contacted automatically; dial 112 directly in immediate danger.';

  @override
  String get mapFilterSafeRoutes => 'Safe Routes';

  @override
  String get mapFilterWellLit => 'Well-Lit';

  @override
  String get mapSearchingOsm => 'Searching OpenStreetMap Nominatim...';

  @override
  String get mapAvailableRouteOptions => 'AVAILABLE ROUTE OPTIONS';

  @override
  String mapOptionsFound(int count) {
    return '$count options found';
  }

  @override
  String get mapFromLiveGps => 'From Live GPS';

  @override
  String get mapLiveGpsActive => 'Live GPS Location Active';

  @override
  String get mapGpsPositionPending => 'GPS Position Pending';

  @override
  String get mapDetectGpsHint =>
      'Type a destination above to search or tap recenter to detect GPS.';

  @override
  String get mapLocationAccessRequired => 'Location Access Required';

  @override
  String mapOsmHoursLabel(String hours) {
    return 'OSM Hours: $hours';
  }

  @override
  String get verifyEmailTitle => 'Verify Your Email';

  @override
  String get verifyEmailHeading => 'Enter Verification Code';

  @override
  String verifyEmailSubtitle(String email) {
    return 'Enter the 6-digit verification code sent to $email';
  }

  @override
  String get verifyEmailCodeLabel => '6-Digit Verification Code';

  @override
  String get verifyEmailCodeError => 'Please enter the 6-digit numeric code';

  @override
  String get verifyEmailSubmitBtn => 'Verify & Continue';

  @override
  String get verifyEmailResendBtn => 'Resend Code';

  @override
  String verifyEmailResendCooldown(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get verifyEmailSuccessMsg => 'Email verified! Signing you in...';

  @override
  String get loginVerifyAccountAction => 'Verify Email';

  @override
  String get forgotPasswordTitle => 'Reset Password';

  @override
  String get forgotPasswordHeading => 'Forgot Your Password?';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your account email to receive a 6-digit password reset code.';

  @override
  String get forgotPasswordSendBtn => 'Send Reset Code';

  @override
  String get forgotPasswordCodeSentMsg =>
      'If an account exists for this email, a password reset code has been sent.';

  @override
  String get forgotPasswordResetHeading => 'Set New Password';

  @override
  String forgotPasswordResetSubtitle(String email) {
    return 'Enter the 6-digit code sent to $email and choose a new password.';
  }

  @override
  String get forgotPasswordCodeLabel => '6-Digit Reset Code';

  @override
  String get forgotPasswordNewPasswordLabel => 'New Password';

  @override
  String get forgotPasswordConfirmPasswordLabel => 'Confirm New Password';

  @override
  String get forgotPasswordPasswordLengthError =>
      'Password must be at least 8 characters';

  @override
  String get forgotPasswordPasswordMismatchError => 'Passwords do not match';

  @override
  String get forgotPasswordResetBtn => 'Reset Password';

  @override
  String get forgotPasswordResetSuccessMsg =>
      'Password reset successfully. Please sign in with your new password.';

  @override
  String get forgotPasswordChangeEmailBtn => 'Use a different email';
}
