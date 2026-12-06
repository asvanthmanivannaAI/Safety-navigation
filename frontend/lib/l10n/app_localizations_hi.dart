// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'SafeRoute';

  @override
  String get languageAndRegionTitle => 'भाषा और क्षेत्र';

  @override
  String get languageSectionSubtitle => 'अपनी पसंदीदा ऐप भाषा चुनें';

  @override
  String get appLanguageLabel => 'ऐप की भाषा';

  @override
  String get chooseLanguageTitle => 'ऐप की भाषा चुनें';

  @override
  String get chooseLanguageSubtitle =>
      'SafeRoute और AI मार्गदर्शन में तुरंत लागू होता है';

  @override
  String get languageDefaultLabel => 'डिफ़ॉल्ट';

  @override
  String get languageActiveBadge => 'सक्रिय';

  @override
  String languageChangedBanner(String languageName) {
    return 'ऐप की भाषा $languageName में बदल दी गई है';
  }

  @override
  String get languageChangeButtonTooltip => 'ऐप की भाषा बदलें';

  @override
  String get closeButton => 'बंद करें';

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonSettings => 'सेटिंग्स';

  @override
  String get commonShowPassword => 'पासवर्ड दिखाएं';

  @override
  String get commonHidePassword => 'पासवर्ड छिपाएं';

  @override
  String get welcomePill => 'महिला सुरक्षा नेविगेशन';

  @override
  String get welcomeHeroSubtitle =>
      'AI-सहायता प्राप्त महिला सुरक्षा एवं आपातकालीन नेविगेशन';

  @override
  String get welcomeTagline =>
      '\"आत्मविश्वास से चलें। जरूरत पड़ने पर सहायता पाएं।\"';

  @override
  String get welcomeFeature1Title => 'स्मार्ट सुरक्षा स्कोरिंग';

  @override
  String get welcomeFeature1Desc =>
      'वैकल्पिक पैदल मार्गों पर रोशनी, सड़क की स्थिति और सामुदायिक जोखिम सूचनाओं का मूल्यांकन करता है।';

  @override
  String get welcomeFeature2Title => 'सहमति-आधारित आपातकालीन SOS';

  @override
  String get welcomeFeature2Desc =>
      'साझा करने से पहले स्पष्ट अनुमति लेकर आपके विश्वसनीय संपर्कों के लिए GPS-युक्त अलर्ट तैयार करता है।';

  @override
  String get welcomeFeature3Title => 'नज़दीकी सहायता केंद्र (OSM)';

  @override
  String get welcomeFeature3Desc =>
      'OpenStreetMap से नज़दीकी पुलिस स्टेशन और अस्पताल तथा पैदल दिशा-निर्देश खोजता है।';

  @override
  String get welcomeGetStarted => 'शुरू करें';

  @override
  String get welcomeAlreadyAccount => 'मेरा पहले से खाता है';

  @override
  String get welcomeExploreGuest => 'अतिथि के रूप में देखें →';

  @override
  String get loginTitle => 'साइन इन करें';

  @override
  String get loginDemoBadge => 'डेमो लॉगिन मोड';

  @override
  String get loginHeading => 'वापस स्वागत है';

  @override
  String get loginSubtitle =>
      'अपने विश्वसनीय संपर्कों और सुरक्षित मार्गों को देखने के लिए साइन इन करें।';

  @override
  String get loginDemoNoticeTitle => 'स्थानीय डेमो प्रमाणीकरण';

  @override
  String get loginDemoNoticeMessage =>
      'पहले से भरे नमूना विवरण केवल पूर्वावलोकन के लिए आपके डिवाइस पर सत्यापित होते हैं। कोई रिमोट खाता डेटाबेस जुड़ा नहीं है।';

  @override
  String get loginEmailLabel => 'ईमेल पता';

  @override
  String get loginEmailEmptyError => 'कृपया अपना ईमेल दर्ज करें';

  @override
  String get loginEmailInvalidError => 'कृपया सही ईमेल पता दर्ज करें';

  @override
  String get loginPasswordLabel => 'पासवर्ड';

  @override
  String get loginPasswordLengthError =>
      'पासवर्ड कम से कम 6 अक्षरों का होना चाहिए';

  @override
  String get loginForgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get loginForgotPasswordDemoMsg =>
      'डेमो मोड: पासवर्ड रीसेट केवल स्थानीय रूप से दिखाया गया है; कोई ईमेल नहीं भेजा जाता।';

  @override
  String get loginNoAccountPrompt => 'खाता नहीं है?';

  @override
  String get loginSignUpAction => 'साइन अप करें';

  @override
  String get registerTitle => 'खाता बनाएं';

  @override
  String get registerDemoBadge => 'डेमो पंजीकरण मोड';

  @override
  String get registerHeading => 'SafeRoute से जुड़ें';

  @override
  String get registerSubtitle =>
      'अपनी सुरक्षा प्रोफ़ाइल सेट करें और आपातकालीन संपर्क जोड़ें।';

  @override
  String get registerDemoNoticeTitle => 'स्थानीय डेमो मोड';

  @override
  String get registerDemoNoticeMessage =>
      'SafeRoute पूर्वावलोकन के लिए पंजीकरण विवरण आपके डिवाइस पर ही जांचे जाते हैं। कोई डेटा रिमोट सर्वर पर अपलोड नहीं होता।';

  @override
  String get registerFullNameLabel => 'पूरा नाम';

  @override
  String get registerFullNameHint => 'जैसे अनन्या शर्मा';

  @override
  String get registerFullNameError => 'कृपया अपना नाम दर्ज करें';

  @override
  String get registerEmailHint => 'ananya@example.com';

  @override
  String get registerEmailError => 'कृपया सही ईमेल दर्ज करें';

  @override
  String get registerPhoneLabel => 'मोबाइल फोन नंबर';

  @override
  String get registerPhoneHint => '+91 98765 43210';

  @override
  String get registerPhoneError => 'कृपया सही फोन नंबर दर्ज करें';

  @override
  String get registerTermsAgree =>
      'मैं सेवा की शर्तों और गोपनीयता नीति से सहमत हूं';

  @override
  String get registerTermsRequiredMsg =>
      'आगे बढ़ने के लिए कृपया सेवा की शर्तें स्वीकार करें।';

  @override
  String get registerSubmitButton => 'सुरक्षा खाता बनाएं';

  @override
  String get registerHaveAccountPrompt => 'क्या आपके पास पहले से खाता है?';

  @override
  String get homeGuideTooltip => 'इंटरैक्टिव उपयोगकर्ता गाइड';

  @override
  String get homeAlertsTooltip => 'सुरक्षा अलर्ट';

  @override
  String get homeNoActiveAlertsMsg =>
      'आपके आस-पास कोई सक्रिय सुरक्षा अलर्ट नहीं है।';

  @override
  String get homeAiFabTooltip => 'सुरक्षा AI सहायक खोलें';

  @override
  String get homeAiFabLabel => 'सुरक्षा AI';

  @override
  String get homeGreeting => 'नमस्ते, अनन्या 👋';

  @override
  String get homeGreetingSubtitle =>
      'आज आप सुरक्षित रूप से कहाँ चलना चाहती हैं?';

  @override
  String get homeApiChecking => 'कनेक्ट हो रहा है...';

  @override
  String get homeApiConnected => 'कनेक्टेड';

  @override
  String get homeApiOffline => 'ऑफ़लाइन';

  @override
  String get homeSosTitle => 'आपातकालीन SOS';

  @override
  String get homeSosSubtitle =>
      'विश्वसनीय संपर्कों के लिए सहमति-पुष्ट अलर्ट और GPS लिंक तैयार करें';

  @override
  String get homeSearchTitle => 'सुरक्षित गंतव्य खोजें...';

  @override
  String get homeSearchSubtitle => 'पैदल मार्ग और सुरक्षा अनुमान तुलना करें';

  @override
  String get homeOverviewTitle => 'सुरक्षा संदर्भ सारांश';

  @override
  String get homeOverviewBadge => 'सुरक्षा सारांश';

  @override
  String get homeOverviewDesc =>
      'मार्ग-विशिष्ट अनुमान गणना करने और लाइव OpenStreetMap सहायता केंद्र खोजने के लिए मानचित्र खोलें।';

  @override
  String get homeMetricLightingLabel => 'रोशनी';

  @override
  String get homeMetricLightingValue => 'नियम मॉडल';

  @override
  String get homeMetricHelpLabel => 'सहायता केंद्र';

  @override
  String get homeMetricHelpValue => 'लाइव OSM';

  @override
  String get homeMetricReportsLabel => 'रिपोर्ट';

  @override
  String get homeMetricReportsValue => 'असत्यापित';

  @override
  String get homeFeaturesTitle => 'सुरक्षा नेविगेशन सुविधाएं';

  @override
  String get homeFeaturesSubtitle => 'SafeRoute के मुख्य टूल्स तक त्वरित पहुंच';

  @override
  String get homeFeatureRoutesTitle => 'सुरक्षित मार्ग';

  @override
  String get homeFeatureRoutesSub => 'पैदल मार्ग तुलना करें';

  @override
  String get homeFeatureSosTitle => 'SOS सहायता';

  @override
  String get homeFeatureSosSub => 'सहमति-आधारित अलर्ट';

  @override
  String get homeFeatureReportsTitle => 'सुरक्षा रिपोर्ट';

  @override
  String get homeFeatureReportsSub => 'खतरे देखें व दर्ज करें';

  @override
  String get homeFeatureHelpTitle => 'नज़दीकी सहायता';

  @override
  String get homeFeatureHelpSub => 'पुलिस व अस्पताल (OSM)';

  @override
  String get homeGuideCardTitle => 'इंटरैक्टिव उपयोगकर्ता गाइड';

  @override
  String get homeGuideCardBadge => '9 चरण';

  @override
  String get homeGuideCardSub =>
      'सुरक्षित मार्ग, रिपोर्ट और SOS प्रक्रिया कदम-दर-कदम सीखें';

  @override
  String get homeTipTitle => 'सुरक्षा साथी सुझाव';

  @override
  String get homeTipMessage =>
      'अंधेरा होने के बाद चलते समय अच्छी रोशनी वाली और खुली दुकानों वाली मुख्य सड़कें चुनें। सुरक्षा स्कोर केवल सलाहकारी अनुमान हैं और व्यक्तिगत सुरक्षा की गारंटी नहीं देते।';

  @override
  String get profileTitle => 'उपयोगकर्ता और सुरक्षा प्रोफ़ाइल';

  @override
  String get profileDemoBadge => 'डेमो प्रोफ़ाइल';

  @override
  String get profileDemoIdentityNote =>
      'नमूना पहचान विवरण केवल स्थानीय डिवाइस पर सहेजा गया है (क्लाउड सिंक नहीं)।';

  @override
  String get profileTrustedContactsTitle => 'विश्वसनीय आपातकालीन संपर्क';

  @override
  String profileContactsSelectedCount(int selectedCount, int totalCount) {
    return 'SOS अलर्ट के लिए $totalCount में से $selectedCount चयनित (डिवाइस पर सहेजे गए)';
  }

  @override
  String get profileAddContact => 'संपर्क जोड़ें';

  @override
  String get profileNoContacts =>
      'अभी तक कोई विश्वसनीय संपर्क नहीं जोड़ा गया है।';

  @override
  String get profileAddContactPrompt =>
      'कम से कम एक विश्वसनीय संपर्क जोड़ें ताकि SOS अलर्ट तुरंत तैयार हो सके।';

  @override
  String get profileAddFirstContact => 'पहला संपर्क जोड़ें';

  @override
  String get profileRemoveContactTooltip => 'संपर्क हटाएं';

  @override
  String get profileSettingsSectionTitle => 'ऐप सेटिंग्स और डायग्नोस्टिक्स';

  @override
  String get profileSettingsCardTitle => 'सेटिंग्स, प्राथमिकताएं और लैब्स';

  @override
  String get profileSettingsCardSub =>
      'भाषा, सुरक्षा विकल्प, सर्वर स्थिति और सैटेलाइट मानचित्र PoC';

  @override
  String get profileLogout => 'लॉग आउट';

  @override
  String get contactDialogTitle => 'विश्वसनीय संपर्क जोड़ें';

  @override
  String get contactDialogNameLabel => 'संपर्क का नाम';

  @override
  String get contactDialogNameHint => 'जैसे बहन';

  @override
  String get contactDialogPhoneLabel => 'फ़ोन नंबर';

  @override
  String get contactDialogRelationLabel => 'संबंध';

  @override
  String get contactDialogRelationHint => 'माता-पिता / मित्र / भाई-बहन';

  @override
  String get contactDialogSave => 'संपर्क सहेजें';

  @override
  String get settingsSafetySectionTitle => 'सुरक्षा नेविगेशन प्राथमिकताएं';

  @override
  String get settingsSafetySectionSub =>
      'SafeRoute सुरक्षा विकल्पों का पूर्वावलोकन कैसे दिखाता है';

  @override
  String get settingsAvoidDarkTitle =>
      'रोशन और व्यावसायिक सड़कों को प्राथमिकता';

  @override
  String get settingsAvoidDarkSub =>
      'केवल UI पूर्वावलोकन (स्कोरिंग भार निश्चित रहते हैं)';

  @override
  String get settingsRequireConsentTitle =>
      'लोकेशन साझा करने से पहले सहमति आवश्यक';

  @override
  String get settingsRequireConsentSub =>
      'SOS हमेशा स्पष्ट चेकबॉक्स सहमति मांगता है';

  @override
  String get settingsShakeTitle => 'शेक-टू-ओपन SOS प्राथमिकता';

  @override
  String get settingsShakeSub =>
      'केवल पूर्वावलोकन टॉगल — हार्डवेयर शेक डिटेक्शन सक्रिय नहीं है';

  @override
  String get settingsScopeTitle => 'प्राथमिकता सीमा सूचना';

  @override
  String get settingsScopeMessage =>
      'यहां की प्राथमिकताएं केवल इस सत्र के लिए सहेजी जाती हैं। आपातकालीन SOS किसी भी लोकेशन लिंक को तैयार करने से पहले हमेशा स्पष्ट सहमति लेता है।';

  @override
  String get settingsBackendSectionTitle => 'सेवा स्थिति';

  @override
  String get settingsBackendSectionSub =>
      'लाइव सुरक्षा स्कोर, SOS और रिपोर्ट सिंक';

  @override
  String get settingsApiStatusTitle => 'कनेक्शन स्थिति';

  @override
  String get settingsStatusChecking => 'जाँच हो रही है...';

  @override
  String get settingsStatusOnline => 'ऑनलाइन';

  @override
  String get settingsStatusOffline => 'ऑफ़लाइन';

  @override
  String settingsEndpointLabel(String url) {
    return 'एंडपॉइंट: $url';
  }

  @override
  String get settingsCheckingBtn => 'जाँच हो रही है...';

  @override
  String get settingsTestConnectionBtn => 'कनेक्शन जांचें';

  @override
  String get settingsHelpSectionTitle => 'सहायता और निर्देशित अभ्यास';

  @override
  String get settingsHelpSectionSub => 'शुरुआती गाइड और सुरक्षित SOS अभ्यास';

  @override
  String get settingsGuideRowTitle => 'उपयोगकर्ता गाइड और SOS अभ्यास';

  @override
  String get settingsGuideRowSub => 'SOS अभ्यास विकल्प के साथ 9-चरणीय गाइड';

  @override
  String get settingsPracticeRowTitle => 'SOS अभ्यास मोड';

  @override
  String get settingsPracticeRowSub =>
      'नमूना डेटा के साथ सुरक्षित पूर्वाभ्यास (SMS नहीं भेजा जाता)';

  @override
  String get settingsSimulationBadge => 'पूर्वाभ्यास';

  @override
  String get settingsLabsSectionTitle => 'प्रायोगिक लैब्स';

  @override
  String get settingsLabsSectionSub =>
      'मुख्य मानचित्र से अलग रखे गए प्रोटोटाइप';

  @override
  String get settingsSatelliteTitle => 'सैटेलाइट मानचित्र PoC (MapLibre)';

  @override
  String get settingsIsolatedBadge => 'पृथक POC';

  @override
  String get settingsSatelliteDesc =>
      'मुख्य मानचित्र से अलग OpenAerialMap, Esri और OpenFreeMap लेबल का परीक्षण करता है।';

  @override
  String get settingsSatelliteBtn => 'सैटेलाइट मानचित्र PoC खोलें (MapLibre)';

  @override
  String get settingsPrivacyTitle => 'गोपनीयता और आपातकालीन सूचना';

  @override
  String get settingsPrivacyMessage =>
      'SafeRoute आपकी स्पष्ट अनुमति के बिना कभी भी लगातार GPS ट्रैक या साझा नहीं करता। तत्काल खतरे में हमेशा सीधे 112 डायल करें।';

  @override
  String get aiScreenTitle => 'सुरक्षा सहायक';

  @override
  String get aiClearChatTooltip => 'चैट साफ करें';

  @override
  String get aiConversationClearedMsg => 'इस सत्र की बातचीत साफ कर दी गई है।';

  @override
  String get aiStatusCheckingPill => 'जाँच...';

  @override
  String get aiStatusLivePill => 'लाइव AI';

  @override
  String get aiStatusOfflinePill => 'ऑफ़लाइन मार्गदर्शन';

  @override
  String get aiOfflineNotLiveBadge => 'ऑफ़लाइन मार्गदर्शन — लाइव AI नहीं';

  @override
  String get aiSafetyBannerMessage =>
      'केवल सूचनात्मक मार्गदर्शन — यह सुरक्षा की गारंटी नहीं देता, पुलिस से संपर्क नहीं करता और न ही SOS/SMS भेजता है। खतरे में 112 डायल करें।';

  @override
  String get aiNearbyToggleTitle => 'नज़दीकी सहायता खोज (सहमति से)';

  @override
  String get aiNearbyToggleOnSub =>
      'सहमति दी गई • अनुमानित GPS केवल OpenStreetMap केंद्र खोजने के लिए उपयोग होगा';

  @override
  String get aiNearbyToggleOffSub =>
      'डिफ़ॉल्ट रूप से बंद • AI को कोई लोकेशन नहीं भेजी जाती';

  @override
  String get aiConsentDialogTitle => 'नज़दीकी सहायता के लिए लोकेशन साझा करें?';

  @override
  String get aiConsentDialogBody =>
      'केवल आपकी अनुमति से, SafeRoute नज़दीकी OpenStreetMap पुलिस स्टेशन और अस्पताल देखने के लिए एक बार अनुमानित GPS पढ़ेगा।\n\n• जब तक आप चालू न करें, बंद रहेगा।\n• सटीक GPS, प्रोफ़ाइल या संपर्क नंबर Gemini को कभी नहीं भेजे जाते।\n• SafeRoute खुले होने या स्टाफ की लाइव पुष्टि नहीं कर सकता।';

  @override
  String get aiConsentKeepOff => 'बंद रखें';

  @override
  String get aiConsentAllow => 'खोज की अनुमति दें';

  @override
  String get aiGpsErrorFallback =>
      'GPS लोकेशन प्राप्त नहीं हो सकी। लोकेशन साझा करना बंद है।';

  @override
  String get aiEmptyQueryError =>
      'कृपया पहले कोई सुरक्षा या SafeRoute प्रश्न लिखें।';

  @override
  String get aiSendErrorFallback =>
      'अनुरोध पूरा नहीं हो सका। पुनः प्रयास करें या ऑफ़लाइन प्रश्न पूछें।';

  @override
  String get aiWelcomeTitle => 'नमस्ते! मैं आपका SafeRoute सुरक्षा सहायक हूँ';

  @override
  String get aiWelcomeSubChecking =>
      'जाँच हो रही है कि लाइव AI सक्रिय है या ऑफ़लाइन मार्गदर्शन...';

  @override
  String get aiWelcomeSubLive =>
      'लाइव AI तैयार है (नेटवर्क न होने पर अपने आप ऑफ़लाइन मार्गदर्शन चलेगा)।';

  @override
  String get aiWelcomeSubOffline =>
      'ऑफ़लाइन मार्गदर्शन सक्रिय है — उत्तर पूर्व-लिखित SafeRoute सहायता हैं, लाइव AI नहीं।';

  @override
  String get aiWelcomeDesc =>
      'रूट सुरक्षा स्कोर, SOS के सुरक्षित उपयोग, पैदल चलने के सुझाव या SafeRoute सुविधाओं के बारे में सरल भाषा में पूछें। चैट इतिहास केवल इसी सत्र के लिए मेमोरी में रहता है।';

  @override
  String get aiSuggestedTitle => 'सुझाए गए प्रश्न';

  @override
  String get aiChipSafetyScore => 'मेरा सुरक्षा स्कोर कैसे काम करता है?';

  @override
  String get aiChipSos => 'SOS का उपयोग कैसे करें?';

  @override
  String get aiChipNearbyHelp => 'मैं नज़दीकी सहायता कैसे खोजूँ?';

  @override
  String get aiChipTips => 'मुझे कुछ सुरक्षा सुझाव दें।';

  @override
  String get aiInputHint => 'सुरक्षा सुझाव, मार्ग या SOS के बारे में पूछें...';

  @override
  String get aiSendBtn => 'भेजें';

  @override
  String get aiVerifiedOsmTitle =>
      'सत्यापित OpenStreetMap नज़दीकी सहायता केंद्र';

  @override
  String get aiTypingText => 'SafeRoute सहायक मार्गदर्शन तैयार कर रहा है...';

  @override
  String get offlineReasonNotConfigured =>
      '(लाइव सहायक अभी उपलब्ध नहीं है; ऑफ़लाइन मार्गदर्शन दिखाया जा रहा है।)';

  @override
  String get offlineReasonTimeout =>
      '(लाइव AI का समय समाप्त हो गया; ऑफ़लाइन मार्गदर्शन दिखाया जा रहा है।)';

  @override
  String get offlineReasonRateLimited =>
      '(लाइव AI सीमा पूरी हो गई; ऑफ़लाइन मार्गदर्शन दिखाया जा रहा है।)';

  @override
  String get offlineReasonAuthError =>
      '(सर्वर पर लाइव AI क्रेडेंशियल उपलब्ध नहीं हैं; ऑफ़लाइन मार्गदर्शन दिखाया जा रहा है।)';

  @override
  String get offlineReasonBackendError =>
      '(लाइव सहायक अस्थायी रूप से उपलब्ध नहीं है; ऑफ़लाइन मार्गदर्शन दिखाया जा रहा है।)';

  @override
  String get offlineReasonNetwork =>
      '(इंटरनेट कनेक्शन नहीं मिला; ऑफ़लाइन मार्गदर्शन दिखाया जा रहा है।)';

  @override
  String get offlineReasonDefault =>
      '(लाइव AI अभी उपलब्ध नहीं है; ऑफ़लाइन मार्गदर्शन दिखाया जा रहा है।)';

  @override
  String get offlineNearbyRefusalBody =>
      'लाइव OpenStreetMap खोज अभी उपलब्ध नहीं है, इसलिए ऑफ़लाइन रहते हुए मैं किसी नज़दीकी पुलिस स्टेशन, अस्पताल, पते या समय की जांच या कल्पना नहीं कर सकता।\n\nऑनलाइन होने पर SafeRoute नज़दीकी सहायता कैसे काम करती है:\n• मानचित्र पर \"Help Points\" टैप करें (या ऊपर \"Police\" / \"Hospitals\" फ़िल्टर चुनें)।\n• नज़दीकी OpenStreetMap स्थान लोड होने तक कुछ सेकंड प्रतीक्षा करें।\n• \"All\", \"Police\" और \"Hospitals\" के बीच आसानी से बदलें।\n• मानचित्र पर देखने या दिशा-निर्देश खोलने के लिए किसी भी स्थान पर टैप करें।\n\nमहत्वपूर्ण सूचना: नाम और पते OpenStreetMap योगदानकर्ताओं से आते हैं; SafeRoute यह पुष्टि नहीं करता कि कोई केंद्र अभी खुला है या नहीं।\n\nतत्काल सहायता के लिए सीधे 112 आपातकालीन, 1091 महिला हेल्पलाइन या 108 एम्बुलेंस पर कॉल करें।';

  @override
  String get offlineSafetyScoresBody =>
      'SafeRoute मार्ग सुरक्षा स्कोर कैसे काम करते हैं (0–100 पैमाना):\nSafeRoute पाँच पारदर्शी नियम-आधारित कारकों से पैदल मार्गों की तुलना करता है (कुल भार 100%):\n1. सड़क रोशनी और दृश्यता — 25% (स्ट्रीट लाइटिंग और दिन/रात मॉडल)\n2. सामुदायिक सुरक्षा रिपोर्ट — 25% (आस-पास की हालिया उपयोगकर्ता खतरा रिपोर्ट)\n3. सड़क और क्षेत्र की विशेषताएं — 20% (फुटपाथ और शहरी गतिविधि)\n4. नज़दीकी आपातकालीन सेवाएं — 20% (पुलिस स्टेशन और अस्पतालों से दूरी)\n5. डेटा उपलब्धता और विश्वसनीयता — 10% (मानचित्र डेटा की पूर्णता)\n\nजोखिम स्तर: कम जोखिम >= 75 • मध्यम जोखिम 50–74 • उच्च जोखिम < 50।\n\nवैकल्पिक मार्ग उपयोग करना:\n• स्कोर, दूरी और समय की तुलना के लिए Route 1 (\"SAFEST\") और Route 2 (\"ALT\") कार्ड देखें।\n• सभी 5 भारित कारकों को देखने के लिए \"Factors\" पर टैप करें।\n\nमहत्वपूर्ण सीमा: ये केवल सलाहकारी अनुमान हैं; लाइव CCTV या अपराध निगरानी नहीं करते और सुरक्षा की गारंटी नहीं देते।';

  @override
  String get offlineSosBody =>
      'SafeRoute में आपातकालीन SOS कैसे काम करता है:\n• SOS टैब में बड़ा लाल \"SOS — TAP FOR HELP\" बटन दबाएं (कम से कम 1 विश्वसनीय संपर्क चुना होना चाहिए)।\n• \"Confirm Emergency SOS\" संवाद में GPS लिंक जांचें और आवश्यक सहमति बॉक्स पर टिक करें।\n• संदेश और डेमो रिकॉर्ड तैयार करने के लिए \"Confirm & Prepare Alert\" दबाएं।\n• आपका मैसेजिंग ऐप खोलने के लिए \"Open Device SMS\" दबाएं — संदेश भेजने के लिए आपको स्वयं Send दबाना होगा, या सीधे 112 / 1091 / 108 कॉल करें।\n\nमहत्वपूर्ण तथ्य:\nSafeRoute केवल SMS ड्राफ़्ट तैयार करता है — फ़ोन से संदेश भेजने के लिए आपको स्वयं Send दबाना होता है। पुलिस या 112 को स्वतः कॉल नहीं किया जाता।\n\nसुरक्षित अभ्यास के लिए SOS -> \"Start Safe SOS Simulation\" (या सेटिंग्स -> SOS अभ्यास मोड) खोलें।';

  @override
  String get offlineWomensSafetyTipsBody =>
      'सुरक्षित पैदल चलने के व्यावहारिक सुझाव:\n1. अच्छी रोशनी वाली, खुली दुकानों और लोगों की आवाजाही वाली मुख्य सड़कों को चुनें।\n2. अपने मार्ग और पहुंचने के अनुमानित समय की जानकारी कम से कम एक विश्वसनीय संपर्क को दें।\n3. आस-पास के माहौल के प्रति सजग रहें — फ़ोन की बैटरी चार्ज रखें और सुनसान जगहों पर हेडफ़ोन की आवाज़ कम रखें।\n4. यदि कोई पीछा करता हुआ लगे तो किसी खुली सार्वजनिक जगह (दुकान, फ़ार्मेसी, कैफ़े) में जाएं और सीधे किसी विश्वसनीय व्यक्ति या 112 / 1091 पर कॉल करें।\n5. चलने से पहले मानचित्र पर वैकल्पिक मार्गों की तुलना करें और प्रोफ़ाइल में विश्वसनीय संपर्क चुनकर रखें।\n\nयाद रखें: सुरक्षा सुझाव और स्कोर केवल मार्गदर्शन हैं; व्यक्तिगत सुरक्षा की गारंटी नहीं देते।';

  @override
  String get offlineGuideOverviewIntro =>
      'SafeRoute इंटरैक्टिव उपयोगकर्ता गाइड 9 मुख्य सुविधाओं को समझाता है:';

  @override
  String get offlineGuideOverviewPrompt =>
      'ऊपर दिए किसी भी विषय के बारे में पूछें (जैसे: \"5 सुरक्षा स्कोर कारक\", \"SOS कैसे काम करता है\", \"सामुदायिक रिपोर्ट\", या \"रात में सुरक्षा सुझाव\")।';

  @override
  String get offlineGeneralIntro =>
      'मैं ऑफ़लाइन रहकर SafeRoute प्रश्नों, सुरक्षा स्कोर, SOS चरणों और सुरक्षा सुझावों में मदद कर सकता हूँ!';

  @override
  String get guideHomeTitle => 'होम डैशबोर्ड';

  @override
  String get guideHomeSubtitle =>
      'नेविगेशन टूल्स, बैकएंड स्थिति और SOS तक पहुंचने का शुरुआती स्थान।';

  @override
  String get guideHomeBody =>
      'होम डैशबोर्ड\nहोम टैब साफ़ और सरल दृश्य देता है। यहां से आप गंतव्य खोज, नज़दीकी सहायता, सामुदायिक रिपोर्ट, API स्थिति और SOS सीधे खोल सकते हैं।\n\nचरण:\n• ऊपर दाईं ओर \"API Connected\" या \"API Offline\" स्थिति जांचें।\n• पैदल मार्ग योजना के लिए \"Search safe destination...\" पर टैप करें।\n• त्वरित शॉर्टकट के लिए 4 सुविधा कार्ड और सेटिंग्स गियर का उपयोग करें।\n\nनोट: लॉगिन और प्रोफ़ाइल विवरण डिवाइस पर स्थानीय डेमो मोड में चलते हैं।';

  @override
  String get guideMapTitle => 'मानचित्र और वर्तमान लोकेशन';

  @override
  String get guideMapSubtitle =>
      'OpenStreetMap सड़कें देखें और सुरक्षित रूप से लाइव GPS प्राप्त करें।';

  @override
  String get guideMapBody =>
      'मानचित्र और वर्तमान लोकेशन\nSafeRoute आपके स्थान के आस-पास OpenStreetMap मानचित्र दिखाता है। GPS केवल नेविगेशन, रिपोर्ट या SOS के समय मांगा जाता है — बैकग्राउंड में लगातार ट्रैक नहीं किया जाता।\n\nचरण:\n• अनुमति मिलने पर नीचे कार्ड में ACQUIRED निर्देशांक और सटीकता देखें।\n• ज़ूम और री-सेंटर करने के लिए दाईं ओर के फ्लोटिंग बटन उपयोग करें।';

  @override
  String get guideSearchTitle => 'गंतव्य खोज';

  @override
  String get guideSearchSubtitle =>
      'चलने से पहले प्रमुख स्थान, बस स्टॉप और सड़कें खोजें।';

  @override
  String get guideSearchBody =>
      'गंतव्य खोज\nमानचित्र के शीर्ष खोज बार में गंतव्य लिखें। OpenStreetMap Nominatim से सुझाव अपने आप दिखाई देंगे।\n\nचरण:\n• सड़क या लैंडमार्क का नाम टाइप करें और सूची से चुनें।\n• नया स्थान खोजने के लिए Clear (\"X\") पर टैप करें।\n\nनोट: सार्वजनिक Nominatim सर्वर पर अनुरोध दर सीमित होती है।';

  @override
  String get guideRoutesTitle => 'पैदल मार्ग निर्माण';

  @override
  String get guideRoutesSubtitle =>
      'अपनी लाइव GPS स्थिति से व्यावहारिक पैदल मार्ग बनाएं।';

  @override
  String get guideRoutesBody =>
      'पैदल मार्ग निर्माण\nGPS सक्रिय होने पर गंतव्य चुनते ही SafeRoute OpenStreetMap OSRM से पैदल मार्ग, दूरी और समय निकालता है।\n\nचरण:\n• सुनिश्चित करें कि GPS ACQUIRED दिखा रहा है।\n• चयनित मार्ग के लिए दूरी और पैदल समय टाइल्स देखें।\n\nनोट: वास्तविक सड़क संकेतों और पैदल पथों का हमेशा पालन करें।';

  @override
  String get guideSafetyScoresTitle => 'वैकल्पिक मार्ग और सुरक्षा स्कोर';

  @override
  String get guideSafetyScoresSubtitle =>
      '0–100 पारदर्शी अनुमानों के साथ वैकल्पिक पैदल मार्ग तुलना करें।';

  @override
  String get guideReportsTitle => 'सामुदायिक खतरा रिपोर्ट';

  @override
  String get guideReportsSubtitle =>
      'नज़दीकी खतरा सूचनाएं देखें और गुमनाम रिपोर्ट सबमिट करें।';

  @override
  String get guideReportsBody =>
      'सामुदायिक खतरा रिपोर्ट\nयात्री टूटी स्ट्रीटलाइट या अंधेरी सड़क जैसी रिपोर्ट देख सकते हैं और अपनी वर्तमान लोकेशन पर गुमनाम सूचना दर्ज कर सकते हैं।\n\nचरण:\n• विवरण देखने के लिए \"Reports\" फ़िल्टर या मार्कर पर टैप करें।\n• नई रिपोर्ट के लिए \"Report\" दबाएं और श्रेणी चुनकर सबमिट करें।\n\nनोट: ये रिपोर्ट उपयोगकर्ता-जनित व असत्यापित हैं और पुलिस को स्वतः नहीं भेजी जातीं।';

  @override
  String get guideNearbyHelpTitle => 'नज़दीकी पुलिस स्टेशन और अस्पताल';

  @override
  String get guideNearbyHelpSubtitle =>
      'वास्तविक OpenStreetMap सार्वजनिक सहायता स्थान और पैदल दिशाएं खोजें।';

  @override
  String get guideProfileTitle => 'प्रोफ़ाइल और विश्वसनीय संपर्क';

  @override
  String get guideProfileSubtitle =>
      'SOS अलर्ट तैयार करते समय शामिल होने वाले विश्वसनीय लोगों को प्रबंधित करें।';

  @override
  String get guideProfileBody =>
      'प्रोफ़ाइल और विश्वसनीय संपर्क\nआपकी प्रोफ़ाइल स्क्रीन में विश्वसनीय आपातकालीन संपर्क सूची रहती है।\n\nचरण:\n• नीचे दाईं ओर प्रोफ़ाइल टैब खोलें।\n• SOS के लिए संपर्क चुनें या \"Add Contact\" से नया संपर्क जोड़ें।\n\nनोट: डेमो प्रोफ़ाइल विवरण केवल स्थानीय डिवाइस पर रहते हैं।';

  @override
  String get guideSosTitle => 'आपातकालीन SOS प्रक्रिया';

  @override
  String get guideSosSubtitle =>
      'सहमति-आधारित अलर्ट तैयारी, मैनुअल SMS हैंडऑफ़ और हेल्पलाइन डायलर।';

  @override
  String get navHome => 'होम';

  @override
  String get navMap => 'मानचित्र';

  @override
  String get navSos => 'SOS';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get commonClose => 'बंद करें';

  @override
  String get commonRetry => 'पुनः प्रयास करें';

  @override
  String get commonBack => 'पीछे';

  @override
  String get commonNext => 'अगला';

  @override
  String get commonPrevious => 'पिछला';

  @override
  String get commonFinish => 'समाप्त';

  @override
  String get commonClear => 'साफ़ करें';

  @override
  String get commonUpdate => 'अपडेट करें';

  @override
  String get mapScreenTitle => 'सुरक्षा नेविगेशन मानचित्र';

  @override
  String get mapRefreshGpsTooltip => 'GPS स्थिति रीफ़्रेश करें';

  @override
  String get mapZoomInTooltip => 'ज़ूम इन';

  @override
  String get mapZoomOutTooltip => 'ज़ूम आउट';

  @override
  String get mapRecenterTooltip => 'मेरी स्थिति पर केंद्रित करें';

  @override
  String get mapSearchHint => 'गंतव्य खोजें (जैसे Central Station)...';

  @override
  String get mapFilterAll => 'सभी';

  @override
  String get mapFilterRoutes => 'मार्ग';

  @override
  String get mapFilterReports => 'रिपोर्ट';

  @override
  String get mapFilterHelpPoints => 'मदद केंद्र';

  @override
  String get mapFilterPolice => 'पुलिस';

  @override
  String get mapFilterHospitals => 'अस्पताल';

  @override
  String get mapNoMatchesFound =>
      'कोई मिलता-जुलता गंतव्य नहीं मिला। कोई अन्य स्थान या सड़क खोजें।';

  @override
  String get mapDetectGpsFirst =>
      'पैदल मार्ग बनाने के लिए पहले अपनी वर्तमान GPS स्थिति प्राप्त करें।';

  @override
  String get mapCenteredGpsMsg =>
      'मानचित्र आपकी वर्तमान GPS स्थिति पर केंद्रित किया गया।';

  @override
  String get mapSelectDestCompareMsg =>
      'वैकल्पिक सुरक्षित मार्गों की तुलना करने के लिए ऊपर गंतव्य चुनें।';

  @override
  String get mapActionReport => 'रिपोर्ट करें';

  @override
  String get mapActionReports => 'रिपोर्ट';

  @override
  String get mapActionHelpPoints => 'मदद केंद्र';

  @override
  String mapReportSubmittedMsg(String category) {
    return 'सामुदायिक रिपोर्ट ($category) सबमिट हुई — असत्यापित।';
  }

  @override
  String mapStatusUpdatedMsg(String status) {
    return 'रिपोर्ट स्थिति $status पर अपडेट की गई।';
  }

  @override
  String get mapDirectionsErrorMsg => 'कोई ब्राउज़र या मैप ऐप उपलब्ध नहीं है।';

  @override
  String get mapCopyLink => 'लिंक कॉपी करें';

  @override
  String mapRouteToLabel(String destination) {
    return '$destination का मार्ग';
  }

  @override
  String get mapSelectedDestination => 'चयनित गंतव्य';

  @override
  String get mapGeneratingRoutes =>
      'पैदल मार्ग बनाए जा रहे हैं और सुरक्षा स्कोर की तुलना हो रही है...';

  @override
  String get mapMetricDistance => 'दूरी';

  @override
  String get mapMetricWalkTime => 'पैदल समय';

  @override
  String get mapOsrmMultiRoute => 'एकाधिक मार्ग';

  @override
  String get mapRouteCalcViaOsrm =>
      'OpenStreetMap द्वारा पैदल मार्ग गणना की गई';

  @override
  String get mapFitMap => 'मैप फ़िट करें';

  @override
  String get mapClearRoutes => 'मार्ग हटाएं';

  @override
  String get mapCalculateCompare => 'मार्गों की तुलना हो रही है...';

  @override
  String get mapCompareSafeRoutes => 'सुरक्षित मार्गों की तुलना करें';

  @override
  String mapRoutesAvailable(int count) {
    return '$count पैदल मार्ग उपलब्ध';
  }

  @override
  String get mapCompareSafestHint =>
      'नीचे विकल्पों की तुलना करें — सबसे सुरक्षित मार्ग चयनित है';

  @override
  String get mapCalculatingScores => 'सुरक्षा स्कोर की गणना हो रही है...';

  @override
  String mapCompareRoutesTitle(int count) {
    return 'पैदल मार्गों की तुलना ($count)';
  }

  @override
  String mapRouteNumber(int index) {
    return 'मार्ग $index';
  }

  @override
  String get mapBadgeSafest => 'सबसे सुरक्षित';

  @override
  String get mapBadgeAlt => 'वैकल्पिक';

  @override
  String get mapScoringProgress => 'गणना हो रही है...';

  @override
  String get mapRecommendedBannerTitle => 'अनुशंसित सुरक्षित मार्ग';

  @override
  String get mapAlternativeBannerTitle => 'वैकल्पिक मार्ग चयनित';

  @override
  String get mapSwitchToSafest => 'सबसे सुरक्षित चुनें';

  @override
  String mapRouteSafetyIndex(String routeName) {
    return '$routeName सुरक्षा सूचकांक';
  }

  @override
  String mapScoreOutOf100(int score) {
    return 'स्कोर: $score/100';
  }

  @override
  String get mapOfflineEstimate => 'ऑफ़लाइन अनुमान';

  @override
  String get mapHideFactors => 'छुपाएं';

  @override
  String get mapShowFactors => 'कारक';

  @override
  String get mapFactorContributionsHeading => 'सुरक्षा कारक योगदान';

  @override
  String get mapSafetyTipsHeading => 'इस मार्ग के लिए सुरक्षा सुझाव';

  @override
  String get mapSafetyNoticeTitle => 'सुरक्षा सलाह और डेटा सूचना';

  @override
  String mapRecommendationReasonPrefix(String reason) {
    return 'कारण: $reason';
  }

  @override
  String mapRecReasonFormatted(int score, String risk, int lighting) {
    return 'सुरक्षा के लिए अनुशंसित: उच्चतम सुरक्षा स्कोर ($score/100, $risk), बेहतर स्ट्रीट लाइटिंग ($lighting/100) और पैदल मार्ग सुविधा।';
  }

  @override
  String mapAltReasonFormatted(int score, int diff) {
    return 'वैकल्पिक मार्ग विकल्प ($score/100 सुरक्षा स्कोर, अनुशंसित मार्ग से $diff अंक कम)।';
  }

  @override
  String mapWeightTag(int percent) {
    return '$percent% भार';
  }

  @override
  String get factorLightingName => 'स्ट्रीट लाइटिंग और दृश्यता';

  @override
  String get factorReportsName => 'सामुदायिक सुरक्षा रिपोर्ट';

  @override
  String get factorRoadName => 'सड़क और क्षेत्र की विशेषताएं';

  @override
  String get factorEmergencyName => 'नज़दीकी आपातकालीन सेवाएं';

  @override
  String get factorReliabilityName => 'डेटा कवरेज और विश्वसनीयता';

  @override
  String get factorLightingDayDetail =>
      'स्पष्ट दृश्यता के साथ दिन के समय का पैदल मार्ग।';

  @override
  String get factorLightingNightDetail =>
      'कम परिवेशीय रोशनी के साथ रात्रि मार्ग अनुमान।';

  @override
  String get factorReportsDetail =>
      'पैदल मार्ग के लिए सिम्युलेटेड और असत्यापित सामुदायिक रिपोर्ट आधार।';

  @override
  String get factorRoadDetail =>
      'मार्ग पैदल पथों और निर्धारित फुटपाथों का अनुसरण करता है।';

  @override
  String get factorEmergencyDetail =>
      'नज़दीकी पुलिस और स्वास्थ्य केंद्रों से मानक दूरी।';

  @override
  String get factorReliabilityDetail =>
      'बैकएंड अनुपलब्ध होने पर स्थानीय ऑफ़लाइन स्कोरिंग अनुमान।';

  @override
  String get riskLow => 'कम जोखिम';

  @override
  String get riskMedium => 'मध्यम जोखिम';

  @override
  String get riskHigh => 'उच्च जोखिम';

  @override
  String get safetyDefaultDisclaimer =>
      'सुरक्षा स्कोर केवल सूचनात्मक अनुमान हैं और व्यक्तिगत सुरक्षा की गारंटी नहीं देते। हमेशा सतर्क रहें।';

  @override
  String get safetyDefaultDataNotice =>
      'मार्ग तुलना प्रदर्शन के लिए OpenStreetMap सुविधाओं और सिम्युलेटेड सामुदायिक रिपोर्ट का उपयोग करती है।';

  @override
  String get safetyTipNight =>
      'अच्छी रोशनी वाली मुख्य सड़कों का उपयोग करें और अंधेरी गलियों से बचें।';

  @override
  String get safetyTipContacts =>
      'अपनी संभावित पहुँचने की जानकारी किसी विश्वसनीय संपर्क को बताकर रखें।';

  @override
  String get safetyTipVigilant =>
      'सतर्क रहें, नॉइज़-कैंसलिंग हेडफ़ोन से बचें और फ़ोन हाथ में रखें।';

  @override
  String get safetyTipSosReady =>
      'आवश्यकता पड़ने पर तुरंत उपयोग के लिए SafeRoute SOS बटन तैयार रखें।';

  @override
  String get mapYourLocation => 'आपकी लाइव स्थिति';

  @override
  String get mapAcquiringGps => 'GPS स्थिति प्राप्त की जा रही है...';

  @override
  String get mapStatusAcquired => 'प्राप्त';

  @override
  String get mapStatusPending => 'प्रतीक्षारत';

  @override
  String mapCoordsAccuracy(String lat, String lng, int acc) {
    return 'अक्षांश: $lat, देशांतर: $lng • सटीकता ±${acc}m';
  }

  @override
  String get mapWaitingGpsFix => 'GPS सिग्नल की प्रतीक्षा है...';

  @override
  String get mapOsmAttribution => 'OpenStreetMap';

  @override
  String get mapOpenDirections => 'दिशा खोलें';

  @override
  String get mapAllHelpPoints => 'सभी मदद केंद्र';

  @override
  String get mapEnableGps => 'GPS चालू करें';

  @override
  String get mapAppSettings => 'ऐप सेटिंग्स';

  @override
  String get mapRetryLocation => 'पुनः प्रयास';

  @override
  String get locationDisabledError =>
      'आपके डिवाइस पर लोकेशन सेवाएं (GPS) बंद हैं। कृपया GPS चालू करें।';

  @override
  String get locationDeniedError =>
      'लोकेशन अनुमति अस्वीकार की गई। लाइव स्थिति के लिए SafeRoute को GPS एक्सेस चाहिए।';

  @override
  String get locationDeniedForeverError =>
      'सेटिंग्स में लोकेशन अनुमति स्थायी रूप से बंद है। कृपया ऐप सेटिंग्स में अनुमति दें।';

  @override
  String get geocodingRateLimitError =>
      'खोज सीमा पूरी हो गई। कृपया थोड़ी देर बाद पुनः प्रयास करें।';

  @override
  String get geocodingOfflineError =>
      'इंटरनेट कनेक्शन नहीं है। गंतव्य खोजने के लिए नेटवर्क जांचें।';

  @override
  String get geocodingTimeoutError =>
      'गंतव्य खोज का समय समाप्त हो गया। कृपया पुनः प्रयास करें।';

  @override
  String get geocodingUnexpectedError =>
      'खोज सेवा से अप्रत्याशित उत्तर प्राप्त हुआ।';

  @override
  String get routingNoRouteError =>
      'चयनित स्थानों के बीच कोई पैदल मार्ग नहीं मिला।';

  @override
  String get routingOfflineError =>
      'इंटरनेट कनेक्शन नहीं है। पैदल मार्ग बनाने के लिए नेटवर्क जांचें।';

  @override
  String get routingTimeoutError =>
      'मार्ग गणना का समय समाप्त हो गया। कृपया पुनः प्रयास करें।';

  @override
  String get routingServiceError =>
      'अभी पैदल मार्ग की गणना नहीं हो सकी। कोई अन्य गंतव्य चुनें।';

  @override
  String get reportCatStreetlight => 'खराब स्ट्रीटलाइट';

  @override
  String get reportCatDarkRoad => 'अंधेरी सड़क';

  @override
  String get reportCatHarassment => 'उत्पीड़न की चिंता';

  @override
  String get reportCatSuspicious => 'संदिग्ध गतिविधि';

  @override
  String get reportCatObstruction => 'सड़क में अवरोध';

  @override
  String get reportCatOther => 'अन्य';

  @override
  String get reportStatusPending => 'लंबित';

  @override
  String get reportStatusReviewed => 'समीक्षित';

  @override
  String get reportStatusResolved => 'सुलझाया गया';

  @override
  String get reportUnverifiedBadge => 'समुदाय द्वारा सबमिट (असत्यापित)';

  @override
  String get reportDemoSampleBadge => 'डेमो नमूना';

  @override
  String get reportOlderBadge => 'पुराना (>48घंटे)';

  @override
  String get reportNoDescription => 'कोई अतिरिक्त विवरण नहीं दिया गया।';

  @override
  String reportReportedAt(String time) {
    return 'रिपोर्ट समय: $time';
  }

  @override
  String reportCoordinatesLabel(String lat, String lng) {
    return 'निर्देशांक: $lat, $lng';
  }

  @override
  String get reportModeratorReview => 'मॉडरेटर समीक्षा';

  @override
  String get reportModerateTitle => 'रिपोर्ट स्थिति बदलें';

  @override
  String get reportModerateDesc =>
      'अनधिकृत बदलाव रोकने के लिए स्थिति बदलने हेतु मॉडरेटर कुंजी आवश्यक है।';

  @override
  String get reportStatusFieldLabel => 'रिपोर्ट स्थिति';

  @override
  String get reportModeratorKeyLabel => 'मॉडरेटर प्राधिकरण कुंजी';

  @override
  String get reportModeratorKeyHint => 'मॉडरेटर कुंजी दर्ज करें';

  @override
  String get reportModeratorAuthError =>
      'मॉडरेटर प्रमाणीकरण विफल। मान्य कुंजी आवश्यक है।';

  @override
  String get reportsSheetTitle => 'सामुदायिक सुरक्षा रिपोर्ट';

  @override
  String reportsSheetCount(int count) {
    return '$count नज़दीकी रिपोर्ट';
  }

  @override
  String get reportsRefreshTooltip => 'रिपोर्ट रीफ़्रेश करें';

  @override
  String get reportsEmptyTitle =>
      'पास में कोई सक्रिय सामुदायिक रिपोर्ट नहीं है।';

  @override
  String get reportsEmptySub =>
      'रिपोर्ट उपयोगकर्ताओं द्वारा सबमिट की जाती हैं और स्वतः समाप्त हो जाती हैं।';

  @override
  String get reportsSubmitBtn => 'रिपोर्ट सबमिट करें';

  @override
  String get reportsDefaultDisclaimer =>
      'सामुदायिक रिपोर्ट असत्यापित हैं, स्वतः समाप्त होती हैं, और पुलिस को नहीं भेजी जातीं।';

  @override
  String get reportDialogTitle => 'सुरक्षा चिंता रिपोर्ट करें';

  @override
  String get reportRequestingGps => 'GPS अनुमति और लोकेशन का अनुरोध...';

  @override
  String reportLocationCoords(String lat, String lng) {
    return 'रिपोर्ट स्थान: $lat, $lng';
  }

  @override
  String get reportGpsRequired => 'GPS स्थान आवश्यक';

  @override
  String get reportRetryGps => 'GPS पुनः प्रयास';

  @override
  String get reportGpsSettings => 'GPS सेटिंग्स';

  @override
  String get reportSelectCategory => 'श्रेणी चुनें';

  @override
  String get reportDescLabel => 'वैकल्पिक विवरण';

  @override
  String get reportDescHint =>
      'समस्या संक्षेप में लिखें (व्यक्तिगत जानकारी न लिखें)';

  @override
  String get reportAnonymousNotice =>
      'बिना आपके नाम या फ़ोन नंबर के गुमनाम रूप से सबमिट। रिपोर्ट असत्यापित हैं और पुलिस को स्वतः नहीं भेजी जातीं।';

  @override
  String get reportSubmitButton => 'रिपोर्ट सबमिट करें';

  @override
  String reportDuplicateError(String category, int meters) {
    return 'पिछले 30 मिनट में पास ही ($metersमी दूर) \'$category\' रिपोर्ट पहले ही सबमिट की जा चुकी है।';
  }

  @override
  String get helpSheetTitle => 'नज़दीकी मदद केंद्र (OpenStreetMap)';

  @override
  String helpSheetCount(int count) {
    return '$count नज़दीकी स्थान दिखाए गए';
  }

  @override
  String get helpSheetGpsNeeded => 'नज़दीकी खोज के लिए GPS स्थान आवश्यक है';

  @override
  String get helpRefreshTooltip => 'मदद केंद्र रीफ़्रेश करें';

  @override
  String get helpGpsRequiredMsg =>
      'नज़दीकी पुलिस स्टेशन और अस्पताल खोजने के लिए GPS अनुमति आवश्यक है।';

  @override
  String get helpFetchingMsg =>
      'वास्तविक OpenStreetMap स्थान प्राप्त किए जा रहे हैं...';

  @override
  String get helpOsmUnavailableMsg => 'OpenStreetMap डेटा उपलब्ध नहीं है।';

  @override
  String get helpNoneFoundMsg =>
      'इस स्थान के पास OpenStreetMap में कोई पुलिस स्टेशन या अस्पताल नहीं मिला।';

  @override
  String get helpSourceNoticeDefault =>
      'स्थान OpenStreetMap योगदानकर्ताओं से प्राप्त हैं। SafeRoute पुष्टि नहीं कर सकता कि कोई केंद्र अभी खुला है या नहीं।';

  @override
  String get helpCatPoliceStation => 'पुलिस स्टेशन';

  @override
  String get helpCatHospital => 'अस्पताल';

  @override
  String distanceMetersAway(int meters) {
    return '$meters मी दूर';
  }

  @override
  String distanceKmAway(String km) {
    return '$km कि.मी दूर';
  }

  @override
  String routeDistanceMeters(int meters) {
    return '$meters मी';
  }

  @override
  String routeDistanceKm(String km) {
    return '$km कि.मी';
  }

  @override
  String get routeTimeLessOneMin => '< 1 मिनट';

  @override
  String routeTimeMins(int mins) {
    return '$mins मिनट';
  }

  @override
  String routeTimeHr(int hours) {
    return '$hours घंटे';
  }

  @override
  String routeTimeHrMin(int hours, int mins) {
    return '$hours घंटे $mins मिनट';
  }

  @override
  String get sosAppBarTitle => 'आपातकालीन SOS केंद्र';

  @override
  String get sosHotlinesTitle => 'राष्ट्रीय आपातकालीन हेल्पलाइन';

  @override
  String get sosHotlinesSub =>
      'पुष्टि के बाद फ़ोन डायलर खोलता है (स्वतः कॉल नहीं करता)';

  @override
  String get sosHotlineEmergency => 'राष्ट्रीय आपातकाल';

  @override
  String get sosHotlineWomen => 'महिला हेल्पलाइन';

  @override
  String get sosHotlineAmbulance => 'एम्बुलेंस';

  @override
  String get sosSafeguardsTitle => 'गोपनीयता और आपातकालीन सुरक्षा';

  @override
  String get sosSafeguardsBody =>
      'SafeRoute पृष्ठभूमि में आपका GPS ट्रैक नहीं करता और न ही स्वतः SMS भेजता या 112 पर कॉल करता है। Open Device SMS का उपयोग करते समय संदेश जांचकर स्वयं Send दबाएं।';

  @override
  String get sosStatusReady => 'तैयार';

  @override
  String get sosStatusPending => 'प्रतीक्षारत';

  @override
  String get sosStatusDemoOnly => 'केवल डेमो';

  @override
  String get sosStatusSent => 'हैंडऑफ़ पूर्ण';

  @override
  String get sosStatusFailed => 'विफल';

  @override
  String get sosStatusCancelled => 'रद्द';

  @override
  String get sosStatusStopped => 'रोका गया';

  @override
  String sosBannerIdle(int count) {
    return 'गोपनीयता सुरक्षित: GPS केवल तब मांगा जाता है जब आप SOS दबाते हैं ($count संपर्क चयनित)।';
  }

  @override
  String get sosBannerPending =>
      'प्रतीक्षारत: GPS प्राप्त किया जा रहा है या SOS अलर्ट तैयार हो रहा है...';

  @override
  String get sosBannerDemoOnly =>
      'केवल डेमो: अलर्ट बैकएंड पर दर्ज हुआ। नीचे Open Device SMS दबाएं और SMS ऐप में स्वयं Send दबाएं।';

  @override
  String get sosBannerSent =>
      'डिवाइस मैसेजिंग ऐप में खोला गया। अपने ऐप में Send दबाकर पुष्टि करें।';

  @override
  String get sosBannerFailed =>
      'सर्वर उपलब्ध नहीं है। SMS या शेयर करने के लिए अलर्ट और Google Maps लिंक स्थानीय रूप से तैयार हैं।';

  @override
  String get sosBannerCancelled =>
      'रद्द किया गया: कोई अलर्ट नहीं भेजा गया और लोकेशन साझा नहीं हुई।';

  @override
  String get sosBannerStopped =>
      'रोका गया: SOS अलर्ट समाप्त हुआ और लोकेशन साझा बंद है।';

  @override
  String get sosSirenArmed => 'सायरन संकेतक सक्रिय';

  @override
  String get sosGpsWarningBadge => 'GPS चेतावनी';

  @override
  String get sosTapForHelpBadge => 'मदद के लिए टैप करें';

  @override
  String get sosTriggerAcquiringGps => 'GPS प्राप्त हो रहा है...';

  @override
  String get sosTriggerPreparing => 'तैयार हो रहा है...';

  @override
  String get sosHeroTitle => 'SOS अलर्ट तैयार करने के लिए टैप करें';

  @override
  String get sosHeroSubtitle =>
      'GPS साझा करने या SMS खोलने से पहले आपकी स्पष्ट सहमति आवश्यक है।';

  @override
  String get sosTriggerSemantics => 'आपातकालीन SOS पुष्टि प्रक्रिया शुरू करें';

  @override
  String get sosPendingGpsCard =>
      'प्रतीक्षारत: GPS अनुमति और वर्तमान स्थान का अनुरोध...';

  @override
  String get sosNeedContactSnack =>
      'SOS सक्रिय करने से पहले कम से कम 1 विश्वसनीय संपर्क चुनें या जोड़ें।';

  @override
  String get sosPracticeCardTitle => 'सुरक्षित रूप से SOS अभ्यास करें';

  @override
  String get sosPracticeBadge => 'अभ्यास मोड';

  @override
  String get sosPracticeCardDesc =>
      'नमूना संपर्कों और नमूना GPS निर्देशांक के साथ हर SOS चरण का अभ्यास करें। अभ्यास मोड कभी SMS नहीं भेजता या कॉल नहीं करता।';

  @override
  String get sosStartPracticeBtn => 'सुरक्षित SOS सिमुलेशन शुरू करें';

  @override
  String get sosPreparedMessageHeading => 'तैयार SOS संदेश';

  @override
  String sosOpenMapLinkLabel(String url) {
    return 'मानचित्र लिंक खोलें: $url';
  }

  @override
  String get sosContactStatusesHeading => 'संपर्क वितरण स्थिति';

  @override
  String get sosHandoffSectionHeading =>
      'उपयोगकर्ता-पुष्ट संदेश (ऐप में SEND दबाएं)';

  @override
  String get sosOpenSmsBtn => 'डिवाइस SMS खोलें';

  @override
  String get sosShareAppsBtn => 'ऐप्स से साझा करें';

  @override
  String get sosCopyAlertBtn => 'अलर्ट कॉपी करें';

  @override
  String get sosStopCancelBtn => 'सक्रिय अलर्ट रोकें / रद्द करें';

  @override
  String get sosCopiedSnack =>
      'SOS संदेश और लोकेशन लिंक क्लिपबोर्ड पर कॉपी हो गए।';

  @override
  String get sosNoSmsSnack =>
      'इस डिवाइस पर कोई SMS ऐप उपलब्ध नहीं है। नीचे ऐप्स से साझा करें या कॉपी करें का उपयोग करें।';

  @override
  String get sosContactsTitle => 'विश्वसनीय आपातकालीन संपर्क';

  @override
  String get sosContactsAddFirstSub =>
      'SOS सक्रिय करने के लिए कम से कम 1 संपर्क चुनें या जोड़ें';

  @override
  String sosContactsSelectedSub(int selected, int total) {
    return 'SOS के लिए $total में से $selected चयनित';
  }

  @override
  String get sosAddBtn => 'जोड़ें';

  @override
  String get sosNoContactsBanner =>
      'कोई विश्वसनीय संपर्क नहीं जोड़ा गया। ऊपर \"जोड़ें\" दबाकर जोड़ें।';

  @override
  String get sosOptionsTitle => 'SOS और गोपनीयता विकल्प';

  @override
  String get sosSirenToggleTitle => 'दृश्य सायरन संकेतक';

  @override
  String get sosSirenToggleSub =>
      'इस स्क्रीन पर उच्च-दृश्यता चेतावनी पट्टी (केवल स्क्रीन दृश्य)';

  @override
  String get sosSirenActivatedSnack =>
      'स्क्रीन पर दृश्य सायरन संकेतक सक्रिय किया गया।';

  @override
  String get sosSirenMutedSnack => 'चेतावनी सायरन बंद किया गया।';

  @override
  String get sosIncludeGpsToggleTitle => 'पुष्टि के बाद GPS लिंक जोड़ें';

  @override
  String get sosIncludeGpsToggleSub =>
      'केवल SOS टैप पर GPS मांगता है; साझा करने हेतु सहमति आवश्यक';

  @override
  String get sosConfirmDialogTitle => 'आपातकालीन SOS की पुष्टि करें';

  @override
  String get sosConfirmPendingBadge =>
      'पुष्टि प्रतीक्षित — अभी कुछ भी नहीं भेजा गया';

  @override
  String sosConfirmGpsReadyCoords(String lat, String lng) {
    return 'GPS स्थान तैयार ($lat, $lng)';
  }

  @override
  String get sosConfirmGpsUnavailable => 'GPS स्थान अनुपलब्ध';

  @override
  String get sosConfirmCouldNotAcquire => 'लाइव स्थान प्राप्त नहीं हो सका।';

  @override
  String sosConfirmMapsLinkLabel(String url) {
    return 'मानचित्र लिंक: $url';
  }

  @override
  String get sosConfirmGpsWillNotAttach =>
      'नीचे टिक न करने पर GPS लिंक नहीं जोड़ा जाएगा।';

  @override
  String sosConfirmSelectedContacts(int count, String summary) {
    return 'चयनित संपर्क ($count): $summary';
  }

  @override
  String get sosConfirmPreparedHeading => 'तैयार आपातकालीन संदेश';

  @override
  String get sosConfirmNoteLabel => 'वैकल्पिक स्थिति नोट';

  @override
  String get sosConfirmNoteHint => 'जैसे MG Road मेट्रो गेट के पास चल रही हूँ';

  @override
  String get sosConfirmIncludeGpsCheckbox =>
      'मेरे GPS निर्देशांक और Google Maps लिंक शामिल करें';

  @override
  String get sosConfirmNoGpsCheckbox =>
      'GPS उपलब्ध नहीं — निर्देशांकों के बिना अलर्ट तैयार किया जाएगा';

  @override
  String get sosConfirmConsentCheckbox =>
      'मैं चयनित विश्वसनीय संपर्कों के साथ यह SOS अलर्ट साझा करने की स्पष्ट सहमति देती हूँ।';

  @override
  String get sosConfirmManualNotice =>
      'सूचना: SMS स्वतः नहीं भेजा जाता (अपने SMS ऐप में Send दबाएं)। पुलिस/112 से स्वतः संपर्क नहीं किया जाता।';

  @override
  String get sosConfirmCancelBtn => 'SOS रद्द करें';

  @override
  String get sosConfirmProceedBtn => 'पुष्टि करें और अलर्ट तैयार करें';

  @override
  String sosDialerTitle(String number, String label) {
    return '$number ($label) पर कॉल करें?';
  }

  @override
  String sosDialerBody(String number) {
    return 'SafeRoute $number के साथ आपका फ़ोन डायलर खोलेगा। SafeRoute कभी स्वतः कॉल नहीं करता।';
  }

  @override
  String get sosDialerOpenBtn => 'डायलर खोलें';

  @override
  String sosDialerFailedSnack(String number) {
    return 'इस डिवाइस पर $number के लिए फ़ोन डायलर नहीं खोला जा सका।';
  }

  @override
  String get sosStatusLabelCancelled => 'उपयोगकर्ता द्वारा रद्द';

  @override
  String get sosStatusLabelStopped => 'उपयोगकर्ता द्वारा रोका गया';

  @override
  String get sosStatusLabelPending =>
      'प्रतीक्षारत — SafeRoute सेवा से संपर्क हो रहा है...';

  @override
  String get sosStatusLabelFailedLocal =>
      'सर्वर अनुपलब्ध (स्थानीय रूप से तैयार)';

  @override
  String sosStatusLabelHandedOff(String channel) {
    return '$channel को सौंपा गया (उपयोगकर्ता द्वारा पुष्ट)';
  }

  @override
  String get sosCancelledNotice =>
      'SOS सक्रियण रद्द किया गया। कोई लोकेशन साझा नहीं हुई और कोई अलर्ट नहीं भेजा गया।';

  @override
  String get sosCancelledBeforeConfirmNotice =>
      'पुष्टि से पहले SOS रद्द किया गया। कुछ भी भेजा या साझा नहीं किया गया।';

  @override
  String get sosPreparingBackendNotice =>
      'SafeRoute बैकएंड के साथ अलर्ट तैयार हो रहा है...';

  @override
  String get sosNoticeDemoOnly =>
      'केवल डेमो: संपर्कों को भेजने के लिए नीचे डिवाइस SMS या साझा करें का उपयोग करें।';

  @override
  String sosNoticeFailedLocal(String errorDetails) {
    return 'बैकएंड से भेजना विफल ($errorDetails)। आपका अलर्ट और Google Maps लिंक नीचे तैयार हैं — \"डिवाइस SMS खोलें\" या \"ऐप्स से साझा करें\" दबाएं।';
  }

  @override
  String get sosNoticeStopped =>
      'SOS अलर्ट रोका गया। कोई पृष्ठभूमि लोकेशन ट्रैकिंग सक्रिय नहीं है।';

  @override
  String get sosNoticeCancelled =>
      'SOS अलर्ट रद्द किया गया। कोई भी अलर्ट स्वतः नहीं भेजा गया।';

  @override
  String sosNoticeHandedOff(String channel) {
    return 'तैयार अलर्ट $channel में खोला गया। अपने ऐप में Send दबाएं। पुलिस/112 को स्वतः सूचित नहीं किया जाता।';
  }

  @override
  String sosSmsLead(String userName) {
    return '$userName की ओर से आपातकालीन SOS: मुझे तुरंत मदद चाहिए!';
  }

  @override
  String sosSmsGpsPart(String lat, String lng, String link) {
    return ' मेरी वर्तमान GPS स्थिति: $lat, $lng। Google Maps: $link';
  }

  @override
  String get sosSmsOmittedPart =>
      ' भेजने वाले की पसंद से स्थान साझा नहीं किया गया।';

  @override
  String get sosSmsUnavailablePart =>
      ' इस समय लाइव GPS निर्देशांक उपलब्ध नहीं थे।';

  @override
  String sosSmsNotePart(String note) {
    return ' नोट: $note';
  }

  @override
  String get sosSmsTail =>
      ' कृपया तुरंत संपर्क करें। (SafeRoute द्वारा तैयार — SMS स्वतः नहीं भेजा गया, कृपया ऐप में Send स्वयं दबाएं)';

  @override
  String get practiceTitle => 'SOS अभ्यास मोड';

  @override
  String get practiceExitBtn => 'अभ्यास छोड़ें';

  @override
  String get practiceBannerBadge => 'अभ्यास मोड — केवल सिमुलेशन';

  @override
  String get practiceBannerDesc =>
      'यह अभ्यास 100% आपकी स्क्रीन पर रहता है। यह केवल नमूना डेटा उपयोग करता है और कभी वास्तविक GPS, 112 कॉल या SMS ऐप नहीं खोलता।';

  @override
  String practiceStepOf(int current, int total) {
    return 'चरण $current / $total';
  }

  @override
  String get practiceLocalSimBadge => 'स्थानीय सिमुलेशन';

  @override
  String get practiceCancelBtn => 'अभ्यास रद्द करें';

  @override
  String get practiceStep1Title => 'अभ्यास तैयारी और संपर्क पूर्वावलोकन';

  @override
  String get practiceStep2Title => 'सिम्युलेटेड GPS स्थान पूर्वावलोकन';

  @override
  String get practiceStep3Title => 'सिम्युलेटेड सहमति समीक्षा';

  @override
  String get practiceStep4Title => 'सिम्युलेटेड अलर्ट तैयारी';

  @override
  String get practiceStep5Title => 'अभ्यास सारांश और रीसेट';

  @override
  String get practiceSampleContactsTitle => 'नमूना संपर्क पूर्वावलोकन';

  @override
  String get practiceSampleContactsSub =>
      'काल्पनिक संपर्क स्थानीय रूप से चुनें (आपके असली संपर्क नहीं बदलेंगे)';

  @override
  String get practiceSampleContact1Name => 'मीरा (नमूना अभिभावक)';

  @override
  String get practiceSampleContact1Rel => 'नमूना माता-पिता';

  @override
  String get practiceSampleContact2Name => 'काव्या (नमूना मित्र)';

  @override
  String get practiceSampleContact2Rel => 'नमूना संपर्क';

  @override
  String get practiceSelectContactWarn =>
      'SOS अभ्यास शुरू करने से पहले कम से कम 1 नमूना संपर्क चुनें।';

  @override
  String practiceStartBtn(int count) {
    return 'SOS टैप सिम्युलेट करें ($count नमूना चयनित)';
  }

  @override
  String get practiceGpsTitle => 'सिम्युलेटेड एक-बार GPS खोज';

  @override
  String get practiceGpsReady => 'नमूना तैयार';

  @override
  String get practiceGpsIdle => 'निष्क्रिय';

  @override
  String get practiceGpsExplain =>
      'वास्तविक SOS मोड में GPS केवल तब मांगा जाता है जब आप SOS दबाते हैं। अभ्यास मोड में बिना डिवाइस GPS पढ़े केवल काल्पनिक निर्देशांक दिखाए जाते हैं।';

  @override
  String get practiceSampleCoordsLabel => 'नमूना अभ्यास निर्देशांक';

  @override
  String get practiceSampleLinkLabel =>
      'नमूना मानचित्र लिंक पूर्वावलोकन (निष्क्रिय)';

  @override
  String get practiceConsentReviewBtn => 'सहमति समीक्षा';

  @override
  String get practiceConsentGateTitle => 'अभ्यास सहमति जांच';

  @override
  String get practiceConsentGateSub =>
      'असली SOS की तरह, जब तक आप सहमति बॉक्स की जांच नहीं करते, तब तक कुछ तैयार नहीं होता।';

  @override
  String get practiceNoteLabel => 'वैकल्पिक अभ्यास स्थिति नोट';

  @override
  String get practiceNoteHint => 'जैसे बस स्टॉप के पास अभ्यास';

  @override
  String get practiceIncludeGpsLabel =>
      'पूर्वावलोकन में नमूना GPS निर्देशांक शामिल करें';

  @override
  String get practiceConfirmCheckboxLabel =>
      'मैं समझती हूँ कि यह अभ्यास मोड है और अलर्ट तैयारी का पूर्वावलोकन देखना चाहती हूँ।';

  @override
  String get practicePreparePreviewBtn => 'पूर्वावलोकन तैयार करें';

  @override
  String get practicePreparedTitle => 'सिम्युलेटेड तैयार अलर्ट';

  @override
  String get practiceNotSentBadge => 'केवल अभ्यास — भेजा नहीं जाएगा';

  @override
  String get practiceSmsPreviewHeading => 'सिम्युलेटेड SMS पूर्वावलोकन';

  @override
  String practiceSampleGpsLine(String lat, String lng, String url) {
    return 'नमूना GPS: $lat, $lng (पूर्वावलोकन लिंक: $url)।';
  }

  @override
  String get practiceSampleGpsWithheld =>
      'अभ्यास विकल्प द्वारा नमूना GPS छोड़ा गया।';

  @override
  String practiceSampleSmsBody(String locPart, String notePart) {
    return '[अभ्यास सिमुलेशन — भेजा नहीं गया] चयनित संपर्कों के लिए नमूना SOS पूर्वावलोकन। $locPart$notePart';
  }

  @override
  String get practiceSampleRecipientsHeading =>
      'नमूना प्राप्तकर्ता (संपर्क नहीं किया गया):';

  @override
  String get practiceNotSentPill => 'नहीं भेजा गया';

  @override
  String get practiceSimulateHandoffBtn =>
      'SMS हैंडऑफ़ पूर्वावलोकन सिम्युलेट करें';

  @override
  String get practiceMockHandoffFeedback =>
      'अभ्यास हैंडऑफ़ पूर्वावलोकन: असली SOS में आपका SMS ऐप खुलेगा जहाँ आपको स्वयं Send दबाना होगा। यहाँ कुछ भी नहीं खुला या भेजा गया।';

  @override
  String get practiceFinishSimBtn => 'सिमुलेशन समाप्त करें';

  @override
  String get practiceCompleteTitle => 'अभ्यास सिमुलेशन पूर्ण';

  @override
  String get practiceCompleteSub =>
      'आपने हर SOS चरण सुरक्षित रूप से पूरा किया।';

  @override
  String get practiceMessagesSentLabel => 'भेजे गए संदेश';

  @override
  String get practiceMessagesSentVal => '0 संदेश भेजे गए';

  @override
  String get practiceCallsPlacedLabel => 'आपातकालीन / हेल्पलाइन कॉल';

  @override
  String get practiceCallsPlacedVal => '0 कॉल किए गए';

  @override
  String get practiceRememberTitle => 'वास्तविक आपातकाल के लिए याद रखें';

  @override
  String get practiceRememberBody =>
      'अभ्यास मोड किसी भी आपातकालीन सेवा या संपर्क से नहीं जुड़ता। असली SOS में सहमति देनी होगी और SMS ऐप में Send दबाना होगा। तत्काल खतरे में सीधे 112 डायल करें।';

  @override
  String get practiceRestartBtn => 'अभ्यास पुनः शुरू करें';

  @override
  String get practiceCancelledTitle => 'अभ्यास रद्द किया गया';

  @override
  String get practiceNoActionBadge => 'कोई कार्रवाई नहीं';

  @override
  String get practiceCancelledBody =>
      'आप सिमुलेशन से पहले बाहर निकल गईं। वास्तविक GPS, बैकएंड SOS API, संपर्क, SMS और डायलर उपयोग नहीं किए गए।';

  @override
  String get practiceResultLabel => 'अभ्यास परिणाम';

  @override
  String get practiceCancelledResultVal => '0 संदेश • 0 कॉल';

  @override
  String get guideScreenTitle => 'इंटरैक्टिव उपयोगकर्ता गाइड';

  @override
  String get guideAllTopicsTitle => 'सभी गाइड विषय';

  @override
  String get guideAllTopicsSub => 'किसी भी SafeRoute सुविधा विवरण पर सीधे जाएं';

  @override
  String get guideNoTopicsMsg => 'कोई गाइड विषय उपलब्ध नहीं है।';

  @override
  String get guideActivePill => 'सक्रिय';

  @override
  String guideStepOf(int current, int total) {
    return 'चरण $current / $total';
  }

  @override
  String guidePercentComplete(int percent) {
    return '$percent% पूर्ण';
  }

  @override
  String guideTopicOf(int step, int total) {
    return 'विषय $step / $total';
  }

  @override
  String get guideHowItWorksTitle => 'यह कैसे काम करता है';

  @override
  String get guideHowItWorksSub => 'ऐप के भीतर इन सरल चरणों का पालन करें';

  @override
  String get guideRehearseTitle => 'पहले सुरक्षित रूप से अभ्यास करें';

  @override
  String get guideRehearseBadge => 'अभ्यास मोड';

  @override
  String get guideRehearseDesc =>
      'नमूना संपर्कों और नमूना GPS के साथ हर SOS चरण का अभ्यास करें। यह कभी आपातकालीन सेवाओं या SMS को नहीं खोलता।';

  @override
  String get guideTryPracticeBtn => 'SOS अभ्यास मोड आज़माएं';

  @override
  String get guideHomeShort => 'होम';

  @override
  String get guideHomeBadge => 'सारांश';

  @override
  String get guideHomeSummary =>
      'होम टैब साफ़-सुथरा अवलोकन देता है। यहाँ से आप गंतव्य खोज, नज़दीकी मदद, रिपोर्ट, सर्वर स्थिति और आपातकालीन SOS तक तुरंत जा सकते हैं।';

  @override
  String get guideHomeStep1 =>
      'ऊपर दाईं ओर स्थिति पिल (\"API कनेक्टेड\" या \"API ऑफ़लाइन\") जांचें और रीफ़्रेश करने के लिए टैप करें।';

  @override
  String get guideHomeStep2 =>
      'मानचित्र पर जाकर पैदल मार्ग खोजने के लिए \"सुरक्षित गंतव्य खोजें...\" कार्ड टैप करें।';

  @override
  String get guideHomeStep3 =>
      'त्वरित पहुँच के लिए 4 सुविधा कार्ड (\"सुरक्षित मार्ग\", \"SOS हैंडऑफ़\", \"सुरक्षा रिपोर्ट\", \"नज़दीकी मदद\") उपयोग करें।';

  @override
  String get guideHomeStep4 =>
      'सुरक्षा प्राथमिकताएं और कनेक्टिविटी जांच देखने के लिए ऊपर दाईं ओर सेटिंग्स आइकन टैप करें।';

  @override
  String get guideHomeHi1Label => 'स्थिति पिल';

  @override
  String get guideHomeHi1Val => 'लाइव API जांच';

  @override
  String get guideHomeHi2Label => 'शॉर्टकट';

  @override
  String get guideHomeHi2Val => '4 मुख्य टूल';

  @override
  String get guideHomeNoticeTitle => 'नमूना और डेमो जानकारी के बारे में';

  @override
  String get guideHomeNoticeMsg =>
      'साइन-इन और प्रोफ़ाइल विवरण डिवाइस पर स्थानीय डेमो मोड में रहते हैं। SAMPLE / MODEL INFO कार्ड केवल क्षमताएं दिखाते हैं।';

  @override
  String get guideMapShort => 'मैप व GPS';

  @override
  String get guideMapBadge => 'ऑन-डिमांड GPS';

  @override
  String get guideMapSummary =>
      'SafeRoute आपकी स्थिति पर केंद्रित OpenStreetMap दिखाता है। GPS केवल नेविगेशन, रिपोर्ट या SOS के लिए मांगा जाता है — पृष्ठभूमि में कभी नहीं।';

  @override
  String get guideMapStep1 =>
      'मानचित्र को अपनी स्थिति पर केंद्रित करने के लिए पूछे जाने पर लोकेशन अनुमति दें।';

  @override
  String get guideMapStep2 =>
      'नीचे स्थिति कार्ड में \"प्राप्त\" निर्देशांक और मीटर सटीकता जांचें।';

  @override
  String get guideMapStep3 =>
      'ज़ूम के लिए दाईं ओर \"+\", \"-\" बटन या पुनः केंद्रित करने के लिए टार्गेट बटन टैप करें।';

  @override
  String get guideMapStep4 =>
      'नए स्थान पर जाने के बाद ताज़ा GPS पाने के लिए ऊपर दाईं ओर लोकेशन आइकन टैप करें।';

  @override
  String get guideMapHi1Label => 'मैप टाइल्स';

  @override
  String get guideMapHi1Val => 'OpenStreetMap';

  @override
  String get guideMapHi2Label => 'गोपनीयता';

  @override
  String get guideMapHi2Val => 'पृष्ठभूमि ट्रैकिंग नहीं';

  @override
  String get guideMapNoticeTitle => 'मैप व GPS उपलब्धता';

  @override
  String get guideMapNoticeMsg =>
      'मानचित्र और पते सार्वजनिक OpenStreetMap सेवाओं और डिवाइस GPS अनुमति पर निर्भर हैं।';

  @override
  String get guideSearchShort => 'खोज';

  @override
  String get guideSearchBadge => 'NOMINATIM खोज';

  @override
  String get guideSearchSummary =>
      'मानचित्र के शीर्ष पर सफेद खोज बार में कोई भी नज़दीकी गंतव्य लिखें। OpenStreetMap Nominatim से मिलने वाले सुझाव कुछ क्षण में दिखाई देंगे।';

  @override
  String get guideSearchStep1 =>
      'ऊपर \"गंतव्य खोजें...\" बार टैप करके कोई लैंडमार्क, सड़क या स्टेशन लिखें।';

  @override
  String get guideSearchStep2 =>
      'बार के नीचे सुझाव लोड होने के लिए एक सेकंड प्रतीक्षा करें।';

  @override
  String get guideSearchStep3 =>
      'मानचित्र पर लाल पिन लगाने के लिए सूची में सही स्थान टैप करें।';

  @override
  String get guideSearchStep4 =>
      'फिर से शुरू करने के लिए \"X\" या नीचे \"साफ़ करें\" बटन टैप करें।';

  @override
  String get guideSearchHi1Label => 'जियोकोडिंग';

  @override
  String get guideSearchHi1Val => 'OSM Nominatim';

  @override
  String get guideSearchHi2Label => 'चयन';

  @override
  String get guideSearchHi2Val => 'वन-टैप पिन';

  @override
  String get guideSearchNoticeTitle => 'सार्वजनिक खोज दर सीमा';

  @override
  String get guideSearchNoticeMsg =>
      'OpenStreetMap Nominatim तेज़ अनुरोध सीमित करता है। परिणाम न मिलें तो कुछ सेकंड रुककर स्पष्ट नाम लिखें।';

  @override
  String get guideRoutesShort => 'मार्ग';

  @override
  String get guideRoutesBadge => 'OSRM रूटिंग';

  @override
  String get guideRoutesSummary =>
      'GPS सक्रिय होने पर गंतव्य चुनते ही SafeRoute OpenStreetMap OSRM से पैदल मार्ग, दूरी और समय की गणना करता है।';

  @override
  String get guideRoutesStep1 =>
      'गंतव्य चुनते समय सुनिश्चित करें कि GPS स्थिति प्राप्त दिखाई दे रही हो।';

  @override
  String get guideRoutesStep2 =>
      'SafeRoute स्वतः दो व्यावहारिक पैदल मार्ग लाकर मानचित्र पर दिखाता है।';

  @override
  String get guideRoutesStep3 =>
      'चयनित मार्ग के लिए दूरी और पैदल समय टाइल्स देखें।';

  @override
  String get guideRoutesStep4 =>
      'पूरा रास्ता एक साथ देखने के लिए \"मैप फ़िट करें\" टैप करें।';

  @override
  String get guideRoutesHi1Label => 'पथ इंजन';

  @override
  String get guideRoutesHi1Val => 'OSRM पैदल';

  @override
  String get guideRoutesHi2Label => 'माप';

  @override
  String get guideRoutesHi2Val => 'कि.मी व मिनट';

  @override
  String get guideRoutesNoticeTitle => 'रूटिंग डेटा सूचना';

  @override
  String get guideRoutesNoticeMsg =>
      'पैदल दिशाएं OpenStreetMap सड़क डेटा से आती हैं। अस्थायी निर्माण या बंद गेट मैप में न दिखें तो हमेशा वास्तविक फुटपाथ नियम मानें।';

  @override
  String get guideSafetyScoresShort => 'सुरक्षा स्कोर';

  @override
  String get guideSafetyScoresBadge => 'सलाहकार अनुमान';

  @override
  String get guideSafetyScoresSummary =>
      'एक से अधिक पैदल मार्ग मिलने पर SafeRoute 0–100 के नियम-आधारित स्कोर के साथ तुलना दिखाता है और कारण स्पष्ट करता है।';

  @override
  String get guideSafetyScoresStep1 =>
      'स्कोर, दूरी और समय देखने के लिए मार्ग 1 (\"सबसे सुरक्षित\") और मार्ग 2 (\"वैकल्पिक\") कार्ड स्क्रॉल करें।';

  @override
  String get guideSafetyScoresStep2 =>
      'मानचित्र पर रास्ता हाइलाइट करने और स्कोर सूचकांक अपडेट करने के लिए किसी भी कार्ड पर टैप करें।';

  @override
  String get guideSafetyScoresStep3 =>
      'सभी 5 भारित कारकों को देखने के लिए सुरक्षा सूचकांक कार्ड में \"कारक\" टैप करें।';

  @override
  String get guideSafetyScoresStep4 =>
      'चयनित पथ के लिए कारक बार के नीचे दिए सुरक्षा सुझाव पढ़ें।';

  @override
  String get guideSafetyScoresHi1Label => 'पैमाना';

  @override
  String get guideSafetyScoresHi1Val => '0 – 100 स्कोर';

  @override
  String get guideSafetyScoresHi2Label => 'विवरण';

  @override
  String get guideSafetyScoresHi2Val => '5 कारक';

  @override
  String get guideSafetyScoresNoticeTitle => 'महत्वपूर्ण सुरक्षा स्कोर सीमाएं';

  @override
  String get guideSafetyScoresNoticeMsg =>
      'सुरक्षा स्कोर मानचित्र डेटा, समय और असत्यापित रिपोर्ट पर आधारित अनुमान हैं; ये लाइव CCTV या सुरक्षा की गारंटी नहीं देते।';

  @override
  String get guideReportsShort => 'रिपोर्ट';

  @override
  String get guideReportsBadge => 'असत्यापित डेटा';

  @override
  String get guideReportsSummary =>
      'यात्री आस-पास के जोखिम पिन देख सकते हैं और अपने GPS स्थान पर गुमनाम रूप से नई सुरक्षा चिंता दर्ज कर सकते हैं।';

  @override
  String get guideReportsStep1 =>
      'विवरण पढ़ने के लिए मैप पर \"रिपोर्ट\" फ़िल्टर या किसी रंगीन पिन को टैप करें।';

  @override
  String get guideReportsStep2 =>
      'अपने स्थान पर समस्या रिपोर्ट करने के लिए बाईं ओर \"रिपोर्ट करें\" बटन दबाएं।';

  @override
  String get guideReportsStep3 =>
      'GPS लॉक होने के बाद श्रेणी चुनें, बिना व्यक्तिगत डेटा के विवरण जोड़ें और \"रिपोर्ट सबमिट करें\" दबाएं।';

  @override
  String get guideReportsStep4 =>
      'पढ़ते समय \"लंबित\", \"डेमो नमूना\" और \"पुराना (>48घंटे)\" बैज पर ध्यान दें।';

  @override
  String get guideReportsHi1Label => 'पहचान';

  @override
  String get guideReportsHi1Val => 'गुमनाम';

  @override
  String get guideReportsHi2Label => 'ताज़गी';

  @override
  String get guideReportsHi2Val => '>48घंटे चेतावनी';

  @override
  String get guideReportsNoticeTitle => 'असत्यापित और अस्थायी रिपोर्ट संग्रहण';

  @override
  String get guideReportsNoticeMsg =>
      'सामुदायिक रिपोर्ट स्वतः सत्यापित नहीं होतीं और पुलिस को नहीं भेजी जातीं।';

  @override
  String get guideNearbyHelpShort => 'मदद केंद्र';

  @override
  String get guideNearbyHelpBadge => 'लाइव OSM डेटा';

  @override
  String get guideNearbyHelpSummary =>
      'OpenStreetMap से अपने पास के पुलिस स्टेशन और अस्पताल खोजें, श्रेणी के अनुसार छांटें और दिशाओं के लिए मैप्स ऐप खोलें।';

  @override
  String get guideNearbyHelpStep1 =>
      'मैप पर \"मदद केंद्र\" या ऊपर \"पुलिस\" / \"अस्पताल\" चिप टैप करें।';

  @override
  String get guideNearbyHelpStep2 =>
      'असली OpenStreetMap स्थान लोड होने के लिए कुछ सेकंड प्रतीक्षा करें।';

  @override
  String get guideNearbyHelpStep3 =>
      'शीट बंद किए बिना \"सभी\", \"पुलिस\" और \"अस्पताल\" के बीच बदलें।';

  @override
  String get guideNearbyHelpStep4 =>
      'मैप पर देखने के लिए किसी स्थान को टैप करें या Google Maps खोलने के लिए \"दिशा खोलें\" चुनें।';

  @override
  String get guideNearbyHelpHi1Label => 'श्रेणियाँ';

  @override
  String get guideNearbyHelpHi1Val => 'पुलिस व क्लीनिक';

  @override
  String get guideNearbyHelpHi2Label => 'नेविगेशन';

  @override
  String get guideNearbyHelpHi2Val => 'मैप्स हैंडऑफ़';

  @override
  String get guideNearbyHelpNoticeTitle => 'लाइव खुलने का समय सत्यापित नहीं';

  @override
  String get guideNearbyHelpNoticeMsg =>
      'स्थान विवरण OpenStreetMap योगदानकर्ताओं से आते हैं। कोई केंद्र अभी खुला है या नहीं, इसकी पुष्टि SafeRoute नहीं कर सकता।';

  @override
  String get guideProfileShort => 'संपर्क';

  @override
  String get guideProfileBadge => 'डिवाइस पर सुरक्षित';

  @override
  String get guideProfileSummary =>
      'आपकी प्रोफ़ाइल में विश्वसनीय आपातकालीन संपर्क सूची रहती है। चुने गए संपर्क SOS सक्रिय करने पर पहले से भर जाते हैं।';

  @override
  String get guideProfileStep1 =>
      'डेमो प्रोफ़ाइल कार्ड और संपर्क सूची देखने के लिए नीचे दाईं ओर प्रोफ़ाइल टैब खोलें।';

  @override
  String get guideProfileStep2 =>
      'SOS तैयारी में शामिल करने के लिए प्रत्येक संपर्क के पास चेकबॉक्स का उपयोग करें।';

  @override
  String get guideProfileStep3 =>
      'नाम, फ़ोन और संबंध के साथ संपर्क जोड़ने के लिए \"संपर्क जोड़ें\" दबाएं।';

  @override
  String get guideProfileStep4 =>
      'कम से कम 1 विश्वसनीय संपर्क चुनकर रखें ताकि SOS तुरंत तैयार हो सके।';

  @override
  String get guideProfileHi1Label => 'चयन';

  @override
  String get guideProfileHi1Val => 'SOS के लिए चुनें';

  @override
  String get guideProfileHi2Label => 'संग्रहण';

  @override
  String get guideProfileHi2Val => 'स्थानीय डिवाइस';

  @override
  String get guideProfileNoticeTitle => 'डेमो प्रोफ़ाइल सूचना';

  @override
  String get guideProfileNoticeMsg =>
      'नमूना पहचान विवरण केवल स्थानीय डिवाइस पर रहते हैं। परीक्षण करते समय हमेशा सही फ़ोन नंबर जांचें।';

  @override
  String get guideSosShort => 'आपातकालीन SOS';

  @override
  String get guideSosBadge => 'मैनुअल भेजें';

  @override
  String get guideSosSummary =>
      'SafeRoute में नियंत्रण हमेशा आपके हाथ में रहता है। SOS टैप करने पर GPS लेकर स्पष्ट पुष्टि संवाद खुलता है।';

  @override
  String get guideSosStep1 =>
      'SOS टैब में लाल \"SOS — मदद के लिए टैप करें\" बटन दबाएं (कम से कम 1 संपर्क चुनना आवश्यक है)।';

  @override
  String get guideSosStep2 =>
      '\"आपातकालीन SOS की पुष्टि करें\" संवाद में GPS लिंक जांचें, वैकल्पिक नोट लिखें और सहमति बॉक्स टिक करें।';

  @override
  String get guideSosStep3 =>
      'संदेश तैयार करने के लिए \"पुष्टि करें और अलर्ट तैयार करें\" टैप करें।';

  @override
  String get guideSosStep4 =>
      'SMS ऐप खोलने के लिए \"डिवाइस SMS खोलें\" टैप करें और स्वयं Send दबाएं; या 112 / 1091 / 108 पर टैप करके डायलर खोलें।';

  @override
  String get guideSosHi1Label => 'सुरक्षा जांच';

  @override
  String get guideSosHi1Val => 'स्पष्ट सहमति';

  @override
  String get guideSosHi2Label => 'SMS वितरण';

  @override
  String get guideSosHi2Val => 'आप Send दबाएं';

  @override
  String get guideSosNoticeTitle => 'महत्वपूर्ण SOS सूचना (स्वतः प्रेषण नहीं)';

  @override
  String get guideSosNoticeMsg =>
      'SafeRoute संदेश तैयार करके आपका SMS ऐप खोलता है — संदेश भेजने के लिए आपको स्वयं Send दबाना होगा। पुलिस/112 से स्वतः संपर्क नहीं होता; तत्काल खतरे में सीधे 112 पर कॉल करें।';

  @override
  String get mapFilterSafeRoutes => 'सुरक्षित मार्ग';

  @override
  String get mapFilterWellLit => 'अच्छी रोशनी';

  @override
  String get mapSearchingOsm => 'OpenStreetMap Nominatim में खोजा जा रहा है...';

  @override
  String get mapAvailableRouteOptions => 'उपलब्ध मार्ग विकल्प';

  @override
  String mapOptionsFound(int count) {
    return '$count विकल्प मिले';
  }

  @override
  String get mapFromLiveGps => 'लाइव GPS से';

  @override
  String get mapLiveGpsActive => 'लाइव GPS स्थिति सक्रिय';

  @override
  String get mapGpsPositionPending => 'GPS स्थिति प्रतीक्षारत';

  @override
  String get mapDetectGpsHint =>
      'खोजने के लिए ऊपर गंतव्य लिखें या GPS के लिए रीसेंटर दबाएं।';

  @override
  String get mapLocationAccessRequired => 'लोकेशन अनुमति आवश्यक';

  @override
  String mapOsmHoursLabel(String hours) {
    return 'OSM समय: $hours';
  }

  @override
  String get verifyEmailTitle => 'अपना ईमेल सत्यापित करें';

  @override
  String get verifyEmailHeading => 'सत्यापन कोड दर्ज करें';

  @override
  String verifyEmailSubtitle(String email) {
    return '$email पर भेजा गया 6-अंकीय सत्यापन कोड दर्ज करें';
  }

  @override
  String get verifyEmailCodeLabel => '6-अंकीय सत्यापन कोड';

  @override
  String get verifyEmailCodeError => 'कृपया 6-अंकीय संख्यात्मक कोड दर्ज करें';

  @override
  String get verifyEmailSubmitBtn => 'सत्यापित करें और जारी रखें';

  @override
  String get verifyEmailResendBtn => 'कोड पुनः भेजें';

  @override
  String verifyEmailResendCooldown(int seconds) {
    return '${seconds}s में पुनः भेजें';
  }

  @override
  String get verifyEmailSuccessMsg =>
      'ईमेल सत्यापित हो गया! साइन इन किया जा रहा है...';

  @override
  String get loginVerifyAccountAction => 'ईमेल सत्यापित करें';

  @override
  String get forgotPasswordTitle => 'पासवर्ड रीसेट करें';

  @override
  String get forgotPasswordHeading => 'अपना पासवर्ड भूल गए?';

  @override
  String get forgotPasswordSubtitle =>
      '6-अंकीय पासवर्ड रीसेट कोड प्राप्त करने के लिए अपना खाता ईमेल दर्ज करें।';

  @override
  String get forgotPasswordSendBtn => 'रीसेट कोड भेजें';

  @override
  String get forgotPasswordCodeSentMsg =>
      'यदि इस ईमेल के लिए कोई खाता मौजूद है, तो पासवर्ड रीसेट कोड भेज दिया गया है।';

  @override
  String get forgotPasswordResetHeading => 'नया पासवर्ड सेट करें';

  @override
  String forgotPasswordResetSubtitle(String email) {
    return '$email पर भेजा गया 6-अंकीय कोड दर्ज करें और नया पासवर्ड चुनें।';
  }

  @override
  String get forgotPasswordCodeLabel => '6-अंकीय रीसेट कोड';

  @override
  String get forgotPasswordNewPasswordLabel => 'नया पासवर्ड';

  @override
  String get forgotPasswordConfirmPasswordLabel => 'नया पासवर्ड पुष्टि करें';

  @override
  String get forgotPasswordPasswordLengthError =>
      'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए';

  @override
  String get forgotPasswordPasswordMismatchError => 'पासवर्ड मेल नहीं खाते';

  @override
  String get forgotPasswordResetBtn => 'पासवर्ड रीसेट करें';

  @override
  String get forgotPasswordResetSuccessMsg =>
      'पासवर्ड सफलतापूर्वक रीसेट हो गया। कृपया अपने नए पासवर्ड से साइन इन करें।';

  @override
  String get forgotPasswordChangeEmailBtn => 'दूसरा ईमेल उपयोग करें';
}
