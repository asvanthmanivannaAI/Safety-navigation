// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'SafeRoute';

  @override
  String get languageAndRegionTitle => 'மொழி மற்றும் பகுதி';

  @override
  String get languageSectionSubtitle =>
      'நீங்கள் விரும்பும் செயலி மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get appLanguageLabel => 'செயலி மொழி';

  @override
  String get chooseLanguageTitle => 'செயலி மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get chooseLanguageSubtitle =>
      'SafeRoute மற்றும் AI வழிகாட்டுதலில் உடனடியாகப் பொருந்தும்';

  @override
  String get languageDefaultLabel => 'இயல்புநிலை';

  @override
  String get languageActiveBadge => 'செயலில்';

  @override
  String languageChangedBanner(String languageName) {
    return 'செயலி மொழி $languageName ஆக மாற்றப்பட்டது';
  }

  @override
  String get languageChangeButtonTooltip => 'செயலி மொழியை மாற்றவும்';

  @override
  String get closeButton => 'மூடு';

  @override
  String get commonCancel => 'ரத்து செய்';

  @override
  String get commonSettings => 'அமைப்புகள்';

  @override
  String get commonShowPassword => 'கடவுச்சொல்லைக் காட்டு';

  @override
  String get commonHidePassword => 'கடவுச்சொல்லை மறை';

  @override
  String get welcomePill => 'பெண்கள் பாதுகாப்பு வழிகாட்டி';

  @override
  String get welcomeHeroSubtitle =>
      'AI-ஆதரவு பெண்கள் பாதுகாப்பு மற்றும் அவசர வழிசெலுத்தல்';

  @override
  String get welcomeTagline =>
      '\"நம்பிக்கையுடன் நடந்திடுங்கள். அவசர நேரத்தில் உதவியை நாடுங்கள்.\"';

  @override
  String get welcomeFeature1Title => 'பாதுகாப்பு மதிப்பீடு';

  @override
  String get welcomeFeature1Desc =>
      'மாற்று நடைப்பாதைகளில் தெருவிளக்கு, சாலைத் தன்மை மற்றும் சமூக ஆபத்து அறிவிப்புகளை மதிப்பிடுகிறது.';

  @override
  String get welcomeFeature2Title => 'ஒப்புதலுடன் அவசர SOS';

  @override
  String get welcomeFeature2Desc =>
      'உங்கள் நம்பகமான தொடர்புகளுக்குப் பகிர்வதற்கு முன் தெளிவான ஒப்புதலுடன் GPS இணைக்கப்பட்ட எச்சரிக்கையைத் தயாரிக்கிறது.';

  @override
  String get welcomeFeature3Title => 'அருகிலுள்ள உதவி மையங்கள் (OSM)';

  @override
  String get welcomeFeature3Desc =>
      'OpenStreetMap வழியாக அருகிலுள்ள காவல் நிலையங்கள் மற்றும் மருத்துவமனைகளையும் நடைவழித் திசைகளையும் கண்டறிகிறது.';

  @override
  String get welcomeGetStarted => 'தொடங்கவும்';

  @override
  String get welcomeAlreadyAccount => 'ஏற்கனவே கணக்கு உள்ளது';

  @override
  String get welcomeExploreGuest => 'விருந்தினராகப் பார்க்கவும் →';

  @override
  String get loginTitle => 'உள்நுழையவும்';

  @override
  String get loginDemoBadge => 'டெமோ உள்நுழைவு';

  @override
  String get loginHeading => 'மீண்டும் வரவேற்கிறோம்';

  @override
  String get loginSubtitle =>
      'உங்கள் நம்பகமான தொடர்புகள் மற்றும் பாதுகாப்பான பாதைகளை அணுக உள்நுழையவும்.';

  @override
  String get loginDemoNoticeTitle => 'உள்ளூர் டெமோ சரிபார்ப்பு';

  @override
  String get loginDemoNoticeMessage =>
      'முன்பே நிரப்பப்பட்ட மாதிரி விவரங்கள் முன்னோட்டத்திற்காக உங்கள் சாதனத்திலேயே சரிபார்க்கப்படுகின்றன. எந்தக் கணக்குத் தரவுத்தளமும் இணைக்கப்படவில்லை.';

  @override
  String get loginEmailLabel => 'மின்னஞ்சல் முகவரி';

  @override
  String get loginEmailEmptyError => 'உங்கள் மின்னஞ்சலை உள்ளிடவும்';

  @override
  String get loginEmailInvalidError => 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்';

  @override
  String get loginPasswordLabel => 'கடவுச்சொல்';

  @override
  String get loginPasswordLengthError =>
      'கடவுச்சொல் குறைந்தது 6 எழுத்துகள் இருக்க வேண்டும்';

  @override
  String get loginForgotPassword => 'கடவுச்சொல்லை மறந்துவிட்டீர்களா?';

  @override
  String get loginForgotPasswordDemoMsg =>
      'டெமோ முறை: கடவுச்சொல் மீட்டமைப்பு உள்ளூரில் மட்டுமே காட்டப்படுகிறது; மின்னஞ்சல் எதுவும் அனுப்பப்படாது.';

  @override
  String get loginNoAccountPrompt => 'கணக்கு இல்லையா?';

  @override
  String get loginSignUpAction => 'பதிவு செய்';

  @override
  String get registerTitle => 'கணக்கை உருவாக்கவும்';

  @override
  String get registerDemoBadge => 'டெமோ பதிவு';

  @override
  String get registerHeading => 'SafeRoute-இல் இணையுங்கள்';

  @override
  String get registerSubtitle =>
      'உங்கள் பாதுகாப்பு சுயவிவரத்தையும் அவசரத் தொடர்புகளையும் அமைக்கவும்.';

  @override
  String get registerDemoNoticeTitle => 'உள்ளூர் டெமோ முறை';

  @override
  String get registerDemoNoticeMessage =>
      'SafeRoute முன்னோட்டத்திற்காக பதிவு விவரங்கள் உங்கள் சாதனத்திலேயே சரிபார்க்கப்படுகின்றன. தொலைநிலை சேவையகத்திற்குப் பதிவேற்றப்படுவதில்லை.';

  @override
  String get registerFullNameLabel => 'முழுப் பெயர்';

  @override
  String get registerFullNameHint => 'எ.கா. அனன்யா சர்மா';

  @override
  String get registerFullNameError => 'உங்கள் பெயரை உள்ளிடவும்';

  @override
  String get registerEmailHint => 'ananya@example.com';

  @override
  String get registerEmailError => 'சரியான மின்னஞ்சலை உள்ளிடவும்';

  @override
  String get registerPhoneLabel => 'கைபேசி எண்';

  @override
  String get registerPhoneHint => '+91 98765 43210';

  @override
  String get registerPhoneError => 'சரியான கைபேசி எண்ணை உள்ளிடவும்';

  @override
  String get registerTermsAgree =>
      'சேவை விதிமுறைகள் மற்றும் தனியுரிமைக் கொள்கையை ஏற்கிறேன்';

  @override
  String get registerTermsRequiredMsg => 'தொடர சேவை விதிமுறைகளை ஏற்கவும்.';

  @override
  String get registerSubmitButton => 'பாதுகாப்புக் கணக்கை உருவாக்கு';

  @override
  String get registerHaveAccountPrompt => 'ஏற்கனவே கணக்கு உள்ளதா?';

  @override
  String get homeGuideTooltip => 'ஊடாடும் பயனர் வழிகாட்டி';

  @override
  String get homeAlertsTooltip => 'பாதுகாப்பு எச்சரிக்கைகள்';

  @override
  String get homeNoActiveAlertsMsg =>
      'உங்கள் அருகிலுள்ள பகுதியில் செயலில் உள்ள பாதுகாப்பு எச்சரிக்கைகள் இல்லை.';

  @override
  String get homeAiFabTooltip => 'பாதுகாப்பு AI உதவியாளரைத் திறக்கவும்';

  @override
  String get homeAiFabLabel => 'பாதுகாப்பு AI';

  @override
  String get homeGreeting => 'வணக்கம், அனன்யா 👋';

  @override
  String get homeGreetingSubtitle =>
      'இன்று நீங்கள் எங்கே பாதுகாப்பாக நடக்க விரும்புகிறீர்கள்?';

  @override
  String get homeApiChecking => 'இணைக்கிறது...';

  @override
  String get homeApiConnected => 'இணைக்கப்பட்டது';

  @override
  String get homeApiOffline => 'ஆஃப்லைன்';

  @override
  String get homeSosTitle => 'அவசர SOS';

  @override
  String get homeSosSubtitle =>
      'நம்பகமான தொடர்புகளுக்கு ஒப்புதலுடன் கூடிய எச்சரிக்கை & GPS இணைப்பைத் தயாரிக்கவும்';

  @override
  String get homeSearchTitle => 'பாதுகாப்பான இடத்தைத் தேடவும்...';

  @override
  String get homeSearchSubtitle =>
      'நடைபாதைகள் மற்றும் பாதுகாப்பு மதிப்பீடுகளை ஒப்பிடுங்கள்';

  @override
  String get homeOverviewTitle => 'பாதுகாப்புச் சூழல் கண்ணோட்டம்';

  @override
  String get homeOverviewBadge => 'பாதுகாப்பு சுருக்கம்';

  @override
  String get homeOverviewDesc =>
      'பாதைக்கான மதிப்பீடுகளைக் கணக்கிடவும் நேரடி OpenStreetMap உதவி மையங்களைக் காணவும் வரைபடத்தைத் திறக்கவும்.';

  @override
  String get homeMetricLightingLabel => 'தெருவிளக்கு';

  @override
  String get homeMetricLightingValue => 'விதி மாதிரி';

  @override
  String get homeMetricHelpLabel => 'உதவி மையங்கள்';

  @override
  String get homeMetricHelpValue => 'நேரடி OSM';

  @override
  String get homeMetricReportsLabel => 'அறிக்கைகள்';

  @override
  String get homeMetricReportsValue => 'சரிபார்க்கப்படாதது';

  @override
  String get homeFeaturesTitle => 'பாதுகாப்பு வழிசெலுத்தல் அம்சங்கள்';

  @override
  String get homeFeaturesSubtitle => 'SafeRoute கருவிகளுக்கான விரைவு அணுகல்';

  @override
  String get homeFeatureRoutesTitle => 'பாதுகாப்பான பாதைகள்';

  @override
  String get homeFeatureRoutesSub => 'நடைப்பாதைகளை ஒப்பிடு';

  @override
  String get homeFeatureSosTitle => 'SOS உதவி';

  @override
  String get homeFeatureSosSub => 'ஒப்புதல்-முதல் எச்சரிக்கை';

  @override
  String get homeFeatureReportsTitle => 'பாதுகாப்புப் புகார்கள்';

  @override
  String get homeFeatureReportsSub => 'ஆபத்துகளைப் பார்க்கவும் பதியவும்';

  @override
  String get homeFeatureHelpTitle => 'அருகிலுள்ள உதவி';

  @override
  String get homeFeatureHelpSub => 'காவல் & மருத்துவமனை (OSM)';

  @override
  String get homeGuideCardTitle => 'ஊடாடும் பயனர் வழிகாட்டி';

  @override
  String get homeGuideCardBadge => '9 படிகள்';

  @override
  String get homeGuideCardSub =>
      'பாதுகாப்பான பாதைகள், புகார்கள் & SOS முறையைப் படிப்படியாகக் கற்கவும்';

  @override
  String get homeTipTitle => 'பாதுகாப்புத் துணை குறிப்பு';

  @override
  String get homeTipMessage =>
      'இருட்டிய பிறகு நடக்கும்போது விளக்குகள் உள்ள, கடைகள் திறந்திருக்கும் முக்கிய சாலைகளைத் தேர்ந்தெடுக்கவும். பாதுகாப்பு மதிப்பெண்கள் வழிகாட்டி மதிப்பீடுகள் மட்டுமே; அவை தனிப்பட்ட பாதுகாப்பிற்கு உத்தரவாதம் அளிக்காது.';

  @override
  String get profileTitle => 'பயனர் & பாதுகாப்பு சுயவிவரம்';

  @override
  String get profileDemoBadge => 'டெமோ சுயவிவரம்';

  @override
  String get profileDemoIdentityNote =>
      'மாதிரி அடையாள விவரங்கள் சாதனத்திலேயே சேமிக்கப்பட்டுள்ளன (கிளவுட் ஒத்திசைவு இல்லை).';

  @override
  String get profileTrustedContactsTitle => 'நம்பகமான அவசரத் தொடர்புகள்';

  @override
  String profileContactsSelectedCount(int selectedCount, int totalCount) {
    return 'SOS எச்சரிக்கைக்கு $totalCount-இல் $selectedCount தேர்ந்தெடுக்கப்பட்டது (சாதனத்தில் சேமிக்கப்பட்டது)';
  }

  @override
  String get profileAddContact => 'தொடர்பு சேர்';

  @override
  String get profileNoContacts =>
      'நம்பகமான தொடர்புகள் இன்னும் சேர்க்கப்படவில்லை.';

  @override
  String get profileAddContactPrompt =>
      'SOS எச்சரிக்கைகளை விரைவாகத் தயாரிக்க குறைந்தது ஒரு நம்பகமான தொடர்பையாவது சேர்க்கவும்.';

  @override
  String get profileAddFirstContact => 'முதல் தொடர்பைச் சேர்';

  @override
  String get profileRemoveContactTooltip => 'தொடர்பை நீக்கு';

  @override
  String get profileSettingsSectionTitle => 'செயலி அமைப்புகள் & கண்டறிதல்';

  @override
  String get profileSettingsCardTitle => 'அமைப்புகள், விருப்பங்கள் & சோதனைகள்';

  @override
  String get profileSettingsCardSub =>
      'மொழி, பாதுகாப்பு விருப்பங்கள், சேவையக நிலை & செயற்கைக்கோள் வரைபடம்';

  @override
  String get profileLogout => 'வெளியேறு';

  @override
  String get contactDialogTitle => 'நம்பகமான தொடர்பைச் சேர்';

  @override
  String get contactDialogNameLabel => 'தொடர்பு பெயர்';

  @override
  String get contactDialogNameHint => 'எ.கா. சகோதரி';

  @override
  String get contactDialogPhoneLabel => 'தொலைபேசி எண்';

  @override
  String get contactDialogRelationLabel => 'உறவுமுறை';

  @override
  String get contactDialogRelationHint => 'பெற்றோர் / நண்பர் / சகோதரி';

  @override
  String get contactDialogSave => 'தொடர்பைச் சேமி';

  @override
  String get settingsSafetySectionTitle =>
      'பாதுகாப்பு வழிசெலுத்தல் விருப்பங்கள்';

  @override
  String get settingsSafetySectionSub =>
      'பாதுகாப்பு விருப்பங்கள் எவ்வாறு காட்டப்படுகின்றன என்பதை அமைக்கவும்';

  @override
  String get settingsAvoidDarkTitle =>
      'விளக்குகள் உள்ள முக்கிய தெருக்களுக்கு முன்னுரிமை';

  @override
  String get settingsAvoidDarkSub =>
      'UI முன்னோட்ட விருப்பம் மட்டுமே (மதிப்பெண் எடைகள் மாறாது)';

  @override
  String get settingsRequireConsentTitle =>
      'இருப்பிடம் பகிரும் முன் ஒப்புதல் தேவை';

  @override
  String get settingsRequireConsentSub =>
      'SOS எப்போதும் தெளிவான ஒப்புதல் தேர்வுப் பெட்டியைக் கேட்கும்';

  @override
  String get settingsShakeTitle => 'குலுக்கி SOS திறக்கும் விருப்பம்';

  @override
  String get settingsShakeSub =>
      'முன்னோட்ட நிலைமாற்றி மட்டுமே — வன்பொருள் குலுக்கல் கண்டறிதல் செயலில் இல்லை';

  @override
  String get settingsScopeTitle => 'விருப்ப வரம்பு அறிவிப்பு';

  @override
  String get settingsScopeMessage =>
      'இங்கிருக்கும் விருப்பங்கள் இந்த அமர்வுக்கு மட்டுமே சேமிக்கப்படும். அவசர SOS எந்த இருப்பிட இணைப்பையும் தயாரிப்பதற்கு முன் எப்போதும் உங்கள் ஒப்புதலைக் கேட்கும்.';

  @override
  String get settingsBackendSectionTitle => 'சேவை நிலை';

  @override
  String get settingsBackendSectionSub =>
      'நேரடி பாதுகாப்பு மதிப்பெண், SOS மற்றும் புகார் ஒத்திசைவு';

  @override
  String get settingsApiStatusTitle => 'இணைப்பு நிலை';

  @override
  String get settingsStatusChecking => 'சரிபார்க்கிறது...';

  @override
  String get settingsStatusOnline => 'ஆன்லைன்';

  @override
  String get settingsStatusOffline => 'ஆஃப்லைன்';

  @override
  String settingsEndpointLabel(String url) {
    return 'முனையம்: $url';
  }

  @override
  String get settingsCheckingBtn => 'சரிபார்க்கிறது...';

  @override
  String get settingsTestConnectionBtn => 'இணைப்பைச் சோதி';

  @override
  String get settingsHelpSectionTitle => 'உதவி & பயிற்சி முறை';

  @override
  String get settingsHelpSectionSub =>
      'தொடக்க நிலை வழிகாட்டி மற்றும் பாதுகாப்பான SOS ஒத்திகை';

  @override
  String get settingsGuideRowTitle => 'பயனர் வழிகாட்டி & SOS பயிற்சி';

  @override
  String get settingsGuideRowSub =>
      'SOS பயிற்சியுடன் கூடிய 9-படி அம்ச வழிகாட்டி';

  @override
  String get settingsPracticeRowTitle => 'SOS பயிற்சி முறை';

  @override
  String get settingsPracticeRowSub =>
      'மாதிரித் தரவுடன் பாதுகாப்பான ஒத்திகை (SMS அனுப்பப்படாது)';

  @override
  String get settingsSimulationBadge => 'ஒத்திகை';

  @override
  String get settingsLabsSectionTitle => 'சோதனை ஆய்வகம்';

  @override
  String get settingsLabsSectionSub =>
      'முதன்மை வரைபடத்திலிருந்து தனிமைப்படுத்தப்பட்ட சோதனைப் பகுதி';

  @override
  String get settingsSatelliteTitle => 'செயற்கைக்கோள் வரைபடச் சோதனை (MapLibre)';

  @override
  String get settingsIsolatedBadge => 'தனி சோதனை';

  @override
  String get settingsSatelliteDesc =>
      'முதன்மை வரைபடத்திலிருந்து தனித்தனியாக OpenAerialMap, Esri மற்றும் OpenFreeMap சோதனைக் காட்சிகளைப் பரிசோதிக்கிறது.';

  @override
  String get settingsSatelliteBtn => 'செயற்கைக்கோள் வரைபடச் சோதனையைத் திற';

  @override
  String get settingsPrivacyTitle => 'தனியுரிமை & அவசர அறிவிப்பு';

  @override
  String get settingsPrivacyMessage =>
      'உங்கள் தெளிவான அனுமதியின்றி SafeRoute உங்கள் GPS இருப்பிடத்தைத் தொடர்ந்து கண்காணிக்கவோ அனுப்பவோ செய்யாது. உடனடி ஆபத்தில் எப்போதும் 112-ஐ நேரடியாக அழைக்கவும்.';

  @override
  String get aiScreenTitle => 'பாதுகாப்பு உதவியாளர்';

  @override
  String get aiClearChatTooltip => 'உரையாடலை அழி';

  @override
  String get aiConversationClearedMsg =>
      'இந்த அமர்வின் உரையாடல் அழிக்கப்பட்டது.';

  @override
  String get aiStatusCheckingPill => 'சரிபார்க்கிறது...';

  @override
  String get aiStatusLivePill => 'நேரடி AI';

  @override
  String get aiStatusOfflinePill => 'ஆஃப்லைன் வழிகாட்டி';

  @override
  String get aiOfflineNotLiveBadge => 'ஆஃப்லைன் வழிகாட்டுதல் — நேரடி AI அல்ல';

  @override
  String get aiSafetyBannerMessage =>
      'இது தகவல் வழிகாட்டுதல் மட்டுமே — தனிப்பட்ட பாதுகாப்பிற்கு உத்தரவாதம் அளிக்காது, காவல்துறையைத் தொடர்பு கொள்ளாது அல்லது SOS/SMS அனுப்பாது. ஆபத்தில் 112-ஐ அழைக்கவும்.';

  @override
  String get aiNearbyToggleTitle => 'அருகிலுள்ள உதவித் தேடல் (ஒப்புதலுடன்)';

  @override
  String get aiNearbyToggleOnSub =>
      'ஒப்புதல் அளிக்கப்பட்டது • OpenStreetMap உதவி மையங்களுக்கு மட்டுமே தோராய GPS பயன்படும்';

  @override
  String get aiNearbyToggleOffSub =>
      'இயல்புநிலையில் அணைந்துள்ளது • AI உடன் இருப்பிடம் பகிரப்படாது';

  @override
  String get aiConsentDialogTitle =>
      'அருகிலுள்ள உதவிக்காக இருப்பிடத்தைப் பகிரவா?';

  @override
  String get aiConsentDialogBody =>
      'நீங்கள் அனுமதித்தால் மட்டுமே, அருகிலுள்ள OpenStreetMap காவல் நிலையங்கள் மற்றும் மருத்துவமனைகளைக் கண்டறிய SafeRoute ஒருமுறை தோராய GPS-ஐப் படிக்கும்.\n\n• நீங்கள் இயக்கும் வரை அணைந்தே இருக்கும்.\n• துல்லியமான GPS, சுயவிவரம் அல்லது தொடர்பு எண்கள் Gemini-க்கு அனுப்பப்படாது.\n• மையங்களின் நேரடித் திறப்பு நேரத்தை SafeRoute உறுதிப்படுத்தாது.';

  @override
  String get aiConsentKeepOff => 'அணைத்தே வை';

  @override
  String get aiConsentAllow => 'தேட அனுமதி';

  @override
  String get aiGpsErrorFallback =>
      'GPS இருப்பிடத்தைப் பெற முடியவில்லை. இருப்பிடப் பகிர்வு அணைக்கப்பட்டுள்ளது.';

  @override
  String get aiEmptyQueryError =>
      'முதலில் ஒரு பாதுகாப்பு அல்லது SafeRoute கேள்வியை உள்ளிடவும்.';

  @override
  String get aiSendErrorFallback =>
      'கோரிக்கையை முடிக்க முடியவில்லை. மீண்டும் முயலவும் அல்லது ஆஃப்லைன் கேள்வியைக் கேட்கவும்.';

  @override
  String get aiWelcomeTitle =>
      'வணக்கம்! நான் உங்கள் SafeRoute பாதுகாப்பு உதவியாளர்';

  @override
  String get aiWelcomeSubChecking =>
      'நேரடி AI அல்லது ஆஃப்லைன் வழிகாட்டி செயலில் உள்ளதா எனச் சரிபார்க்கிறது...';

  @override
  String get aiWelcomeSubLive =>
      'நேரடி AI தயாராக உள்ளது (இணைப்பு இல்லாவிட்டால் தானாக ஆஃப்லைன் வழிகாட்டி உதவும்).';

  @override
  String get aiWelcomeSubOffline =>
      'ஆஃப்லைன் வழிகாட்டுதல் செயலில் உள்ளது — பதில்கள் முன்பே எழுதப்பட்ட SafeRoute உதவி ஆகும், நேரடி AI அல்ல.';

  @override
  String get aiWelcomeDesc =>
      'பாதை பாதுகாப்பு மதிப்பெண்கள், SOS பயன்பாடு, நடைபாதை பாதுகாப்புக் குறிப்புகள் அல்லது SafeRoute அம்சங்களைப் பற்றி எளிய தமிழில் கேளுங்கள். உரையாடல் இந்த அமர்வில் மட்டுமே நினைவகத்தில் இருக்கும்.';

  @override
  String get aiSuggestedTitle => 'பரிந்துரைக்கப்பட்ட கேள்விகள்';

  @override
  String get aiChipSafetyScore =>
      'என் பாதுகாப்பு மதிப்பெண் எப்படி செயல்படுகிறது?';

  @override
  String get aiChipSos => 'SOS-ஐ எவ்வாறு பயன்படுத்துவது?';

  @override
  String get aiChipNearbyHelp => 'அருகிலுள்ள உதவியை எவ்வாறு கண்டறிவது?';

  @override
  String get aiChipTips => 'சில பாதுகாப்புக் குறிப்புகளைக் கொடுங்கள்.';

  @override
  String get aiInputHint =>
      'பாதுகாப்புக் குறிப்புகள், பாதை அல்லது SOS பற்றி கேளுங்கள்...';

  @override
  String get aiSendBtn => 'அனுப்பு';

  @override
  String get aiVerifiedOsmTitle =>
      'சரிபார்க்கப்பட்ட OpenStreetMap அருகிலுள்ள உதவி மையங்கள்';

  @override
  String get aiTypingText =>
      'SafeRoute உதவியாளர் வழிகாட்டுதலைத் தயாரிக்கிறது...';

  @override
  String get offlineReasonNotConfigured =>
      '(நேரடி உதவியாளர் இப்போது கிடைக்கவில்லை; ஆஃப்லைன் வழிகாட்டல் காட்டப்படுகிறது.)';

  @override
  String get offlineReasonTimeout =>
      '(நேரடி AI பதில் தாமதமானது; ஆஃப்லைன் வழிகாட்டுதல் காட்டப்படுகிறது.)';

  @override
  String get offlineReasonRateLimited =>
      '(நேரடி AI பயன்பாட்டு வரம்பு எட்டப்பட்டது; ஆஃப்லைன் வழிகாட்டுதல் காட்டப்படுகிறது.)';

  @override
  String get offlineReasonAuthError =>
      '(சேவையகத்தில் நேரடி AI சான்றுகள் கிடைக்கவில்லை; ஆஃப்லைன் வழிகாட்டுதல் காட்டப்படுகிறது.)';

  @override
  String get offlineReasonBackendError =>
      '(நேரடி உதவியாளர் தற்காலிகமாக கிடைக்கவில்லை; ஆஃப்லைன் வழிகாட்டல் காட்டப்படுகிறது.)';

  @override
  String get offlineReasonNetwork =>
      '(இணைய இணைப்பு இல்லை; ஆஃப்லைன் வழிகாட்டல் காட்டப்படுகிறது.)';

  @override
  String get offlineReasonDefault =>
      '(நேரடி AI இப்போது கிடைக்கவில்லை; ஆஃப்லைன் வழிகாட்டுதல் காட்டப்படுகிறது.)';

  @override
  String get offlineNearbyRefusalBody =>
      'நேரடி OpenStreetMap தேடல் இப்போது கிடைக்காததால், ஆஃப்லைனில் அருகிலுள்ள காவல் நிலையங்கள், மருத்துவமனைகள், முகவரிகள் அல்லது திறந்திருக்கும் நேரங்களை என்னால் சரிபார்க்கவோ கற்பனையாகச் சொல்லவோ முடியாது.\n\nஆன்லைனில் உள்ளபோது SafeRoute அருகிலுள்ள உதவி எவ்வாறு செயல்படும்:\n• வரைபடத்தில் \"Help Points\" என்பதைத் தட்டவும் (அல்லது மேலே உள்ள \"Police\" / \"Hospitals\" வடிப்பான்களைத் தேர்ந்தெடுக்கவும்).\n• அருகிலுள்ள OpenStreetMap Overpass/Nominatim இடங்கள் ஏற்றப்படும் வரை சில வினாடிகள் காத்திருக்கவும்.\n• \"All\", \"Police\" மற்றும் \"Hospitals\" இடையே எளிதாக மாற்றவும்.\n• வரைபடத்தில் பார்க்க எந்த இடத்தையும் தட்டவும் அல்லது திசைகளுக்கு \"Open Directions\" என்பதைத் தட்டவும்.\n\nமுக்கிய அறிவிப்பு: பெயர்கள் மற்றும் முகவரிகள் OpenStreetMap பங்களிப்பாளர்களிடமிருந்து வருகின்றன; நிலையங்கள் இப்போது திறந்திருக்கின்றனவா என்பதை SafeRoute உறுதிப்படுத்தாது.\n\nஉடனடி உதவி தேவைப்பட்டால் 112 அவசர எண், 1091 பெண்கள் உதவி எண் அல்லது 108 ஆம்புலன்ஸை நேரடியாக அழைக்கவும்.';

  @override
  String get offlineSafetyScoresBody =>
      'SafeRoute பாதை பாதுகாப்பு மதிப்பெண்கள் எவ்வாறு கணக்கிடப்படுகின்றன (0–100 அளவுகோல்):\nஐந்து வெளிப்படையான விதி-அடிப்படை காரணிகளைப் பயன்படுத்தி SafeRoute பாதைகளை ஒப்பிடுகிறது (மொத்த எடை 100%):\n1. தெருவிளக்கு மற்றும் பார்வைத் தெளிவு — 25% (தெருவிளக்கு கவரேஜ் மற்றும் நேர அடிப்படையிலான வெளிச்ச மாதிரி)\n2. சமூகப் பாதுகாப்புப் புகார்கள் — 25% (அருகிலுள்ள சமீபத்திய பயனர் ஆபத்துப் புகார்கள்)\n3. சாலை மற்றும் பகுதித் தன்மைகள் — 20% (நடைபாதைகள் மற்றும் நகர்ப்புறச் செயல்பாடு)\n4. அருகிலுள்ள அவசரச் சேவைகள் — 20% (பதிவு செய்யப்பட்ட காவல் நிலையங்கள் & மருத்துவமனைகளின் அருகமை)\n5. தரவு கிடைக்கும் தன்மை & நம்பகத்தன்மை — 10% (வரைபடத் தரவு முழுமை)\n\nஅபாய நிலைகள்: குறைந்த அபாயம் >= 75 • நடுத்தர அபாயம் 50–74 • அதிக அபாயம் < 50.\n\nமாற்றுப் பாதைகளைப் பயன்படுத்துதல்:\n• மதிப்பெண்கள், தூரம் மற்றும் நடை நேரத்தை ஒப்பிட Route 1 (\"SAFEST\") மற்றும் Route 2 (\"ALT\") அட்டைகளைப் பார்க்கவும்.\n• பாதையை வரைபடத்தில் காண எந்தப் பாதை அட்டையையும் தட்டவும்.\n• 5 எடைக் காரணிகளையும் காண \"Factors\" என்பதைத் தட்டவும்.\n\nமுக்கிய வரம்பு: இவை தகவல் மதிப்பீடுகள் மட்டுமே; நேரடி சிசிடிவி அல்லது குற்றங்களைக் கண்காணிக்காது, பாதுகாப்பிற்கு உத்தரவாதம் அளிக்காது.';

  @override
  String get offlineSosBody =>
      'SafeRoute-இல் அவசர SOS எவ்வாறு செயல்படுகிறது:\n• SOS தாவலில் பெரிய சிவப்பு \"SOS — TAP FOR HELP\" பொத்தானைத் தட்டவும் (குறைந்தது 1 நம்பகமான தொடர்பு தேர்ந்தெடுக்கப்பட்டிருக்க வேண்டும்).\n• \"Confirm Emergency SOS\" உரையாடலில் GPS இணைப்பைச் சரிபார்த்து, விருப்பக் குறிப்பைச் சேர்த்து, கட்டாய ஒப்புதல் பெட்டியைத் தேர்ந்தெடுக்கவும்.\n• உங்கள் அவசரச் செய்தி மற்றும் டெமோ பதிவைத் தயாரிக்க \"Confirm & Prepare Alert\" என்பதைத் தட்டவும்.\n• உங்கள் செய்தி செயலியைத் திறக்க \"Open Device SMS\" என்பதைத் தட்டவும் — செய்தியைச் சரிபார்த்து நீங்களே Send பொத்தானை அழுத்த வேண்டும், அல்லது 112 / 1091 / 108 அழைக்கத் தட்டவும்.\n\nமுக்கிய உண்மை:\nSafeRoute SMS முன்னோட்டத்தை மட்டுமே தயாரிக்கிறது — செய்தி உங்கள் தொலைபேசியிலிருந்து செல்ல நீங்கள் தான் Send அழுத்த வேண்டும். காவல்துறைக்கோ 112-க்கோ தானாகத் தகவல் அனுப்பப்படாது.\n\nபாதுகாப்பாக ஒத்திகை பார்க்க வேண்டுமா? SOS -> \"Start Safe SOS Simulation\" (அல்லது அமைப்புகள் -> SOS பயிற்சி முறை) திறக்கவும்.';

  @override
  String get offlineWomensSafetyTipsBody =>
      'நடைபாதைப் பாதுகாப்புக்கான நடைமுறைக் குறிப்புகள்:\n1. விளக்குகள் நன்றாக உள்ள, கடைகள் திறந்திருக்கும் மற்றும் மக்கள் நடமாட்டம் உள்ள முக்கிய சாலைகளைத் தேர்ந்தெடுக்கவும்.\n2. உங்கள் திட்டமிட்ட பாதை மற்றும் சேரும் நேரத்தைக் குறைந்தது ஒரு நம்பகமான தொடர்பிடம் முன்பே தெரிவிக்கவும்.\n3. சுற்றுப்புறத்தைக் கவனிக்கவும் — தொலைபேசி பேட்டரியை சார்ஜ் வைத்திருங்கள், அமைதியான இடங்களில் ஹெட்போன் ஒலியைக் குறைத்துக்கொள்ளுங்கள்.\n4. யாராவது பின்தொடர்வது போல் உணர்ந்தால் திறந்திருக்கும் பொது இடத்திற்குள் (கடை, மருந்தகம், உணவகம்) சென்று நம்பகமான தொடர்பையோ 112 / 1091-ஐயோ நேரடியாக அழைக்கவும்.\n5. நடக்கத் தொடங்கும் முன் வரைபடத்தில் மாற்றுப் பாதைகளை ஒப்பிட்டு சுயவிவரத்தில் நம்பகமான தொடர்புகளைத் தேர்ந்தெடுத்து வையுங்கள்.\n\nநினைவூட்டல்: பாதுகாப்புக் குறிப்புகள் மற்றும் மதிப்பெண்கள் வழிகாட்டுதல் மட்டுமே; தனிப்பட்ட பாதுகாப்பிற்கு உத்தரவாதம் அளிக்காது.';

  @override
  String get offlineGuideOverviewIntro =>
      'SafeRoute ஊடாடும் பயனர் வழிகாட்டி 9 முக்கிய அம்சங்களை விளக்குகிறது:';

  @override
  String get offlineGuideOverviewPrompt =>
      'மேலே உள்ள எந்தத் தலைப்பைப் பற்றியும் கேளுங்கள் (எ.கா: \"5 பாதுகாப்பு காரணிகள்\", \"SOS எவ்வாறு செயல்படுகிறது\", \"சமூகப் புகார்கள்\", அல்லது \"இரவு நடை பாதுகாப்புக் குறிப்புகள்\").';

  @override
  String get offlineGeneralIntro =>
      'SafeRoute கேள்விகள், பாதுகாப்பு மதிப்பெண்கள், SOS படிகள் மற்றும் பாதுகாப்புக் குறிப்புகளில் ஆஃப்லைனில் உதவ முடியும்!';

  @override
  String get guideHomeTitle => 'முகப்புத் திரை (Home Dashboard)';

  @override
  String get guideHomeSubtitle =>
      'வழிசெலுத்தல் கருவிகள், API நிலை மற்றும் SOS அணுகலுக்கான தொடக்கப் புள்ளி.';

  @override
  String get guideHomeBody =>
      'முகப்புத் திரை\nமுகப்புத் தாவல் குழப்பமில்லாத எளிய தொடக்கக் காட்சியை வழங்குகிறது. இங்கிருந்து இலக்குத் தேடல், அருகிலுள்ள உதவி, சமூகப் புகார்கள், API இணைப்புச் சோதனை மற்றும் SOS ஆகியவற்றை உடனே திறக்கலாம்.\n\nபடிகள்:\n• மேல் வலது API நிலைப் பட்டையைப் பார்த்து சேவையக இணைப்பைச் சரிபார்க்கவும்.\n• வரைபடத்திற்குச் செல்ல \"Search safe destination...\" என்பதைத் தட்டவும்.\n• 4 குறுக்குவழி அட்டைகளை விரைவான அணுகலுக்குப் பயன்படுத்தவும்.\n• அமைப்புகள் ஐகானைத் தட்டி விருப்பங்களையும் கண்டறிதலையும் பார்க்கவும்.\n\nகுறிப்பு: உள்நுழைவு மற்றும் சுயவிவரத் தரவுகள் சாதனத்தில் டெமோ முறையில் மட்டுமே செயல்படுகின்றன.';

  @override
  String get guideMapTitle => 'வரைபடம் & தற்போதைய இருப்பிடம்';

  @override
  String get guideMapSubtitle =>
      'OpenStreetMap தெருக்களைப் பார்த்து தேவைப்படும்போது மட்டும் GPS-ஐப் பெறுங்கள்.';

  @override
  String get guideMapBody =>
      'வரைபடம் & தற்போதைய இருப்பிடம்\nSafeRoute உங்கள் தற்போதைய இருப்பிடத்தைச் சுற்றி OpenStreetMap வரைபடத்தைக் காட்டுகிறது. வழிசெலுத்தல், புகார் அல்லது SOS தேவைப்படும்போது மட்டுமே GPS கோரப்படும் — பின்னணியில் ரகசியமாகக் கண்காணிக்கப்படுவதில்லை.\n\nபடிகள்:\n• வரைபடம் உங்கள் இருப்பிடத்தில் மையமாக இருக்க இருப்பிட அனுமதியை வழங்கவும்.\n• கீழ் நிலை அட்டையில் ACQUIRED ஆயத்தொலைவுகள் மற்றும் துல்லியத்தை உறுதிப்படுத்தவும்.\n• பெரிதாக்க \"+\"/\"-\" பொத்தான்களையும் மையப்படுத்த இலக்கு பொத்தானையும் பயன்படுத்தவும்.';

  @override
  String get guideSearchTitle => 'இலக்குத் தேடல்';

  @override
  String get guideSearchSubtitle =>
      'நடக்கத் தொடங்கும் முன் அடையாள இடங்கள், பேருந்து நிறுத்தங்கள் மற்றும் தெருக்களைத் தேடுங்கள்.';

  @override
  String get guideSearchBody =>
      'இலக்குத் தேடல்\nவரைபடத் திரையின் மேலே உள்ள தேடல் பட்டியில் எந்தவொரு இலக்கையும் உள்ளிடவும். OpenStreetMap Nominatim இடங்கள் சிறிய இடைவெளிக்குப் பின் பட்டியலாகத் தோன்றும்.\n\nபடிகள்:\n• தேடல் பட்டியில் சாலை அல்லது நிலையத்தின் பெயரைத் தட்டச்சு செய்யவும்.\n• கீழே தோன்றும் பரிந்துரையைத் தட்டி வரைபடத்தில் இலக்கைக் குறிக்கவும்.\n• எப்போது வேண்டுமானாலும் Clear (\"X\") தட்டிப் புதிதாகத் தொடங்கலாம்.\n\nகுறிப்பு: பொது Nominatim சேவையகங்களுக்கு வேக வரம்புகள் உள்ளன.';

  @override
  String get guideRoutesTitle => 'நடைபாதை உருவாக்கம்';

  @override
  String get guideRoutesSubtitle =>
      'உங்கள் நேரடி GPS இருப்பிடத்திலிருந்து நடைப்பாதைகளை உருவாக்குங்கள்.';

  @override
  String get guideRoutesBody =>
      'நடைபாதை உருவாக்கம்\nGPS செயலில் இருக்கும்போது இலக்கைத் தேர்ந்தெடுத்தவுடன், SafeRoute OpenStreetMap OSRM வழியாக நடைப்பாதைகளையும் தூரத்தையும் நேரத்தையும் கணக்கிடுகிறது.\n\nபடிகள்:\n• இலக்கைத் தேர்ந்தெடுக்கும் முன் GPS ACQUIRED நிலையில் உள்ளதை உறுதிசெய்யவும்.\n• SafeRoute இரண்டு நடைப்பாதைகள் வரை வரைபடத்தில் காட்டும்.\n• Distance மற்றும் Walk Time அட்டைகளைப் பார்த்து ஒப்பிடவும்.\n\nகுறிப்பு: சாலைத் தகவல்கள் OpenStreetMap-இலிருந்து வருகின்றன; தற்காலிகத் தடைகளுக்கு நேரடிச் சாலை விதிகளைப் பின்பற்றவும்.';

  @override
  String get guideSafetyScoresTitle =>
      'மாற்றுப் பாதைகள் & பாதுகாப்பு மதிப்பெண்கள்';

  @override
  String get guideSafetyScoresSubtitle =>
      '0–100 வெளிப்படையான மதிப்பீடுகளுடன் மாற்று நடைப்பாதைகளை ஒப்பிடுங்கள்.';

  @override
  String get guideReportsTitle => 'சமூக ஆபத்துப் புகார்கள்';

  @override
  String get guideReportsSubtitle =>
      'அருகிலுள்ள ஆபத்து அறிவிப்புகளைப் பார்த்து அநாமதேயப் புகார்களைச் சமர்ப்பியுங்கள்.';

  @override
  String get guideReportsBody =>
      'சமூக ஆபத்துப் புகார்கள்\nஉடைந்த தெருவிளக்கு அல்லது இருண்ட பாதை போன்ற அருகிலுள்ள ஆபத்துக் குறிகளைப் பார்த்து உங்கள் தற்போதைய GPS இடத்தில் தனிப்பட்ட விவரமின்றிப் புகார் பதிவு செய்யலாம்.\n\nபடிகள்:\n• விவரங்களைப் படிக்க வரைபடத்தில் உள்ள Reports வடிப்பான் அல்லது குறியீட்டைத் தட்டவும்.\n• புகார் அளிக்க \"Report\" பொத்தானைத் தட்டி வகையைத் தேர்ந்தெடுத்துச் சமர்ப்பிக்கவும்.\n\nகுறிப்பு: சமூகப் புகார்கள் சரிபார்க்கப்படாதவை மற்றும் காவல்துறைக்குத் தானாக அனுப்பப்படுவதில்லை.';

  @override
  String get guideNearbyHelpTitle =>
      'அருகிலுள்ள காவல் நிலையங்கள் & மருத்துவமனைகள்';

  @override
  String get guideNearbyHelpSubtitle =>
      'உண்மையான OpenStreetMap பொது உதவி இடங்களையும் நடைவழித் திசைகளையும் கண்டறியுங்கள்.';

  @override
  String get guideProfileTitle => 'சுயவிவரம் & நம்பகமான தொடர்புகள்';

  @override
  String get guideProfileSubtitle =>
      'SOS எச்சரிக்கையில் சேர்க்கப்படும் நம்பகமான நபர்களை நிர்வகிக்கவும்.';

  @override
  String get guideProfileBody =>
      'சுயவிவரம் & நம்பகமான தொடர்புகள்\nஉங்கள் சுயவிவரத்தில் SOS எச்சரிக்கைக்கான நம்பகமான தொடர்புகள் சேமிக்கப்படுகின்றன.\n\nபடிகள்:\n• கீழ் வலது Profile தாவலைத் திறந்து தொடர்புப் பட்டியலைப் பார்க்கவும்.\n• SOS-இல் சேர்க்க வேண்டிய நபர்களின் தேர்வுப் பெட்டியைத் தட்டவும்.\n• புதிய தொடர்பைச் சேர்க்க \"Add Contact\" என்பதைத் தட்டவும்.\n\nகுறிப்பு: டெமோ சுயவிவர விவரங்கள் உங்கள் சாதனத்தில் மட்டுமே சேமிக்கப்படுகின்றன.';

  @override
  String get guideSosTitle => 'அவசர SOS செயல்முறை';

  @override
  String get guideSosSubtitle =>
      'ஒப்புதல்-முதல் எச்சரிக்கைத் தயாரிப்பு, கைமுறை SMS பகிர்வு மற்றும் அவசர அழைப்பு.';

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navMap => 'வரைபடம்';

  @override
  String get navSos => 'SOS';

  @override
  String get navProfile => 'சுயவிவரம்';

  @override
  String get commonClose => 'மூடு';

  @override
  String get commonRetry => 'மீண்டும் முயற்சி';

  @override
  String get commonBack => 'பின்செல்';

  @override
  String get commonNext => 'அடுத்து';

  @override
  String get commonPrevious => 'முந்தைய';

  @override
  String get commonFinish => 'முடி';

  @override
  String get commonClear => 'அழி';

  @override
  String get commonUpdate => 'புதுப்பி';

  @override
  String get mapScreenTitle => 'பாதுகாப்பு வழிசெலுத்தல் வரைபடம்';

  @override
  String get mapRefreshGpsTooltip => 'GPS இருப்பிடத்தைப் புதுப்பி';

  @override
  String get mapZoomInTooltip => 'பெரிதாக்கு';

  @override
  String get mapZoomOutTooltip => 'சிறிதாக்கு';

  @override
  String get mapRecenterTooltip => 'என் இருப்பிடத்தில் மையப்படுத்து';

  @override
  String get mapSearchHint => 'இலக்கைத் தேடுங்கள் (எ.கா. Central Station)...';

  @override
  String get mapFilterAll => 'அனைத்தும்';

  @override
  String get mapFilterRoutes => 'வழித்தடங்கள்';

  @override
  String get mapFilterReports => 'புகார்கள்';

  @override
  String get mapFilterHelpPoints => 'உதவி இடங்கள்';

  @override
  String get mapFilterPolice => 'காவல் நிலையம்';

  @override
  String get mapFilterHospitals => 'மருத்துவமனைகள்';

  @override
  String get mapNoMatchesFound =>
      'பொருந்தும் இடங்கள் எதுவும் கிடைக்கவில்லை. வேறொரு பெயரை முயற்சிக்கவும்.';

  @override
  String get mapDetectGpsFirst =>
      'நடைவழிப் பாதைகளை உருவாக்க முதலில் உங்கள் GPS இருப்பிடத்தைக் கண்டறியவும்.';

  @override
  String get mapCenteredGpsMsg =>
      'வரைபடம் உங்கள் தற்போதைய GPS இருப்பிடத்திற்கு மையப்படுத்தப்பட்டது.';

  @override
  String get mapSelectDestCompareMsg =>
      'மாற்றுப் பாதுகாப்பு வழித்தடங்களை ஒப்பிட மேலே ஒரு இலக்கைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get mapActionReport => 'புகார்';

  @override
  String get mapActionReports => 'புகார்கள்';

  @override
  String get mapActionHelpPoints => 'உதவி இடங்கள்';

  @override
  String mapReportSubmittedMsg(String category) {
    return 'சமூகப் புகார் ($category) சமர்ப்பிக்கப்பட்டது — சரிபார்க்கப்படாதது.';
  }

  @override
  String mapStatusUpdatedMsg(String status) {
    return 'புகார் நிலை $status எனப் புதுப்பிக்கப்பட்டது.';
  }

  @override
  String get mapDirectionsErrorMsg =>
      'உலாவி அல்லது வரைபடச் செயலி எதுவும் கிடைக்கவில்லை.';

  @override
  String get mapCopyLink => 'இணைப்பை நகலெடு';

  @override
  String mapRouteToLabel(String destination) {
    return '$destination செல்லும் வழி';
  }

  @override
  String get mapSelectedDestination => 'தேர்ந்தெடுத்த இலக்கு';

  @override
  String get mapGeneratingRoutes =>
      'நடைவழிப் பாதைகள் உருவாக்கப்பட்டு பாதுகாப்பு மதிப்பெண்கள் ஒப்பிடப்படுகின்றன...';

  @override
  String get mapMetricDistance => 'தூரம்';

  @override
  String get mapMetricWalkTime => 'நடை நேரம்';

  @override
  String get mapOsrmMultiRoute => 'பல வழித்தடங்கள்';

  @override
  String get mapRouteCalcViaOsrm =>
      'OpenStreetMap மூலம் நடைபாதை கணக்கிடப்பட்டது';

  @override
  String get mapFitMap => 'வரைபடத்தில் பொருத்து';

  @override
  String get mapClearRoutes => 'வழிகளை அழி';

  @override
  String get mapCalculateCompare => 'வழித்தடங்களை ஒப்பிடுகிறது...';

  @override
  String get mapCompareSafeRoutes => 'பாதுகாப்பு வழிகளை ஒப்பிடு';

  @override
  String mapRoutesAvailable(int count) {
    return '$count நடைவழிப் பாதைகள் கிடைத்துள்ளன';
  }

  @override
  String get mapCompareSafestHint =>
      'கீழே உள்ள விருப்பங்களை ஒப்பிடுங்கள் — பாதுகாப்பான வழி தேர்ந்தெடுக்கப்பட்டது';

  @override
  String get mapCalculatingScores =>
      'பாதுகாப்பு மதிப்பெண்கள் கணக்கிடப்படுகின்றன...';

  @override
  String mapCompareRoutesTitle(int count) {
    return 'நடைவழிகளை ஒப்பிடு ($count)';
  }

  @override
  String mapRouteNumber(int index) {
    return 'வழி $index';
  }

  @override
  String get mapBadgeSafest => 'பாதுகாப்பானது';

  @override
  String get mapBadgeAlt => 'மாற்று';

  @override
  String get mapScoringProgress => 'கணக்கிடுகிறது...';

  @override
  String get mapRecommendedBannerTitle => 'பரிந்துரைக்கப்பட்ட பாதுகாப்பான வழி';

  @override
  String get mapAlternativeBannerTitle => 'மாற்று வழி தேர்ந்தெடுக்கப்பட்டது';

  @override
  String get mapSwitchToSafest => 'பாதுகாப்பான வழிக்கு மாறு';

  @override
  String mapRouteSafetyIndex(String routeName) {
    return '$routeName பாதுகாப்பு குறியீடு';
  }

  @override
  String mapScoreOutOf100(int score) {
    return 'மதிப்பெண்: $score/100';
  }

  @override
  String get mapOfflineEstimate => 'ஆஃப்லைன் மதிப்பீடு';

  @override
  String get mapHideFactors => 'மறை';

  @override
  String get mapShowFactors => 'காரணிகள்';

  @override
  String get mapFactorContributionsHeading =>
      'பாதுகாப்பு காரணிகளின் பங்களிப்பு';

  @override
  String get mapSafetyTipsHeading => 'இந்த வழிக்கான பாதுகாப்பு குறிப்புகள்';

  @override
  String get mapSafetyNoticeTitle => 'பாதுகாப்பு ஆலோசனை & தரவு அறிவிப்பு';

  @override
  String mapRecommendationReasonPrefix(String reason) {
    return 'காரணம்: $reason';
  }

  @override
  String mapRecReasonFormatted(int score, String risk, int lighting) {
    return 'பாதுகாப்புக்குப் பரிந்துரைக்கப்பட்டது: அதிக பாதுகாப்பு மதிப்பெண் ($score/100, $risk), தெரு விளக்குகள் ($lighting/100) மற்றும் நடைபாதை வசதி சிறப்பாக உள்ளது.';
  }

  @override
  String mapAltReasonFormatted(int score, int diff) {
    return 'மாற்று வழி ($score/100 பாதுகாப்பு மதிப்பெண், பரிந்துரைக்கப்பட்ட வழியை விட $diff புள்ளிகள் குறைவு).';
  }

  @override
  String mapWeightTag(int percent) {
    return '$percent% எடை';
  }

  @override
  String get factorLightingName => 'தெரு விளக்குகள் & பார்வைத் தெளிவு';

  @override
  String get factorReportsName => 'சமூகப் பாதுகாப்புப் புகார்கள்';

  @override
  String get factorRoadName => 'சாலை & பகுதித் தன்மைகள்';

  @override
  String get factorEmergencyName => 'அருகிலுள்ள அவசரச் சேவைகள்';

  @override
  String get factorReliabilityName => 'தரவு கிடைக்கும் தன்மை & நம்பகத்தன்மை';

  @override
  String get factorLightingDayDetail =>
      'தெளிவான பார்வையுடன் கூடிய பகல் நேர நடைவழி.';

  @override
  String get factorLightingNightDetail =>
      'குறைந்த வெளிச்சம் கொண்ட இரவு நேரப் பாதை மதிப்பீடு.';

  @override
  String get factorReportsDetail =>
      'நடைபாதைக்கான மாதிரி மற்றும் சரிபார்க்கப்படாத சமூகப் புகார் அடிப்படை.';

  @override
  String get factorRoadDetail =>
      'பாதசாரிகள் மற்றும் நடைபாதைகளைக் கொண்ட சாலை அமைப்பு.';

  @override
  String get factorEmergencyDetail =>
      'அருகிலுள்ள காவல் மற்றும் மருத்துவ அவசர மையங்களுக்கான தூரம்.';

  @override
  String get factorReliabilityDetail =>
      'சர்வர் இணைப்பு இல்லாததால் சாதனத்திலேயே கணக்கிடப்பட்ட ஆஃப்லைன் மதிப்பீடு.';

  @override
  String get riskLow => 'குறைந்த ஆபத்து';

  @override
  String get riskMedium => 'நடுத்தர ஆபத்து';

  @override
  String get riskHigh => 'அதிக ஆபத்து';

  @override
  String get safetyDefaultDisclaimer =>
      'பாதுகாப்பு மதிப்பெண்கள் தகவல் மதிப்பீடுகள் மட்டுமே; அவை தனிப்பட்ட பாதுகாப்புக்கு உத்தரவாதம் அளிக்காது. எப்போதும் கவனமாக இருங்கள்.';

  @override
  String get safetyDefaultDataNotice =>
      'வழித்தட ஒப்பீடு OpenStreetMap அம்சங்கள் மற்றும் மாதிரி சமூகப் புகார்களைப் பயன்படுத்துகிறது.';

  @override
  String get safetyTipNight =>
      'விளக்குகள் உள்ள முக்கியச் சாலைகளைத் தேர்ந்தெடுங்கள்; இருண்ட குறுக்குவழிகளைத் தவிர்க்கவும்.';

  @override
  String get safetyTipContacts =>
      'உங்கள் நம்பகமான தொடர்புகளுக்குப் பயண வழியையும் சேரும் நேரத்தையும் தெரியப்படுத்துங்கள்.';

  @override
  String get safetyTipVigilant =>
      'சுற்றுப்புறத்தில் கவனமாக இருங்கள்; ஹெட்போன் பயன்பாட்டைக் குறைத்து தொலைபேசியைக் கையில் வைத்திருங்கள்.';

  @override
  String get safetyTipSosReady =>
      'தேவைப்பட்டால் உடனே பயன்படுத்த SafeRoute அவசர SOS திரையைத் தயாராக வைத்திருங்கள்.';

  @override
  String get mapYourLocation => 'உங்கள் நேரடி இருப்பிடம்';

  @override
  String get mapAcquiringGps => 'GPS இருப்பிடம் பெறப்படுகிறது...';

  @override
  String get mapStatusAcquired => 'பெறப்பட்டது';

  @override
  String get mapStatusPending => 'நிலுவையில்';

  @override
  String mapCoordsAccuracy(String lat, String lng, int acc) {
    return 'அட்சரேகை: $lat, தீர்க்கரேகை: $lng • துல்லியம் ±${acc}m';
  }

  @override
  String get mapWaitingGpsFix => 'GPS சிக்னலுக்காகக் காத்திருக்கிறது...';

  @override
  String get mapOsmAttribution => 'OpenStreetMap';

  @override
  String get mapOpenDirections => 'வழி காட்டு';

  @override
  String get mapAllHelpPoints => 'அனைத்து உதவி இடங்கள்';

  @override
  String get mapEnableGps => 'GPS இயக்கு';

  @override
  String get mapAppSettings => 'செயலி அமைப்புகள்';

  @override
  String get mapRetryLocation => 'மீண்டும் முயற்சி';

  @override
  String get locationDisabledError =>
      'உங்கள் சாதனத்தில் GPS அணைக்கப்பட்டுள்ளது. தயவுசெய்து GPS-ஐ இயக்கவும்.';

  @override
  String get locationDeniedError =>
      'இருப்பிட அனுமதி மறுக்கப்பட்டது. நேரடி இருப்பிடத்தைக் கண்டறிய SafeRoute-க்கு GPS அனுமதி தேவை.';

  @override
  String get locationDeniedForeverError =>
      'இருப்பிட அனுமதி நிரந்தரமாக மறுக்கப்பட்டுள்ளது. செயலி அமைப்புகளில் அனுமதியை இயக்கவும்.';

  @override
  String get geocodingRateLimitError =>
      'தேடல் வரம்பு எட்டப்பட்டது. சிறிது நேரம் கழித்து மீண்டும் தேடவும்.';

  @override
  String get geocodingOfflineError =>
      'இணைய இணைப்பு இல்லை. இலக்குகளைத் தேட இணையத்தைச் சரிபார்க்கவும்.';

  @override
  String get geocodingTimeoutError =>
      'இலக்குத் தேடல் நேரம் முடிந்தது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get geocodingUnexpectedError =>
      'தேடல் சேவையிலிருந்து எதிர்பாராத பதில் வந்தது.';

  @override
  String get routingNoRouteError =>
      'தேர்ந்தெடுத்த இடங்களுக்கு இடையே நடைபாதை எதுவும் கிடைக்கவில்லை.';

  @override
  String get routingOfflineError =>
      'இணைய இணைப்பு இல்லை. நடைவழிகளைக் கணக்கிட இணையத்தைச் சரிபார்க்கவும்.';

  @override
  String get routingTimeoutError =>
      'வழி கணக்கீடு நேரம் முடிந்தது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get routingServiceError =>
      'தற்போது நடைவழிப் பாதையைக் கணக்கிட முடியவில்லை. வேறொரு இலக்கை முயற்சிக்கவும்.';

  @override
  String get reportCatStreetlight => 'பழுதான தெருவிளக்கு';

  @override
  String get reportCatDarkRoad => 'இருண்ட சாலை';

  @override
  String get reportCatHarassment => 'தொந்தரவு அச்சம்';

  @override
  String get reportCatSuspicious => 'சந்தேகத்திற்கிடமான செயல்';

  @override
  String get reportCatObstruction => 'சாலைத் தடை';

  @override
  String get reportCatOther => 'மற்றவை';

  @override
  String get reportStatusPending => 'நிலுவையில்';

  @override
  String get reportStatusReviewed => 'மதிப்பாய்வு செய்யப்பட்டது';

  @override
  String get reportStatusResolved => 'தீர்க்கப்பட்டது';

  @override
  String get reportUnverifiedBadge => 'சமூகப் புகார் (சரிபார்க்கப்படாதது)';

  @override
  String get reportDemoSampleBadge => 'மாதிரி தரவு';

  @override
  String get reportOlderBadge => 'பழையது (>48மணி)';

  @override
  String get reportNoDescription => 'கூடுதல் விளக்கம் எதுவும் வழங்கப்படவில்லை.';

  @override
  String reportReportedAt(String time) {
    return 'புகார் நேரம்: $time';
  }

  @override
  String reportCoordinatesLabel(String lat, String lng) {
    return 'ஆயத்தொலைவுகள்: $lat, $lng';
  }

  @override
  String get reportModeratorReview => 'மதிப்பாய்வாளர் ஆய்வு';

  @override
  String get reportModerateTitle => 'புகார் நிலையைப் புதுப்பி';

  @override
  String get reportModerateDesc =>
      'தவறான மாற்றங்களைத் தடுக்க நிலையை மாற்ற மதிப்பாய்வாளர் அனுமதி தேவை.';

  @override
  String get reportStatusFieldLabel => 'புகார் நிலை';

  @override
  String get reportModeratorKeyLabel => 'மதிப்பாய்வாளர் அங்கீகாரக் குறியீடு';

  @override
  String get reportModeratorKeyHint => 'அங்கீகாரக் குறியீட்டை உள்ளிடவும்';

  @override
  String get reportModeratorAuthError =>
      'மதிப்பாய்வாளர் அங்கீகாரம் தோல்வியடைந்தது. சரியான குறியீடு தேவை.';

  @override
  String get reportsSheetTitle => 'சமூகப் பாதுகாப்புப் புகார்கள்';

  @override
  String reportsSheetCount(int count) {
    return '$count அருகிலுள்ள புகார்கள்';
  }

  @override
  String get reportsRefreshTooltip => 'புகார்களைப் புதுப்பி';

  @override
  String get reportsEmptyTitle =>
      'அருகில் செயலில் உள்ள சமூகப் புகார்கள் இல்லை.';

  @override
  String get reportsEmptySub =>
      'பயனர்கள் சமர்ப்பிக்கும் புகார்கள் தானாகக் காலாவதியாகும்.';

  @override
  String get reportsSubmitBtn => 'புகார் சமர்ப்பி';

  @override
  String get reportsDefaultDisclaimer =>
      'சமூகப் புகார்கள் பயனர்களால் சமர்ப்பிக்கப்பட்டவை மற்றும் சரிபார்க்கப்படாதவை. இவை காவல்துறைக்கு அனுப்பப்படுவதில்லை.';

  @override
  String get reportDialogTitle => 'பாதுகாப்புக் கவலையைப் புகாரளி';

  @override
  String get reportRequestingGps => 'GPS அனுமதி & இருப்பிடம் கோரப்படுகிறது...';

  @override
  String reportLocationCoords(String lat, String lng) {
    return 'புகார் இடம்: $lat, $lng';
  }

  @override
  String get reportGpsRequired => 'GPS இருப்பிடம் தேவை';

  @override
  String get reportRetryGps => 'மீண்டும் GPS';

  @override
  String get reportGpsSettings => 'GPS அமைப்புகள்';

  @override
  String get reportSelectCategory => 'வகையைத் தேர்ந்தெடுக்கவும்';

  @override
  String get reportDescLabel => 'விருப்ப விளக்கம்';

  @override
  String get reportDescHint =>
      'பிரச்சனையைச் சுருக்கமாகக் கூறவும் (தனிப்பட்ட விவரங்களைத் தவிர்க்கவும்)';

  @override
  String get reportAnonymousNotice =>
      'உங்கள் பெயர் அல்லது எண் இன்றி பெயரளவில்லாமல் சமர்ப்பிக்கப்படுகிறது. புகார்கள் சரிபார்க்கப்படாதவை மற்றும் காவல்துறைக்கு அனுப்பப்படுவதில்லை.';

  @override
  String get reportSubmitButton => 'புகாரைச் சமர்ப்பி';

  @override
  String reportDuplicateError(String category, int meters) {
    return 'கடந்த 30 நிமிடங்களில் அருகில் ($metersமீ தூரத்தில்) \'$category\' புகார் ஏற்கனவே சமர்ப்பிக்கப்பட்டுள்ளது.';
  }

  @override
  String get helpSheetTitle => 'அருகிலுள்ள உதவி இடங்கள் (OpenStreetMap)';

  @override
  String helpSheetCount(int count) {
    return '$count அருகிலுள்ள இடங்கள் காட்டப்படுகின்றன';
  }

  @override
  String get helpSheetGpsNeeded =>
      'அருகிலுள்ள இடங்களைத் தேட GPS இருப்பிடம் தேவை';

  @override
  String get helpRefreshTooltip => 'உதவி இடங்களைப் புதுப்பி';

  @override
  String get helpGpsRequiredMsg =>
      'அருகிலுள்ள காவல் நிலையங்கள் மற்றும் மருத்துவமனைகளைத் தேட GPS அனுமதி தேவை.';

  @override
  String get helpFetchingMsg =>
      'உண்மையான OpenStreetMap இடங்கள் பெறப்படுகின்றன...';

  @override
  String get helpOsmUnavailableMsg =>
      'OpenStreetMap தரவு தற்போது கிடைக்கவில்லை.';

  @override
  String get helpNoneFoundMsg =>
      'இந்த இடத்திற்கு அருகில் OpenStreetMap-இல் காவல் நிலையங்கள் அல்லது மருத்துவமனைகள் எதுவும் கிடைக்கவில்லை.';

  @override
  String get helpSourceNoticeDefault =>
      'இடங்கள் OpenStreetMap பங்களிப்பாளர்களிடமிருந்து பெறப்பட்டவை. காவல் நிலையம் அல்லது மருத்துவமனை இப்போது திறந்துள்ளதா என்பதை SafeRoute உறுதிப்படுத்த முடியாது.';

  @override
  String get helpCatPoliceStation => 'காவல் நிலையம்';

  @override
  String get helpCatHospital => 'மருத்துவமனை';

  @override
  String distanceMetersAway(int meters) {
    return '$meters மீ தூரத்தில்';
  }

  @override
  String distanceKmAway(String km) {
    return '$km கி.மீ தூரத்தில்';
  }

  @override
  String routeDistanceMeters(int meters) {
    return '$meters மீ';
  }

  @override
  String routeDistanceKm(String km) {
    return '$km கி.மீ';
  }

  @override
  String get routeTimeLessOneMin => '< 1 நிமி';

  @override
  String routeTimeMins(int mins) {
    return '$mins நிமி';
  }

  @override
  String routeTimeHr(int hours) {
    return '$hours மணி';
  }

  @override
  String routeTimeHrMin(int hours, int mins) {
    return '$hours மணி $mins நிமி';
  }

  @override
  String get sosAppBarTitle => 'அவசர SOS மையம்';

  @override
  String get sosHotlinesTitle => 'தேசிய அவசர உதவி எண்கள்';

  @override
  String get sosHotlinesSub =>
      'உறுதிப்படுத்திய பின் தொலைபேசி டயலரைத் திறக்கும் (தானாக அழைக்காது)';

  @override
  String get sosHotlineEmergency => 'தேசிய அவசரம்';

  @override
  String get sosHotlineWomen => 'பெண்கள் உதவி எண்';

  @override
  String get sosHotlineAmbulance => 'ஆம்புலன்ஸ்';

  @override
  String get sosSafeguardsTitle => 'தனியுரிமை & அவசரப் பாதுகாப்புகள்';

  @override
  String get sosSafeguardsBody =>
      'SafeRoute பின்னணியில் உங்கள் GPS-ஐக் கண்காணிக்காது மற்றும் தானாக SMS அனுப்பவோ 112-ஐ அழைக்கவோ செய்யாது. Open Device SMS-ஐப் பயன்படுத்தும்போது, செய்தியைச் சரிபார்த்து நீங்களே Send பொத்தானை அழுத்த வேண்டும்.';

  @override
  String get sosStatusReady => 'தயார்';

  @override
  String get sosStatusPending => 'நிலுவையில்';

  @override
  String get sosStatusDemoOnly => 'டெமோ மட்டும்';

  @override
  String get sosStatusSent => 'தயார் (செயலியில் திறக்கப்பட்டது)';

  @override
  String get sosStatusFailed => 'தோல்வி';

  @override
  String get sosStatusCancelled => 'ரத்து செய்யப்பட்டது';

  @override
  String get sosStatusStopped => 'நிறுத்தப்பட்டது';

  @override
  String sosBannerIdle(int count) {
    return 'தனியுரிமை பாதுகாக்கப்பட்டது: நீங்கள் SOS-ஐத் தட்டும்போது மட்டுமே இருப்பிடம் கோரப்படும் ($count தொடர்புகள் தேர்ந்தெடுக்கப்பட்டுள்ளன).';
  }

  @override
  String get sosBannerPending =>
      'நிலுவையில்: GPS கோரப்படுகிறது அல்லது SOS எச்சரிக்கை தயாராகிறது...';

  @override
  String get sosBannerDemoOnly =>
      'டெமோ மட்டும்: எச்சரிக்கை சர்வரில் பதிவு செய்யப்பட்டது. கீழே உள்ள Open Device SMS-ஐத் தட்டி உங்கள் SMS செயலியில் Send அழுத்தவும்.';

  @override
  String get sosBannerSent =>
      'சாதனச் செய்திச் செயலியில் திறக்கப்பட்டது. உங்கள் செயலியில் Send பொத்தானை அழுத்தி உறுதிப்படுத்தவும்.';

  @override
  String get sosBannerFailed =>
      'சேவையகம் கிடைக்கவில்லை. SMS அல்லது பகிர்வுக்காக எச்சரிக்கை மற்றும் Google Maps இணைப்பு தயாராக உள்ளன.';

  @override
  String get sosBannerCancelled =>
      'ரத்து செய்யப்பட்டது: எந்த எச்சரிக்கையும் அனுப்பப்படவில்லை, இருப்பிடப் பகிர்வும் இல்லை.';

  @override
  String get sosBannerStopped =>
      'நிறுத்தப்பட்டது: SOS எச்சரிக்கை முடிக்கப்பட்டது, இருப்பிடப் பகிர்வு இல்லை.';

  @override
  String get sosSirenArmed => 'சைரன் எச்சரிக்கை தயார்';

  @override
  String get sosGpsWarningBadge => 'GPS எச்சரிக்கை';

  @override
  String get sosTapForHelpBadge => 'உதவிக்குத் தட்டவும்';

  @override
  String get sosTriggerAcquiringGps => 'GPS பெறுகிறது...';

  @override
  String get sosTriggerPreparing => 'தயாராகிறது...';

  @override
  String get sosHeroTitle => 'SOS எச்சரிக்கையைத் தயாரிக்கத் தட்டவும்';

  @override
  String get sosHeroSubtitle =>
      'GPS பகிர்வதற்கு அல்லது SMS திறப்பதற்கு முன் உங்கள் வெளிப்படையான ஒப்புதல் தேவை.';

  @override
  String get sosTriggerSemantics =>
      'அவசர SOS உறுதிப்படுத்தல் செயல்முறையைத் தொடங்கு';

  @override
  String get sosPendingGpsCard =>
      'நிலுவையில்: GPS அனுமதி மற்றும் தற்போதைய இருப்பிடம் கோரப்படுகிறது...';

  @override
  String get sosNeedContactSnack =>
      'SOS-ஐத் தொடங்குவதற்கு முன் குறைந்தது 1 நம்பகமான தொடர்பைத் தேர்ந்தெடுக்கவும் அல்லது சேர்க்கவும்.';

  @override
  String get sosPracticeCardTitle => 'பாதுகாப்பாக SOS பயிற்சி செய்யுங்கள்';

  @override
  String get sosPracticeBadge => 'பயிற்சி முறை';

  @override
  String get sosPracticeCardDesc =>
      'மாதிரித் தொடர்புகள் மற்றும் மாதிரி GPS ஆயத்தொலைவுகளுடன் ஒவ்வொரு SOS படியையும் பயிற்சி செய்யுங்கள். இது உண்மையான SMS அனுப்பாது அல்லது அழைக்காது.';

  @override
  String get sosStartPracticeBtn => 'பாதுகாப்பான SOS ஒத்திகையைத் தொடங்கு';

  @override
  String get sosPreparedMessageHeading => 'தயாரிக்கப்பட்ட SOS செய்தி';

  @override
  String sosOpenMapLinkLabel(String url) {
    return 'வரைபட இணைப்பைத் திற: $url';
  }

  @override
  String get sosContactStatusesHeading => 'தொடர்புகளின் நிலை';

  @override
  String get sosHandoffSectionHeading =>
      'பயனர் உறுதிப்படுத்திய செய்தி (செயலியில் SEND அழுத்தவும்)';

  @override
  String get sosOpenSmsBtn => 'சாதன SMS-ஐத் திற';

  @override
  String get sosShareAppsBtn => 'செயலிகள் மூலம் பகிர்';

  @override
  String get sosCopyAlertBtn => 'செய்தியை நகலெடு';

  @override
  String get sosStopCancelBtn =>
      'செயலில் உள்ள எச்சரிக்கையை நிறுத்து / ரத்து செய்';

  @override
  String get sosCopiedSnack =>
      'SOS செய்தி மற்றும் இருப்பிட இணைப்பு நகலெடுக்கப்பட்டன.';

  @override
  String get sosNoSmsSnack =>
      'இந்தச் சாதனத்தில் SMS செயலி இல்லை. கீழே உள்ள செயலிகள் மூலம் பகிர் அல்லது நகலெடு என்பதைப் பயன்படுத்தவும்.';

  @override
  String get sosContactsTitle => 'நம்பகமான அவசரத் தொடர்புகள்';

  @override
  String get sosContactsAddFirstSub =>
      'SOS-ஐச் செயல்படுத்த குறைந்தது 1 தொடர்பைத் தேர்ந்தெடுக்கவும்';

  @override
  String sosContactsSelectedSub(int selected, int total) {
    return 'SOS-க்கு $total-இல் $selected தேர்ந்தெடுக்கப்பட்டது';
  }

  @override
  String get sosAddBtn => 'சேர்';

  @override
  String get sosNoContactsBanner =>
      'நம்பகமான தொடர்புகள் சேர்க்கப்படவில்லை. மேலே \"சேர்\" என்பதைத் தட்டிச் சேர்க்கவும்.';

  @override
  String get sosOptionsTitle => 'SOS & தனியுரிமை விருப்பங்கள்';

  @override
  String get sosSirenToggleTitle => 'காட்சி சைரன் எச்சரிக்கை';

  @override
  String get sosSirenToggleSub =>
      'திரையில் உயர்-தெளிவு எச்சரிக்கைக் குறியீடு (திரைக் காட்சி மட்டும்)';

  @override
  String get sosSirenActivatedSnack =>
      'திரையில் காட்சி சைரன் எச்சரிக்கை இயக்கப்பட்டது.';

  @override
  String get sosSirenMutedSnack => 'எச்சரிக்கை சைரன் ஒலியடக்கப்பட்டது.';

  @override
  String get sosIncludeGpsToggleTitle =>
      'உறுதிப்படுத்திய பின் GPS இணைப்பைச் சேர்';

  @override
  String get sosIncludeGpsToggleSub =>
      'SOS தட்டும்போது மட்டுமே GPS கோரும்; பகிர ஒப்புதல் தேவை';

  @override
  String get sosConfirmDialogTitle => 'அவசர SOS-ஐ உறுதிப்படுத்து';

  @override
  String get sosConfirmPendingBadge =>
      'உறுதிப்படுத்தல் நிலுவையில் — இன்னும் எதுவும் அனுப்பப்படவில்லை';

  @override
  String sosConfirmGpsReadyCoords(String lat, String lng) {
    return 'GPS இருப்பிடம் தயார் ($lat, $lng)';
  }

  @override
  String get sosConfirmGpsUnavailable => 'GPS இருப்பிடம் கிடைக்கவில்லை';

  @override
  String get sosConfirmCouldNotAcquire =>
      'நேரடி இருப்பிடத்தைப் பெற முடியவில்லை.';

  @override
  String sosConfirmMapsLinkLabel(String url) {
    return 'வரைபட இணைப்பு: $url';
  }

  @override
  String get sosConfirmGpsWillNotAttach =>
      'கீழே தேர்வு செய்யாவிட்டால் GPS இணைப்பு சேர்க்கப்படாது.';

  @override
  String sosConfirmSelectedContacts(int count, String summary) {
    return 'தேர்ந்தெடுத்த தொடர்புகள் ($count): $summary';
  }

  @override
  String get sosConfirmPreparedHeading => 'தயாரிக்கப்பட்ட அவசரச் செய்தி';

  @override
  String get sosConfirmNoteLabel => 'விருப்ப நிலைமைக் குறிப்பு';

  @override
  String get sosConfirmNoteHint => 'எ.கா. MG Road மெட்ரோ அருகில் நடக்கிறேன்';

  @override
  String get sosConfirmIncludeGpsCheckbox =>
      'என் GPS ஆயத்தொலைவுகள் & Google Maps இணைப்பைச் சேர்க்கவும்';

  @override
  String get sosConfirmNoGpsCheckbox =>
      'GPS கிடைக்கவில்லை — இருப்பிட ஆயங்கள் இல்லாமல் எச்சரிக்கை தயாரிக்கப்படும்';

  @override
  String get sosConfirmConsentCheckbox =>
      'தேர்ந்தெடுத்த நம்பகமான தொடர்புகளுடன் இந்த SOS எச்சரிக்கையைப் பகிர நான் வெளிப்படையாக ஒப்புக்கொள்கிறேன்.';

  @override
  String get sosConfirmManualNotice =>
      'அறிவிப்பு: SMS தானாக அனுப்பப்படாது (உங்கள் SMS செயலியில் Send அழுத்தவும்). காவல்துறை/112 தானாக அழைக்கப்படாது.';

  @override
  String get sosConfirmCancelBtn => 'SOS ரத்து செய்';

  @override
  String get sosConfirmProceedBtn => 'உறுதிப்படுத்தி எச்சரிக்கையைத் தயாரி';

  @override
  String sosDialerTitle(String number, String label) {
    return '$number ($label) அழைக்கவா?';
  }

  @override
  String sosDialerBody(String number) {
    return 'SafeRoute உங்கள் சாதனத்தின் தொலைபேசி டயலரில் $number-ஐத் திறக்கும். SafeRoute தானாக அழைக்காது.';
  }

  @override
  String get sosDialerOpenBtn => 'டயலரைத் திற';

  @override
  String sosDialerFailedSnack(String number) {
    return 'இந்த சாதனத்தில் $number க்கான தொலைபேசி டயலரைத் திறக்க முடியவில்லை.';
  }

  @override
  String get sosStatusLabelCancelled => 'பயனரால் ரத்து செய்யப்பட்டது';

  @override
  String get sosStatusLabelStopped => 'பயனரால் நிறுத்தப்பட்டது';

  @override
  String get sosStatusLabelPending =>
      'நிலுவையில் — SafeRoute சேவையைத் தொடர்புகொள்கிறது...';

  @override
  String get sosStatusLabelFailedLocal =>
      'சேவையகம் கிடைக்கவில்லை (உள்ளூரில் தயார்)';

  @override
  String sosStatusLabelHandedOff(String channel) {
    return '$channel-க்கு மாற்றப்பட்டது (பயனர் உறுதிப்படுத்தியது)';
  }

  @override
  String get sosCancelledNotice =>
      'SOS செயல்பாடு ரத்து செய்யப்பட்டது. இருப்பிடம் பகிரப்படவில்லை, எச்சரிக்கை அனுப்பப்படவில்லை.';

  @override
  String get sosCancelledBeforeConfirmNotice =>
      'உறுதிப்படுத்துவதற்கு முன் SOS ரத்து செய்யப்பட்டது. எதுவும் அனுப்பப்படவில்லை.';

  @override
  String get sosPreparingBackendNotice =>
      'SafeRoute சர்வருடன் எச்சரிக்கை தயாராகிறது...';

  @override
  String get sosNoticeDemoOnly =>
      'டெமோ மட்டும்: நம்பகமான தொடர்புகளுக்கு அனுப்ப கீழே உள்ள சாதன SMS அல்லது பகிர்வைப் பயன்படுத்தவும்.';

  @override
  String sosNoticeFailedLocal(String errorDetails) {
    return 'சர்வர் வழியாக அனுப்ப முடியவில்லை ($errorDetails). உங்கள் எச்சரிக்கையும் Google Maps இணைப்பும் கீழே தயாராக உள்ளன — நேரடியாக அறிவிக்க \"சாதன SMS-ஐத் திற\" அல்லது \"செயலிகள் மூலம் பகிர்\" என்பதைத் தட்டவும்.';
  }

  @override
  String get sosNoticeStopped =>
      'SOS எச்சரிக்கை நிறுத்தப்பட்டது. பின்னணி GPS கண்காணிப்பு எதுவும் செயலில் இல்லை.';

  @override
  String get sosNoticeCancelled =>
      'SOS எச்சரிக்கை ரத்து செய்யப்பட்டது. எந்த எச்சரிக்கையும் தானாக அனுப்பப்படவில்லை.';

  @override
  String sosNoticeHandedOff(String channel) {
    return 'தயாரிக்கப்பட்ட எச்சரிக்கை $channel-க்கு வழங்கப்பட்டது. உங்கள் செயலியில் Send அழுத்தி உறுதிப்படுத்தவும். காவல்துறை/112 தானாக அழைக்கப்படாது.';
  }

  @override
  String sosSmsLead(String userName) {
    return '$userName இடமிருந்து அவசர SOS: எனக்கு உடனடி உதவி தேவை!';
  }

  @override
  String sosSmsGpsPart(String lat, String lng, String link) {
    return ' என் தற்போதைய GPS இருப்பிடம்: $lat, $lng. Google Maps: $link';
  }

  @override
  String get sosSmsOmittedPart =>
      ' அனுப்புநர் விருப்பப்படி இருப்பிடப் பகிர்வு தவிர்க்கப்பட்டது.';

  @override
  String get sosSmsUnavailablePart =>
      ' நேரடி GPS ஆயத்தொலைவுகள் இப்போது கிடைக்கவில்லை.';

  @override
  String sosSmsNotePart(String note) {
    return ' குறிப்பு: $note';
  }

  @override
  String get sosSmsTail =>
      ' உடனே என்னைத் தொடர்புகொள்ளவும். (SafeRoute மூலம் தயாரிக்கப்பட்டது — SMS தானாக அனுப்பப்படாது, பயனரே கைமுறையாக Send அழுத்த வேண்டும்)';

  @override
  String get practiceTitle => 'SOS பயிற்சி முறை';

  @override
  String get practiceExitBtn => 'பயிற்சியை முடி';

  @override
  String get practiceBannerBadge => 'பயிற்சி முறை — ஒத்திகை மட்டும்';

  @override
  String get practiceBannerDesc =>
      'இந்த ஒத்திகை 100% உங்கள் திரையில் மட்டுமே நடக்கும். இது மாதிரித் தரவை மட்டுமே பயன்படுத்தும்; உண்மையான GPS, 112 அழைப்புகள் அல்லது SMS செயலிகளைத் திறக்காது.';

  @override
  String practiceStepOf(int current, int total) {
    return 'படி $current / $total';
  }

  @override
  String get practiceLocalSimBadge => 'உள்ளூர் ஒத்திகை';

  @override
  String get practiceCancelBtn => 'பயிற்சியை ரத்து செய்';

  @override
  String get practiceStep1Title => 'பயிற்சித் தயார்நிலை & தொடர்பு முன்னோட்டம்';

  @override
  String get practiceStep2Title => 'மாதிரி GPS இருப்பிட முன்னோட்டம்';

  @override
  String get practiceStep3Title => 'மாதிரி ஒப்புதல் மதிப்பாய்வு';

  @override
  String get practiceStep4Title => 'மாதிரி எச்சரிக்கைத் தயாரிப்பு';

  @override
  String get practiceStep5Title => 'பயிற்சி சுருக்கம் & மீட்டமைப்பு';

  @override
  String get practiceSampleContactsTitle => 'மாதிரித் தொடர்புகள் முன்னோட்டம்';

  @override
  String get practiceSampleContactsSub =>
      'கற்பனைத் தொடர்புகளைத் தேர்ந்தெடுக்கவும் (உங்கள் உண்மையான தொடர்புகள் மாறாது)';

  @override
  String get practiceSampleContact1Name => 'மீரா (மாதிரிப் பாதுகாவலர்)';

  @override
  String get practiceSampleContact1Rel => 'மாதிரிப் பெற்றோர்';

  @override
  String get practiceSampleContact2Name => 'காவ்யா (மாதிரி நண்பர்)';

  @override
  String get practiceSampleContact2Rel => 'மாதிரித் தொடர்பு';

  @override
  String get practiceSelectContactWarn =>
      'SOS பயிற்சி ஒத்திகையைத் தொடங்குவதற்கு முன் குறைந்தது 1 மாதிரித் தொடர்பைத் தேர்ந்தெடுக்கவும்.';

  @override
  String practiceStartBtn(int count) {
    return 'SOS தட்டுதலை ஒத்திகை பார் ($count மாதிரி தேர்வு)';
  }

  @override
  String get practiceGpsTitle => 'மாதிரி ஒரு-முறை GPS தேடல்';

  @override
  String get practiceGpsReady => 'மாதிரி தயார்';

  @override
  String get practiceGpsIdle => 'காத்திருப்பு';

  @override
  String get practiceGpsExplain =>
      'உண்மையான SOS முறையில் நீங்கள் தட்டும்போது மட்டுமே GPS கோரப்படும். பயிற்சி முறையில் சாதன GPS-ஐப் படிக்காமல் கற்பனை ஆயத்தொலைவுகள் மட்டுமே காட்டப்படும்.';

  @override
  String get practiceSampleCoordsLabel => 'மாதிரிப் பயிற்சி ஆயத்தொலைவுகள்';

  @override
  String get practiceSampleLinkLabel =>
      'மாதிரி வரைபட இணைப்பு முன்னோட்டம் (தொடர்பற்றது)';

  @override
  String get practiceConsentReviewBtn => 'ஒப்புதல் ஆய்வு';

  @override
  String get practiceConsentGateTitle => 'பயிற்சி ஒப்புதல் சோதனை';

  @override
  String get practiceConsentGateSub =>
      'உண்மையான SOS போலவே, நீங்கள் ஒப்புதல் பெட்டியைச் சரிபார்த்துத் தேர்வு செய்யும் வரை எதுவும் தயாரிக்கப்படாது.';

  @override
  String get practiceNoteLabel => 'விருப்பப் பயிற்சி நிலைமைக் குறிப்பு';

  @override
  String get practiceNoteHint => 'எ.கா. பேருந்து நிறுத்தம் அருகில் பயிற்சி';

  @override
  String get practiceIncludeGpsLabel =>
      'முன்னோட்டத்தில் மாதிரி GPS ஆயத்தொலைவுகளைச் சேர்க்கவும்';

  @override
  String get practiceConfirmCheckboxLabel =>
      'இது பயிற்சி முறை என்பதைப் புரிந்துகொண்டு எச்சரிக்கை முன்னோட்டத்தைக் காண விரும்புகிறேன்.';

  @override
  String get practicePreparePreviewBtn => 'முன்னோட்டத்தைத் தயாரி';

  @override
  String get practicePreparedTitle => 'மாதிரித் தயாரிக்கப்பட்ட எச்சரிக்கை';

  @override
  String get practiceNotSentBadge => 'பயிற்சி மட்டும் — அனுப்பப்படாது';

  @override
  String get practiceSmsPreviewHeading => 'மாதிரி SMS முன்னோட்டம்';

  @override
  String practiceSampleGpsLine(String lat, String lng, String url) {
    return 'மாதிரி GPS: $lat, $lng (முன்னோட்ட இணைப்பு: $url).';
  }

  @override
  String get practiceSampleGpsWithheld =>
      'பயிற்சி விருப்பப்படி மாதிரி GPS தவிர்க்கப்பட்டது.';

  @override
  String practiceSampleSmsBody(String locPart, String notePart) {
    return '[பயிற்சி ஒத்திகை — அனுப்பப்படவில்லை] தேர்ந்தெடுத்த தொடர்புகளுக்கான மாதிரி SOS முன்னோட்டம். $locPart$notePart';
  }

  @override
  String get practiceSampleRecipientsHeading =>
      'மாதிரிப் பெறுநர்கள் (தொடர்புகொள்ளப்படவில்லை):';

  @override
  String get practiceNotSentPill => 'அனுப்பப்படவில்லை';

  @override
  String get practiceSimulateHandoffBtn =>
      'SMS பகிர்வு முன்னோட்டத்தை ஒத்திகை பார்';

  @override
  String get practiceMockHandoffFeedback =>
      'பயிற்சி முன்னோட்டம்: உண்மையான SOS-இல் உங்கள் SMS செயலி திறக்கப்பட்டு நீங்களே Send அழுத்த வேண்டும். இங்கு எதுவும் திறக்கப்படவில்லை அல்லது அனுப்பப்படவில்லை.';

  @override
  String get practiceFinishSimBtn => 'ஒத்திகையை முடி';

  @override
  String get practiceCompleteTitle => 'பயிற்சி ஒத்திகை முடிந்தது';

  @override
  String get practiceCompleteSub =>
      'ஒவ்வொரு SOS படியையும் பாதுகாப்பாக முடித்தீர்கள்.';

  @override
  String get practiceMessagesSentLabel => 'அனுப்பப்பட்ட செய்திகள்';

  @override
  String get practiceMessagesSentVal => '0 செய்திகள் அனுப்பப்பட்டன';

  @override
  String get practiceCallsPlacedLabel => 'அவசர / உதவி அழைப்புகள்';

  @override
  String get practiceCallsPlacedVal => '0 அழைப்புகள் செய்யப்பட்டன';

  @override
  String get practiceRememberTitle => 'உண்மையான அவசரத்திற்கு நினைவில் கொள்க';

  @override
  String get practiceRememberBody =>
      'பயிற்சி முறை அவசரச் சேவைகளையோ தொடர்புகளையோ அணுகாது. உண்மையான SOS-இல் ஒப்புதல் அளித்து SMS செயலியில் Send அழுத்த வேண்டும். உடனடி ஆபத்தில் 112-ஐ நேரடியாக அழைக்கவும்.';

  @override
  String get practiceRestartBtn => 'பயிற்சியை மீண்டும் தொடங்கு';

  @override
  String get practiceCancelledTitle => 'பயிற்சி ரத்து செய்யப்பட்டது';

  @override
  String get practiceNoActionBadge => 'செயல் எதுவும் இல்லை';

  @override
  String get practiceCancelledBody =>
      'ஒத்திகையை முன்பே முடித்தீர்கள். உண்மையான GPS, SOS API, தொடர்புகள், SMS மற்றும் டயலர்கள் அணுகப்படவில்லை.';

  @override
  String get practiceResultLabel => 'பயிற்சி முடிவு';

  @override
  String get practiceCancelledResultVal => '0 செய்திகள் • 0 அழைப்புகள்';

  @override
  String get guideScreenTitle => 'ஊடாடும் பயனர் வழிகாட்டி';

  @override
  String get guideAllTopicsTitle => 'அனைத்து வழிகாட்டி தலைப்புகள்';

  @override
  String get guideAllTopicsSub =>
      'எந்தவொரு SafeRoute அம்ச விளக்கத்திற்கும் நேரடியாகச் செல்லுங்கள்';

  @override
  String get guideNoTopicsMsg => 'வழிகாட்டித் தலைப்புகள் எதுவும் இல்லை.';

  @override
  String get guideActivePill => 'செயலில்';

  @override
  String guideStepOf(int current, int total) {
    return 'படி $current / $total';
  }

  @override
  String guidePercentComplete(int percent) {
    return '$percent% முடிந்தது';
  }

  @override
  String guideTopicOf(int step, int total) {
    return 'தலைப்பு $step / $total';
  }

  @override
  String get guideHowItWorksTitle => 'இது எப்படி வேலை செய்கிறது';

  @override
  String get guideHowItWorksSub =>
      'செயலிக்குள் இந்த எளிய படிகளைப் பின்பற்றவும்';

  @override
  String get guideRehearseTitle => 'முதலில் பாதுகாப்பாகப் பயிற்சி செய்யுங்கள்';

  @override
  String get guideRehearseBadge => 'பயிற்சி முறை';

  @override
  String get guideRehearseDesc =>
      'மாதிரித் தொடர்புகள் மற்றும் மாதிரி GPS உடன் ஒவ்வொரு SOS படியையும் முயற்சிக்கவும். இது உண்மையான அழைப்புகளோ SMS-ஓ செய்யாது.';

  @override
  String get guideTryPracticeBtn => 'SOS பயிற்சி முறையை முயற்சி செய்';

  @override
  String get guideHomeShort => 'முகப்பு';

  @override
  String get guideHomeBadge => 'கண்ணோட்டம்';

  @override
  String get guideHomeSummary =>
      'முகப்புத் தாவல் எளிமையான கண்ணோட்டத்தைத் தருகிறது. இங்கிருந்து இலக்குத் தேடல், அருகிலுள்ள உதவி, சமூகப் புகார்கள், சர்வர் நிலை மற்றும் அவசர SOS-க்கு உடனே செல்லலாம்.';

  @override
  String get guideHomeStep1 =>
      'மேல் வலதுபுற நிலை வில்லையை (\"API இணைக்கப்பட்டது\" அல்லது \"API ஆஃப்லைன்\") சரிபார்த்துத் தட்டினால் மீண்டும் சோதிக்கலாம்.';

  @override
  String get guideHomeStep2 =>
      'நடைப்பயணத்தைத் திட்டமிட \"பாதுகாப்பான இலக்கைத் தேடுங்கள்...\" அட்டையைத் தட்டி வரைபடத்திற்குச் செல்லவும்.';

  @override
  String get guideHomeStep3 =>
      '4 முக்கியக் குறுக்குவழி அட்டைகளை (\"பாதுகாப்பான வழிகள்\", \"SOS பகிர்வு\", \"புகார்கள்\", \"அருகிலுள்ள உதவி\") பயன்படுத்தவும்.';

  @override
  String get guideHomeStep4 =>
      'பாதுகாப்பு விருப்பங்கள் மற்றும் சர்வர் நிலையைப் பார்க்க மேல் வலது அமைப்புகள் சின்னத்தைத் தட்டவும்.';

  @override
  String get guideHomeHi1Label => 'நிலை வில்லை';

  @override
  String get guideHomeHi1Val => 'நேரடி API சோதனை';

  @override
  String get guideHomeHi2Label => 'குறுக்குவழிகள்';

  @override
  String get guideHomeHi2Val => '4 முக்கியக் கருவிகள்';

  @override
  String get guideHomeNoticeTitle => 'மாதிரி & டெமோ தகவல் குறித்து';

  @override
  String get guideHomeNoticeMsg =>
      'உள்நுழைவு மற்றும் சுயவிவர விவரங்கள் சாதனத்தில் உள்ளூர் டெமோ முறையில் இயங்கும். SAMPLE / MODEL INFO அட்டைகள் திறன்களை விளக்குகின்றன; நேரடி குற்றப் பதிவுகளை அல்ல.';

  @override
  String get guideMapShort => 'வரைபடம் & GPS';

  @override
  String get guideMapBadge => 'தேவைப்படும் GPS';

  @override
  String get guideMapSummary =>
      'உங்கள் இருப்பிடத்தை மையமாகக் கொண்டு OpenStreetMap தெரு வரைபடத்தை SafeRoute காட்டுகிறது. வழிசெலுத்தல், புகார் அல்லது SOS தேவைப்படும்போது மட்டுமே GPS கோரப்படும்.';

  @override
  String get guideMapStep1 =>
      'வரைபடத்தை உங்கள் இடத்தில் மையப்படுத்தக் கேட்கும்போது இருப்பிட அனுமதியை வழங்கவும்.';

  @override
  String get guideMapStep2 =>
      'கீழே உள்ள நிலை அட்டையில் \"பெறப்பட்டது\" ஆயத்தொலைவுகளையும் துல்லியத்தையும் உறுதிப்படுத்தவும்.';

  @override
  String get guideMapStep3 =>
      'வலதுபுறம் உள்ள \"+\", \"-\" பொத்தான்களால் பெரிதாக்கலாம் அல்லது இலக்குப் பொத்தானால் மீண்டும் மையப்படுத்தலாம்.';

  @override
  String get guideMapStep4 =>
      'புதிய இடத்திற்கு நடந்திருந்தால் மேல் வலது இருப்பிடச் சின்னத்தைத் தட்டிப் புதிய GPS பெறலாம்.';

  @override
  String get guideMapHi1Label => 'வரைபடத் தளம்';

  @override
  String get guideMapHi1Val => 'OpenStreetMap';

  @override
  String get guideMapHi2Label => 'தனியுரிமை';

  @override
  String get guideMapHi2Val => 'பின்னணி கண்காணிப்பு இல்லை';

  @override
  String get guideMapNoticeTitle => 'வரைபடம் & GPS கிடைக்கும் தன்மை';

  @override
  String get guideMapNoticeMsg =>
      'வரைபடங்களும் முகவரிகளும் பொது OpenStreetMap சேவைகளையும் சாதன GPS அனுமதியையும் சார்ந்துள்ளன.';

  @override
  String get guideSearchShort => 'தேடல்';

  @override
  String get guideSearchBadge => 'NOMINATIM தேடல்';

  @override
  String get guideSearchSummary =>
      'வரைபடத் திரையின் மேலே உள்ள தேடல் பெட்டியில் அருகிலுள்ள இலக்கை உள்ளிடவும். OpenStreetMap Nominatim பரிந்துரைகள் உடனே தோன்றும்.';

  @override
  String get guideSearchStep1 =>
      'வரைபடத்தின் மேல் உள்ள தேடல் பெட்டியைத் தட்டி அடையாள இடம், சாலை அல்லது நிலையப் பெயரை உள்ளிடவும்.';

  @override
  String get guideSearchStep2 =>
      'கீழே பரிந்துரைகள் தோன்றச் சிறிது வினாடி காத்திருக்கவும்.';

  @override
  String get guideSearchStep3 =>
      'வரைபடத்தில் சிவப்பு இலக்கு அடையாளம் வைக்கப் பட்டியலில் உள்ள இடத்தைத் தட்டவும்.';

  @override
  String get guideSearchStep4 =>
      'மீண்டும் தொடங்க \"X\" சின்னத்தையோ கீழே உள்ள \"அழி\" பொத்தானையோ தட்டவும்.';

  @override
  String get guideSearchHi1Label => 'முகவரித் தேடல்';

  @override
  String get guideSearchHi1Val => 'OSM Nominatim';

  @override
  String get guideSearchHi2Label => 'தேர்வு';

  @override
  String get guideSearchHi2Val => 'ஒரு-தட்டு பின்';

  @override
  String get guideSearchNoticeTitle => 'பொதுத் தேடல் வரம்புகள்';

  @override
  String get guideSearchNoticeMsg =>
      'பொது OpenStreetMap Nominatim சர்வர்கள் விரைவான கோரிக்கைகளைக் கட்டுப்படுத்துகின்றன. முடிவு வரவில்லை எனில் சில வினாடிகள் கழித்து முயற்சிக்கவும்.';

  @override
  String get guideRoutesShort => 'வழிகள்';

  @override
  String get guideRoutesBadge => 'OSRM வழித்தடம்';

  @override
  String get guideRoutesSummary =>
      'GPS செயல்பாட்டில் இருக்கும்போது இலக்கைத் தேர்ந்தெடுத்தவுடன், OpenStreetMap OSRM மூலம் பாதசாரி நடைவழிகளும் தூரமும் நேரமும் கணக்கிடப்படும்.';

  @override
  String get guideRoutesStep1 =>
      'இலக்கைத் தேர்ந்தெடுக்கும் முன் உங்கள் நேரடி GPS நிலை பெறப்பட்டதை உறுதிப்படுத்தவும்.';

  @override
  String get guideRoutesStep2 =>
      'SafeRoute தானாகவே இரண்டு நடைமுறை நடைவழிப் பாதைகளைப் பெற்று வரைபடத்தில் வரையும்.';

  @override
  String get guideRoutesStep3 =>
      'தேர்ந்தெடுத்த வழிக்குத் தூரம் மற்றும் நடை நேர அட்டைகளைச் சரிபார்க்கவும்.';

  @override
  String get guideRoutesStep4 =>
      'தொடக்கம் முதல் முடிவு வரை முழுப் பாதையையும் பார்க்க \"வரைபடத்தில் பொருத்து\" என்பதைத் தட்டவும்.';

  @override
  String get guideRoutesHi1Label => 'வழி இயந்திரம்';

  @override
  String get guideRoutesHi1Val => 'OSRM பாதசாரி';

  @override
  String get guideRoutesHi2Label => 'அளவீடுகள்';

  @override
  String get guideRoutesHi2Val => 'கி.மீ & நிமிடங்கள்';

  @override
  String get guideRoutesNoticeTitle => 'வழித் தரவு அறிவிப்பு';

  @override
  String get guideRoutesNoticeMsg =>
      'நடைவழித் திசைகள் OpenStreetMap சாலைத் தரவிலிருந்து வருகின்றன. தற்காலிக கட்டுமானம் அல்லது மூடிய வழிகள் காட்டப்படாமல் இருக்கலாம்.';

  @override
  String get guideSafetyScoresShort => 'பாதுகாப்பு மதிப்பெண்';

  @override
  String get guideSafetyScoresBadge => 'ஆலோசனை மதிப்பீடு';

  @override
  String get guideSafetyScoresSummary =>
      'பல நடைவழிகள் இருக்கும்போது SafeRoute அவற்றை 0–100 விதி-அடிப்படை மதிப்பெண்ணுடன் ஒப்பிட்டு பரிந்துரைக்கான காரணத்தைக் காட்டுகிறது.';

  @override
  String get guideSafetyScoresStep1 =>
      'மதிப்பெண், தூரம் மற்றும் நேரத்தை ஒப்பிட வழி 1 (\"பாதுகாப்பானது\") மற்றும் வழி 2 (\"மாற்று\") அட்டைகளை நகர்த்திப் பார்க்கவும்.';

  @override
  String get guideSafetyScoresStep2 =>
      'வரைபடத்தில் அந்தப் பாதையைக் காணவும் குறியீட்டைப் புதுப்பிக்கவும் எந்த வழி அட்டையையும் தட்டவும்.';

  @override
  String get guideSafetyScoresStep3 =>
      '5 எடையுள்ள காரணிகளைப் பார்க்க பாதுகாப்பு குறியீடு அட்டையில் உள்ள \"காரணிகள்\" என்பதைத் தட்டவும்.';

  @override
  String get guideSafetyScoresStep4 =>
      'காரணிப் பட்டைகளுக்குக் கீழே காட்டப்படும் பாதுகாப்பு குறிப்புகளைப் படிக்கவும்.';

  @override
  String get guideSafetyScoresHi1Label => 'அளவுகோல்';

  @override
  String get guideSafetyScoresHi1Val => '0 – 100 மதிப்பெண்';

  @override
  String get guideSafetyScoresHi2Label => 'பகுப்பாய்வு';

  @override
  String get guideSafetyScoresHi2Val => '5 காரணிகள்';

  @override
  String get guideSafetyScoresNoticeTitle =>
      'முக்கிய பாதுகாப்பு மதிப்பெண் வரம்புகள்';

  @override
  String get guideSafetyScoresNoticeMsg =>
      'பாதுகாப்பு மதிப்பெண்கள் வரைபடத் தரவு, நேரம் மற்றும் சரிபார்க்கப்படாத புகார்களின் அடிப்படையிலான மதிப்பீடுகள் மட்டுமே; அவை நேரடி CCTV அல்ல.';

  @override
  String get guideReportsShort => 'புகார்கள்';

  @override
  String get guideReportsBadge => 'சரிபார்க்கப்படாத தரவு';

  @override
  String get guideReportsSummary =>
      'பயணிகள் அருகிலுள்ள ஆபத்துப் புள்ளிகளைப் பார்க்கவும், தங்கள் GPS இடத்தில் புதிய கவலைகளைப் பெயரளவில்லாமல் சமர்ப்பிக்கவும் முடியும்.';

  @override
  String get guideReportsStep1 =>
      'விவரங்களைப் படிக்க வரைபடத்தில் உள்ள \"புகார்கள்\" வில்லையையோ வண்ணக் குறியீட்டையோ தட்டவும்.';

  @override
  String get guideReportsStep2 =>
      'நீங்கள் நிற்கும் இடத்தில் புகாரளிக்க இடதுபுறம் உள்ள \"புகார்\" பொத்தானைத் தட்டவும்.';

  @override
  String get guideReportsStep3 =>
      'GPS உறுதிப்படுத்தியதும் வகையைத் தேர்ந்தெடுத்து, தனிப்பட்ட தகவலின்றி விவரித்து \"புகாரைச் சமர்ப்பி\" என்பதைத் தட்டவும்.';

  @override
  String get guideReportsStep4 =>
      'எந்தப் புகாரையும் படிக்கும்போது \"நிலுவையில்\", \"மாதிரி தரவு\", \"பழையது (>48மணி)\" வில்லைகளைக் கவனிக்கவும்.';

  @override
  String get guideReportsHi1Label => 'அடையாளம்';

  @override
  String get guideReportsHi1Val => 'பெயரில்லாதது';

  @override
  String get guideReportsHi2Label => 'புதுமை';

  @override
  String get guideReportsHi2Val => '>48மணி எச்சரிக்கை';

  @override
  String get guideReportsNoticeTitle =>
      'சரிபார்க்கப்படாத & தற்காலிக புகார் சேமிப்பு';

  @override
  String get guideReportsNoticeMsg =>
      'சமூகப் புகார்கள் தானாகச் சரிபார்க்கப்படாதவை மற்றும் காவல்துறைக்கு அனுப்பப்படுவதில்லை.';

  @override
  String get guideNearbyHelpShort => 'உதவி இடங்கள்';

  @override
  String get guideNearbyHelpBadge => 'நேரடி OSM தரவு';

  @override
  String get guideNearbyHelpSummary =>
      'OpenStreetMap-இலிருந்து அருகிலுள்ள காவல் நிலையங்கள் மற்றும் மருத்துவமனைகளைக் கண்டறிந்து, வகை வாரியாக வடிகட்டி, வழி காட்டும் செயலிக்குச் செல்லலாம்.';

  @override
  String get guideNearbyHelpStep1 =>
      'வரைபடத்தில் \"உதவி இடங்கள்\" அல்லது மேலே உள்ள \"காவல் நிலையம்\" / \"மருத்துவமனைகள்\" வில்லைகளைத் தட்டவும்.';

  @override
  String get guideNearbyHelpStep2 =>
      'உண்மையான OpenStreetMap இடங்கள் ஏற்றப்படச் சில வினாடிகள் காத்திருக்கவும்.';

  @override
  String get guideNearbyHelpStep3 =>
      'தாளை மூடாமலேயே \"அனைத்தும்\", \"காவல் நிலையம்\", \"மருத்துவமனைகள்\" இடையே மாறவும்.';

  @override
  String get guideNearbyHelpStep4 =>
      'வரைபடத்தில் பார்க்க எந்த இடத்தையும் தட்டவும் அல்லது \"வழி காட்டு\" மூலம் Google Maps-ஐத் திறக்கவும்.';

  @override
  String get guideNearbyHelpHi1Label => 'வகைகள்';

  @override
  String get guideNearbyHelpHi1Val => 'காவல் & மருத்துவமனை';

  @override
  String get guideNearbyHelpHi2Label => 'வழிசெலுத்தல்';

  @override
  String get guideNearbyHelpHi2Val => 'வரைபட மாற்றம்';

  @override
  String get guideNearbyHelpNoticeTitle =>
      'நேரடித் திறப்பு நிலை உறுதிப்படுத்தப்படவில்லை';

  @override
  String get guideNearbyHelpNoticeMsg =>
      'உதவி இடங்களின் பெயர்கள் OpenStreetMap பங்களிப்பாளர்களிடமிருந்து வருகின்றன. அவை இப்போது திறந்துள்ளதா என்பதை SafeRoute உறுதிப்படுத்தாது.';

  @override
  String get guideProfileShort => 'தொடர்புகள்';

  @override
  String get guideProfileBadge => 'சாதனத்தில் சேமிப்பு';

  @override
  String get guideProfileSummary =>
      'அவசர SOS எச்சரிக்கை தயாரிக்கும்போது எந்த நம்பகமான எண்கள் சேர்க்கப்பட வேண்டும் என்பதை உங்கள் சுயவிவரம் நிர்வகிக்கிறது.';

  @override
  String get guideProfileStep1 =>
      'கீழ் வலது சுயவிவரத் தாவலைத் திறந்து டெமோ சுயவிவரம் மற்றும் தொடர்புகளைப் பார்க்கவும்.';

  @override
  String get guideProfileStep2 =>
      'SOS தயாரிப்பில் சேர்க்க ஒவ்வொரு தொடர்பின் பக்கத்தில் உள்ள தேர்வுப் பெட்டியைப் பயன்படுத்தவும்.';

  @override
  String get guideProfileStep3 =>
      'பெயர், எண் மற்றும் உறவுடன் குடும்பத்தினர் அல்லது நண்பரைச் சேர்க்க \"தொடர்பு சேர்\" என்பதைத் தட்டவும்.';

  @override
  String get guideProfileStep4 =>
      'குறைந்தது 1 நம்பகமான தொடர்பையாவது தேர்வு செய்து வைக்கவும்.';

  @override
  String get guideProfileHi1Label => 'தேர்வு';

  @override
  String get guideProfileHi1Val => 'SOS-க்குத் தேர்வு';

  @override
  String get guideProfileHi2Label => 'சேமிப்பு';

  @override
  String get guideProfileHi2Val => 'உள்ளூர் சாதனம்';

  @override
  String get guideProfileNoticeTitle => 'டெமோ சுயவிவர அறிவிப்பு';

  @override
  String get guideProfileNoticeMsg =>
      'மாதிரி அடையாள விவரங்கள் சாதனத்தில் மட்டுமே சேமிக்கப்படும். நம்பகமான நபர்களுடன் சோதிக்கும்போது உண்மையான எண்களைச் சரிபார்க்கவும்.';

  @override
  String get guideSosShort => 'அவசர SOS';

  @override
  String get guideSosBadge => 'கைமுறை அனுப்புதல்';

  @override
  String get guideSosSummary =>
      'SafeRoute எப்போதும் உங்கள் கட்டுப்பாட்டிலேயே இருக்கும். SOS-ஐத் தட்டும்போது GPS பெறப்பட்டு உங்கள் வெளிப்படையான ஒப்புதல் கோரப்படும்.';

  @override
  String get guideSosStep1 =>
      'SOS தாவலில் பெரிய சிவப்பு \"SOS — உதவிக்குத் தட்டவும்\" பொத்தானைத் தட்டவும் (குறைந்தது 1 தொடர்பு தேவை).';

  @override
  String get guideSosStep2 =>
      '\"அவசர SOS-ஐ உறுதிப்படுத்து\" உரையாடலில் GPS இணைப்பைச் சரிபார்த்து, விருப்பக் குறிப்பைச் சேர்த்து, ஒப்புதல் பெட்டியைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get guideSosStep3 =>
      'செய்தியை உருவாக்க \"உறுதிப்படுத்தி எச்சரிக்கையைத் தயாரி\" என்பதைத் தட்டவும்.';

  @override
  String get guideSosStep4 =>
      'உங்கள் SMS செயலியைத் திறக்க \"சாதன SMS-ஐத் திற\" என்பதைத் தட்டி நீங்களே Send அழுத்தவும்; அல்லது 112 / 1091 / 108-ஐத் தட்டி டயலரைத் திறக்கவும்.';

  @override
  String get guideSosHi1Label => 'பாதுகாப்புக் கதவு';

  @override
  String get guideSosHi1Val => 'வெளிப்படையான ஒப்புதல்';

  @override
  String get guideSosHi2Label => 'SMS அனுப்புதல்';

  @override
  String get guideSosHi2Val => 'நீங்களே Send அழுத்துங்கள்';

  @override
  String get guideSosNoticeTitle =>
      'முக்கிய SOS அறிவிப்பு (தானியங்கி அனுப்புதல் இல்லை)';

  @override
  String get guideSosNoticeMsg =>
      'SafeRoute செய்தியைத் தயாரித்து உங்கள் SMS செயலியைத் திறக்கும் — செய்தி செல்ல நீங்களே Send அழுத்த வேண்டும். காவல்துறை அல்லது 112 தானாக அழைக்கப்படாது; உடனடி ஆபத்தில் 112-ஐ நேரடியாக அழைக்கவும்.';

  @override
  String get mapFilterSafeRoutes => 'பாதுகாப்பான வழிகள்';

  @override
  String get mapFilterWellLit => 'வெளிச்சமான சாலை';

  @override
  String get mapSearchingOsm => 'OpenStreetMap Nominatim தேடுகிறது...';

  @override
  String get mapAvailableRouteOptions => 'கிடைக்கும் வழி விருப்பங்கள்';

  @override
  String mapOptionsFound(int count) {
    return '$count விருப்பங்கள் கிடைத்தன';
  }

  @override
  String get mapFromLiveGps => 'நேரடி GPS இலிருந்து';

  @override
  String get mapLiveGpsActive => 'நேரடி GPS இருப்பிடம் செயலில்';

  @override
  String get mapGpsPositionPending => 'GPS இருப்பிடம் நிலுவையில்';

  @override
  String get mapDetectGpsHint =>
      'தேட மேலே இலக்கை உள்ளிடவும் அல்லது GPS அறிய மையப் பொத்தானைத் தட்டவும்.';

  @override
  String get mapLocationAccessRequired => 'இருப்பிட அனுமதி தேவை';

  @override
  String mapOsmHoursLabel(String hours) {
    return 'OSM நேரம்: $hours';
  }

  @override
  String get verifyEmailTitle => 'உங்கள் மின்னஞ்சலை சரிபார்க்கவும்';

  @override
  String get verifyEmailHeading => 'சரிபார்ப்புக் குறியீட்டை உள்ளிடவும்';

  @override
  String verifyEmailSubtitle(String email) {
    return '$email முகவரிக்கு அனுப்பப்பட்ட 6-இலக்க சரிபார்ப்புக் குறியீட்டை உள்ளிடவும்';
  }

  @override
  String get verifyEmailCodeLabel => '6-இலக்க சரிபார்ப்புக் குறியீடு';

  @override
  String get verifyEmailCodeError => '6-இலக்க எண் குறியீட்டை உள்ளிடவும்';

  @override
  String get verifyEmailSubmitBtn => 'சரிபார்த்து தொடரவும்';

  @override
  String get verifyEmailResendBtn => 'குறியீட்டை மீண்டும் அனுப்பு';

  @override
  String verifyEmailResendCooldown(int seconds) {
    return '$secondsவி-இல் மீண்டும் அனுப்பு';
  }

  @override
  String get verifyEmailSuccessMsg =>
      'மின்னஞ்சல் சரிபார்க்கப்பட்டது! உள்நுழைகிறது...';

  @override
  String get loginVerifyAccountAction => 'மின்னஞ்சலை சரிபார்';

  @override
  String get forgotPasswordTitle => 'கடவுச்சொல்லை மீட்டமைக்கவும்';

  @override
  String get forgotPasswordHeading => 'கடவுச்சொல்லை மறந்துவிட்டீர்களா?';

  @override
  String get forgotPasswordSubtitle =>
      '6-இலக்க கடவுச்சொல் மீட்டமைப்புக் குறியீட்டைப் பெற உங்கள் கணக்கு மின்னஞ்சலை உள்ளிடவும்.';

  @override
  String get forgotPasswordSendBtn => 'மீட்டமைப்புக் குறியீட்டை அனுப்பு';

  @override
  String get forgotPasswordCodeSentMsg =>
      'இந்த மின்னஞ்சலுக்கு கணக்கு இருந்தால், கடவுச்சொல் மீட்டமைப்புக் குறியீடு அனுப்பப்பட்டுள்ளது.';

  @override
  String get forgotPasswordResetHeading => 'புதிய கடவுச்சொல்லை அமைக்கவும்';

  @override
  String forgotPasswordResetSubtitle(String email) {
    return '$email முகவரிக்கு அனுப்பப்பட்ட 6-இலக்க குறியீட்டை உள்ளிட்டு புதிய கடவுச்சொல்லைத் தேர்ந்தெடுக்கவும்.';
  }

  @override
  String get forgotPasswordCodeLabel => '6-இலக்க மீட்டமைப்புக் குறியீடு';

  @override
  String get forgotPasswordNewPasswordLabel => 'புதிய கடவுச்சொல்';

  @override
  String get forgotPasswordConfirmPasswordLabel =>
      'புதிய கடவுச்சொல்லை உறுதிப்படுத்து';

  @override
  String get forgotPasswordPasswordLengthError =>
      'கடவுச்சொல் குறைந்தது 8 எழுத்துகள் இருக்க வேண்டும்';

  @override
  String get forgotPasswordPasswordMismatchError =>
      'கடவுச்சொற்கள் பொருந்தவில்லை';

  @override
  String get forgotPasswordResetBtn => 'கடவுச்சொல்லை மீட்டமை';

  @override
  String get forgotPasswordResetSuccessMsg =>
      'கடவுச்சொல் வெற்றிகரமாக மீட்டமைக்கப்பட்டது. புதிய கடவுச்சொல்லுடன் உள்நுழையவும்.';

  @override
  String get forgotPasswordChangeEmailBtn => 'வேறு மின்னஞ்சலைப் பயன்படுத்து';
}
