// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppTextHi extends AppText {
  AppTextHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'आरोग्यपथ';

  @override
  String get tagline => 'स्वास्थ्य की ओर';

  @override
  String get welcomeTitle => 'आप कैसे आगे बढ़ना चाहते हैं';

  @override
  String get welcomeBlurb =>
      'आरोग्यपथ आपको बताता है कि मोबाइल स्वास्थ्य वैन कहाँ हैं, वे क्या इलाज करती हैं और कब पहुँचती हैं।';

  @override
  String get publicUser => 'आम नागरिक';

  @override
  String get publicUserBlurb => 'अपने पास की वैन, सेवाएँ और समय देखें।';

  @override
  String get noSignInNeeded => 'साइन इन की ज़रूरत नहीं';

  @override
  String get staffSignIn => 'स्टाफ़ साइन इन';

  @override
  String get vanOperator => 'वैन संचालक';

  @override
  String get vanOperatorBlurb => 'अपनी वैन की आज की ड्यूटी चलाएँ।';

  @override
  String get adminOrganisation => 'प्रशासन / संस्था';

  @override
  String get adminOrganisationBlurb => 'वैन, स्टाफ़, मार्ग और रिपोर्ट संभालें।';

  @override
  String get signIn => 'साइन इन करें';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get done => 'पूरा';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सहेजें';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get settings => 'सेटिंग';

  @override
  String get skip => 'छोड़ें';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String get workEmail => 'कार्यालय ईमेल';

  @override
  String get password => 'पासवर्ड';

  @override
  String get emailHint => 'name@organisation.org';

  @override
  String get passwordHint => 'आपका खाता पासवर्ड';

  @override
  String get continueWithGoogle => 'Google से जारी रखें';

  @override
  String get or => 'या';

  @override
  String get forgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get signInToVan => 'अपनी वैन में साइन इन करें';

  @override
  String get signInToVanBlurb => 'आज का काम, मार्ग और समय-सारणी तैयार है।';

  @override
  String get signInToOrg => 'अपनी संस्था में साइन इन करें';

  @override
  String get signInToOrgBlurb => 'अपनी वैन, संचालक, मार्ग और रिपोर्ट देखें।';

  @override
  String get navHome => 'होम';

  @override
  String get navVans => 'वैन';

  @override
  String get navAwareness => 'जानकारी';

  @override
  String get navMe => 'मैं';

  @override
  String get navDuty => 'ड्यूटी';

  @override
  String get navRoute => 'मार्ग';

  @override
  String get navQueue => 'कतार';

  @override
  String get navOverview => 'सारांश';

  @override
  String get navPartners => 'साझेदार';

  @override
  String get homeHeadline => 'इलाज पास ही है';

  @override
  String get homeSubtitle => 'अपने पास मोबाइल स्वास्थ्य सेवाएँ खोजें।';

  @override
  String get services => 'सेवाएँ';

  @override
  String get nearestVan => 'सबसे पास की वैन';

  @override
  String get vansNearYou => 'आपके पास की वैन';

  @override
  String get viewOnMap => 'नक़्शे पर देखें';

  @override
  String get findingYou => 'आपको ढूँढ रहे हैं...';

  @override
  String openTo(String time) {
    return '$time तक खुली';
  }

  @override
  String get closedToday => 'आज बंद';

  @override
  String get onABreak => 'विश्राम पर';

  @override
  String kmAway(String distance) {
    return '$distance किमी दूर';
  }

  @override
  String get directions => 'रास्ता';

  @override
  String get serviceGeneral => 'सामान्य जाँच';

  @override
  String get serviceHiv => 'एचआईवी जाँच';

  @override
  String get serviceMedicines => 'मुफ़्त दवाइयाँ';

  @override
  String get serviceMotherChild => 'माँ और शिशु';

  @override
  String get onDuty => 'ड्यूटी पर';

  @override
  String get offDuty => 'ड्यूटी बंद';

  @override
  String get startDuty => 'ड्यूटी शुरू करें';

  @override
  String get endDuty => 'ड्यूटी समाप्त करें';

  @override
  String get yourShift => 'आपकी पाली';

  @override
  String get whereYouAre => 'आप कहाँ हैं';

  @override
  String get todaysAssignment => 'आज का काम';

  @override
  String get fullRoute => 'पूरा मार्ग';

  @override
  String get moveToNextStop => 'अगले पड़ाव पर जाएँ';

  @override
  String get readinessTitle => 'चिकित्सा तैयारी जाँच';

  @override
  String get readinessBlurb =>
      'ड्यूटी शुरू करने से पहले वैन की तैयारी की पुष्टि करें।';

  @override
  String confirmedCount(int done, int total) {
    return '$total में से $done की पुष्टि हुई';
  }

  @override
  String get language => 'भाषा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get languageBlurb => 'पूरे ऐप के लिए भाषा चुनें।';

  @override
  String get signOutTitle => 'आरोग्यपथ से साइन आउट करें?';

  @override
  String get signOutBody =>
      'आपकी पाली रुक जाएगी और यह वैन सार्वजनिक ऐप से हट जाएगी। दोबारा साइन इन करने के लिए ईमेल और पासवर्ड चाहिए।';

  @override
  String get staySignedIn => 'साइन इन रहें';

  @override
  String get locationOff => 'इस फ़ोन पर लोकेशन बंद है।';

  @override
  String get locationDenied =>
      'फ़िलहाल मध्य दिल्ली के आसपास की वैन दिखा रहे हैं।';

  @override
  String get locationApproximate =>
      'आपका फ़ोन केवल अनुमानित लोकेशन दे रहा है। सही दूरी देखने के लिए आरोग्यपथ के लिए सटीक लोकेशन चालू करें।';

  @override
  String get turnOn => 'चालू करें';

  @override
  String get googleNotConnected =>
      'Google साइन इन अभी जुड़ा नहीं है। अपना ईमेल और पासवर्ड इस्तेमाल करें।';

  @override
  String get tileServices => 'सेवाएँ';

  @override
  String get tileFlagged => 'ध्यान चाहिए';

  @override
  String get tileNextToken => 'अगला टोकन';

  @override
  String get tileWaiting => 'प्रतीक्षा में';

  @override
  String get tileStops => 'पड़ाव';

  @override
  String get closeTheDay => 'दिन समाप्त करें';

  @override
  String get startDutyFirst =>
      'मरीज़ दर्ज करने और लोकेशन साझा करने के लिए ड्यूटी शुरू करें।';

  @override
  String get sharingLocation =>
      'आपकी लोकेशन साझा हो रही है। सार्वजनिक ऐप में यह वैन चालू दिख रही है।';

  @override
  String get notSharingLocation =>
      'लोकेशन साझा करना बंद है। यह वैन सार्वजनिक ऐप में नहीं दिख रही।';

  @override
  String get noVanAssigned => 'कोई वैन नहीं दी गई';

  @override
  String get noVanAssignedBlurb =>
      'आपकी संस्था ने आज आपको किसी वैन पर नहीं लगाया है।';

  @override
  String get route => 'मार्ग';

  @override
  String get shift => 'पाली';

  @override
  String get stops => 'पड़ाव';

  @override
  String get todaysQueue => 'आज की कतार';

  @override
  String get nowServing => 'अभी देख रहे हैं';

  @override
  String get nobodyWaiting => 'कोई प्रतीक्षा में नहीं';

  @override
  String get registerPatient => 'मरीज़ दर्ज करें';

  @override
  String get completed => 'पूरा हुआ';

  @override
  String get noShow => 'नहीं आए';

  @override
  String get waiting => 'प्रतीक्षा में';

  @override
  String get registered => 'दर्ज';

  @override
  String get equipmentStatus => 'उपकरण स्थिति';

  @override
  String get todaysServices => 'आज की सेवाएँ';

  @override
  String get liveLocation => 'लाइव लोकेशन';

  @override
  String get help => 'सहायता';

  @override
  String get emergency => 'आपातकाल';

  @override
  String get staffSignInRow => 'स्टाफ़ साइन इन';

  @override
  String get notifications => 'सूचनाएँ';

  @override
  String get feedback => 'प्रतिक्रिया';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get catGeneralCheckup => 'सामान्य जाँच';

  @override
  String get catMaternalChild => 'माँ और शिशु';

  @override
  String get catHivTesting => 'एचआईवी जाँच';

  @override
  String get catTbScreening => 'टीबी जाँच';

  @override
  String get catImmunisation => 'टीकाकरण';

  @override
  String get catChronicCare => 'मधुमेह और रक्तचाप';

  @override
  String get catEyeCare => 'नेत्र देखभाल';

  @override
  String get catDentalCare => 'दंत चिकित्सा';

  @override
  String get catMentalHealth => 'मानसिक स्वास्थ्य';

  @override
  String get catLabTests => 'प्रयोगशाला जाँच';

  @override
  String get catPharmacy => 'निःशुल्क दवाइयाँ';

  @override
  String get catCounselling => 'परामर्श';

  @override
  String get vanStatusOnDuty => 'मरीज़ देखे जा रहे हैं';

  @override
  String get vanStatusEnRoute => 'रास्ते में';

  @override
  String get vanStatusOnBreak => 'विश्राम पर';

  @override
  String get vanStatusOffDuty => 'आज सेवा में नहीं';

  @override
  String get vanShortOpen => 'खुला';

  @override
  String get vanShortMoving => 'चल रही';

  @override
  String get vanShortBreak => 'विराम';

  @override
  String get vanShortClosed => 'बंद';

  @override
  String get orgNgo => 'एनजीओ';

  @override
  String get orgGovernment => 'सरकारी';

  @override
  String get orgHospital => 'अस्पताल आउटरीच';

  @override
  String get purposePublic => 'अपने पास स्वास्थ्य वैन खोजें';

  @override
  String get purposeOperator => 'अपनी वैन पर आज की ड्यूटी चलाएँ';

  @override
  String get purposeAdmin => 'वैन, स्टाफ़ और सेवाएँ प्रबंधित करें';

  @override
  String get stopDone => 'पूरा';

  @override
  String get stopHereNow => 'अभी यहाँ';

  @override
  String get stopNext => 'अगला';

  @override
  String get topicServiceQuality => 'देखभाल की गुणवत्ता';

  @override
  String get topicWaitingTime => 'प्रतीक्षा समय';

  @override
  String get topicStaffBehaviour => 'स्टाफ़ का व्यवहार';

  @override
  String get topicMedicines => 'दवाइयों की उपलब्धता';

  @override
  String get topicTiming => 'वैन समय पर पहुँची';

  @override
  String get topicInformation => 'ऐप में जानकारी';

  @override
  String get feedbackAboutApp => 'आरोग्यपथ ऐप';

  @override
  String get kindEmergency => 'आपातकाल';

  @override
  String get kindHealth => 'स्वास्थ्य सलाह';

  @override
  String get kindWomen => 'महिलाएँ';

  @override
  String get kindChild => 'बच्चे';

  @override
  String get kindMental => 'मानसिक स्वास्थ्य';

  @override
  String get kindHiv => 'एचआईवी और यौन स्वास्थ्य';

  @override
  String get bloodBank => 'ब्लड बैंक';

  @override
  String get bloodBankSubtitle => 'एम्स के साथ, पूरे दिल्ली एनसीआर में।';

  @override
  String get bloodFabTooltip => 'ब्लड बैंक, एम्स के साथ';

  @override
  String get bloodPartnerWith => 'साझेदारी में';

  @override
  String get bloodPartnerName => 'अखिल भारतीय आयुर्विज्ञान संस्थान';

  @override
  String get bloodPartnerNote =>
      'हर यूनिट एम्स के लाइसेंस प्राप्त ब्लड सेंटर पर ली, जाँची और दी जाती है।';

  @override
  String get bloodIntentDonate => 'रक्तदान करना है';

  @override
  String get bloodIntentReceive => 'मुझे रक्त चाहिए';

  @override
  String get bloodYourGroup => 'आपका ब्लड ग्रुप';

  @override
  String get bloodWhichGroup => 'आपको कौन-सा ग्रुप चाहिए?';

  @override
  String get bloodGroupHelpDonate =>
      'पता नहीं? खाली छोड़ दें। एम्स हर रक्तदान की जाँच पहले करता है।';

  @override
  String get bloodGroupHelpReceive =>
      'यह मरीज़ के अस्पताल कार्ड पर लिखा होता है।';

  @override
  String get bloodRhPositive => 'पॉज़िटिव';

  @override
  String get bloodRhNegative => 'नेगेटिव';

  @override
  String get bloodUniversalDonor =>
      'सर्वदाता। आपका रक्त किसी को भी दिया जा सकता है।';

  @override
  String get bloodUniversalRecipient =>
      'आपको किसी भी ग्रुप का रक्त दिया जा सकता है।';

  @override
  String get bloodStockPlenty => 'पर्याप्त उपलब्ध';

  @override
  String get bloodStockAdequate => 'उपलब्ध';

  @override
  String get bloodStockLow => 'कम बचा है';

  @override
  String get bloodStockCritical => 'उपलब्ध नहीं';

  @override
  String get bloodAvailability => 'अभी की उपलब्धता';

  @override
  String bloodNetworkStock(int units, int centres) {
    return '$centres एम्स केंद्रों पर $units यूनिट';
  }

  @override
  String bloodUnitsHeld(int units) {
    return '$units यूनिट';
  }

  @override
  String get bloodNoStockHere => 'यहाँ यह ग्रुप नहीं है';

  @override
  String bloodAlsoWorks(String group) {
    return '$group के लिए ये भी चलेंगे';
  }

  @override
  String get bloodAlsoWorksNote =>
      'अभी एम्स के पास मौजूद मिलते-जुलते ग्रुप। काउंटर इनमें से कोई भी दे सकता है।';

  @override
  String bloodUpdatedAgo(int minutes) {
    return '$minutes मिनट पहले अपडेट';
  }

  @override
  String get bloodRequestUnits => 'यूनिट के लिए अनुरोध करें';

  @override
  String get bloodCallCounter => 'एम्स को कॉल';

  @override
  String get bloodWalkIn => 'सीधे आएँ';

  @override
  String get bloodCamps => 'आप रक्तदान कहाँ कर सकते हैं';

  @override
  String get bloodCampsNote =>
      'एम्स की टीम हमारी वैन के साथ शिविर लगाती है, ताकि आप वहीं रक्तदान कर सकें जहाँ आप पहले से हैं। न बुकिंग, न कोई फ़ॉर्म — फ़ोटो पहचान पत्र लाएँ, आने से पहले कुछ खा लें और पानी पिएँ।';

  @override
  String bloodWithVan(String vanId) {
    return 'वैन $vanId के साथ';
  }

  @override
  String get bloodEligibility => 'रक्तदान से पहले';

  @override
  String get bloodEligibleAge => 'उम्र 18 से 65 वर्ष';

  @override
  String get bloodEligibleWeight => 'वज़न 45 किलो से ज़्यादा';

  @override
  String get bloodEligibleGap => 'पिछले रक्तदान को कम से कम 90 दिन हुए हों';

  @override
  String get bloodEligibleWell =>
      'आज तबीयत ठीक हो, बुखार या एंटीबायोटिक न चल रही हो';

  @override
  String get bloodEligibilityNote =>
      'एम्स पहले आपका हीमोग्लोबिन और रक्तचाप जाँचता है। रक्तदान में लगभग दस मिनट लगते हैं, और एक यूनिट तीन मरीज़ों के काम आ सकती है।';

  @override
  String get bloodYourName => 'आपका नाम';

  @override
  String get bloodMobile => 'मोबाइल नंबर';

  @override
  String get bloodPickGroupFirst => 'पहले ब्लड ग्रुप चुनें';

  @override
  String get bloodPickCentreFirst => 'पहले केंद्र चुनें';

  @override
  String get bloodUnitsNeeded => 'कितनी यूनिट चाहिए';

  @override
  String get bloodRequestRaised => 'अनुरोध दर्ज हो गया';

  @override
  String get bloodShowAtCounter => 'एम्स काउंटर पर यह दिखाएँ';

  @override
  String get bloodRequestNextSteps =>
      'एम्स के पास आपका अनुरोध पहुँच गया है। काउंटर से फ़ोन करके यूनिट और ज़रूरी काग़ज़ात की पुष्टि की जाएगी।';

  @override
  String get bloodBackToBank => 'ब्लड बैंक पर वापस';

  @override
  String get bloodNotificationRequestTitle => 'एम्स के पास आपका रक्त अनुरोध है';

  @override
  String bloodNotificationRequestBody(
    int units,
    String group,
    String reference,
  ) {
    return 'एम्स आपके लिए $group की $units यूनिट देख रहा है। आपका संदर्भ $reference है।';
  }
}
