// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'फार्मर कनेक्ट';

  @override
  String get appTagline =>
      'महाराष्ट्रातील शेतकऱ्यांसाठी थेट बाजारभाव, हवामान आणि कृषी सल्ला';

  @override
  String get chooseLanguage => 'तुमची भाषा निवडा';

  @override
  String get chooseLanguageSubtitle =>
      'तुम्ही ही भाषा नंतर सेटिंग्जमधून कधीही बदलू शकता.';

  @override
  String get langMarathi => 'मराठी';

  @override
  String get langMarathiDesc => 'शेतकरी मित्रांच्या सोयीसाठी संपूर्ण मराठीत';

  @override
  String get langEnglish => 'इंग्रजी';

  @override
  String get langEnglishDesc => 'शेतकऱ्यांसाठी सर्व सेवा स्पष्ट इंग्रजीत';

  @override
  String get continueAction => 'पुढे जा';

  @override
  String get skipAction => 'नंतर';

  @override
  String get loginTitle => 'शेतकरी लॉगिन';

  @override
  String get accountSuspendedTitle => 'खाते निलंबित आहे';

  @override
  String get suspendedReasonRoleRemoved =>
      'ही खाते श्रेणी बंद केल्यामुळे निलंबित करण्यात आले आहे.';

  @override
  String get supportCallNow => 'आत्ता कॉल करा';

  @override
  String get supportCallSemantics => 'सहाय्य केंद्रावर कॉल करा';

  @override
  String supportCallUnavailable(String phone) {
    return 'या उपकरणावर कॉल करता येत नाही. $phone कॉपी करा.';
  }

  @override
  String get copyNumber => 'क्रमांक कॉपी करा';

  @override
  String get supportTitle => 'संपर्क साधा';

  @override
  String get needHelpTitle => 'मदत हवी आहे?';

  @override
  String get needHelpSubtitle => 'सहाय्य सकाळी ८ ते रात्री ८';

  @override
  String get contactUsLink => 'संपर्क साधा';

  @override
  String get supportSubtitle =>
      'तुमची अडचण सांगा; आमची टीम तुमच्याशी संपर्क साधेल.';

  @override
  String get supportCategory => 'विनंतीचा प्रकार';

  @override
  String get supportCategoryAccount => 'खाते';

  @override
  String get supportCategoryPrices => 'बाजारभाव';

  @override
  String get supportCategoryApp => 'अॅपमधील अडचण';

  @override
  String get supportCategoryOther => 'इतर';

  @override
  String get supportName => 'तुमचे नाव';

  @override
  String get supportNameInvalid => '२ ते ८० अक्षरांतील नाव टाका.';

  @override
  String get supportMobile => 'मोबाईल क्रमांक';

  @override
  String get supportMobileInvalid => '१० अंकी वैध भारतीय मोबाईल क्रमांक टाका.';

  @override
  String get supportSubject => 'विषय';

  @override
  String get supportSubjectInvalid => '१ ते ६० अक्षरांचा विषय टाका.';

  @override
  String get supportMessage => 'आम्ही कशी मदत करू शकतो?';

  @override
  String get supportMessageInvalid => '१० ते १,००० अक्षरांचा संदेश टाका.';

  @override
  String get supportSubmit => 'सहाय्य विनंती पाठवा';

  @override
  String get supportTicketSent => 'विनंती पाठवली';

  @override
  String get supportReference => 'संदर्भ क्रमांक';

  @override
  String get supportRateLimited =>
      'खूप विनंत्या झाल्या आहेत. कृपया एका तासाने पुन्हा प्रयत्न करा.';

  @override
  String get supportCallPrompt => 'तातडीने मदत हवी आहे?';

  @override
  String get backAction => 'मागे';

  @override
  String get closeAction => 'बंद करा';

  @override
  String get loginSubtitle => 'तुमचा १०-अंकी मोबाईल क्रमांक टाकून ओटीपी मिळवा.';

  @override
  String get mobileLabel => 'मोबाईल';

  @override
  String get mobileHint => '९८७६५४३२१०';

  @override
  String get mobileInvalid =>
      'कृपया १० अंकी वैध भारतीय मोबाईल क्रमांक टाका (६-९ ने सुरू होणारा).';

  @override
  String get sendOtp => 'ओटीपी पाठवा';

  @override
  String get otpLabel => '६-अंकी ओटीपी प्रविष्ट करा';

  @override
  String otpSentTo(String mobile) {
    return '+91 $mobile वर ओटीपी पाठवला आहे';
  }

  @override
  String resendOtpIn(String seconds) {
    return '$seconds सेकंदांनंतर पुन्हा पाठवा';
  }

  @override
  String get resendOtp => 'ओटीपी पुन्हा पाठवा';

  @override
  String get verifyOtp => 'पडताळणी करा व लॉगिन';

  @override
  String get changeNumber => 'मोबाईल क्रमांक बदला';

  @override
  String get registerTitle => 'शेतकरी नोंदणी';

  @override
  String get registerSubtitle =>
      'तुमचा तालुका आणि पिकांची माहिती देऊन अचूक बाजारभाव मिळवा.';

  @override
  String get fullName => 'पूर्ण नाव';

  @override
  String get district => 'जिल्हा';

  @override
  String get taluka => 'तालुका';

  @override
  String get village => 'गाव';

  @override
  String get landAcres => 'जमीन (एकर)';

  @override
  String get irrigationType => 'सिंचन प्रकार';

  @override
  String get selectCrops => 'पिके निवडा';

  @override
  String get saveAndContinue => 'नोंदणी पूर्ण करा';

  @override
  String get navHome => 'मुख्यपृष्ठ';

  @override
  String get navMarket => 'बाजारभाव';

  @override
  String get navUpdates => 'अपडेट्स';

  @override
  String get navAi => 'शेती सहाय्य';

  @override
  String get navCommunity => 'समुदाय';

  @override
  String get navProfile => 'प्रोफाइल';

  @override
  String greeting(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String get weatherCardTitle => 'आजचे हवामान';

  @override
  String get weatherNotConfigured => 'हवामान सेवा अद्याप कॉन्फिगर केलेली नाही';

  @override
  String get weatherNotConfiguredDesc =>
      'सर्व्हरवरील हवामान सेवा सुरू केल्यानंतर थेट अंदाज उपलब्ध होईल.';

  @override
  String get marketHighlights => 'आजचे प्रमुख बाजारभाव';

  @override
  String get seeAll => 'सर्व पहा';

  @override
  String get latestUpdates => 'ताज्या कृषी बातम्या';

  @override
  String get quickActions => 'झटपट सेवा';

  @override
  String get actionMarket => 'बाजारभाव';

  @override
  String get actionAi => 'कृषी सहाय्य';

  @override
  String get actionPolls => 'मतदान';

  @override
  String get actionFundraising => 'मदत निधी';

  @override
  String get filterCrop => 'पीक';

  @override
  String get filterDistrict => 'जिल्हा';

  @override
  String get filterTaluka => 'तालुका';

  @override
  String get allFilter => 'सर्व';

  @override
  String priceRange(String min, String max) {
    return 'दर पल्ला: ₹$min - ₹$max';
  }

  @override
  String get perQuintal => 'प्रति क्विंटल';

  @override
  String get verifiedBadge => 'पडताळलेले';

  @override
  String get priceHistory7d => '७ दिवस';

  @override
  String get priceHistory30d => '३० दिवस';

  @override
  String get priceTrend => 'दर कल तक्ता';

  @override
  String get searchUpdates => 'बातम्या किंवा सल्ला शोधा...';

  @override
  String get urgentBadge => 'तातडीचे';

  @override
  String get aiNewChat => 'नवीन चर्चा';

  @override
  String get aiConversations => 'मागील चर्चा';

  @override
  String get aiRename => 'नाव बदला';

  @override
  String get aiDelete => 'हटवा';

  @override
  String get aiAskHint => 'तुमचा शेतीविषयक प्रश्न विचारा...';

  @override
  String get aiSend => 'पाठवा';

  @override
  String get aiNotConfiguredTitle => 'शेती सल्ला सेवा अद्याप सुरू नाही';

  @override
  String get aiNotConfiguredDesc =>
      'सर्व्हरवरील सेवा सुरू केल्यानंतर पीक सल्ला उपलब्ध होईल.';

  @override
  String get aiStarterSoybean =>
      'सोयाबीनवरील चक्री भुंग्यासाठी काय फवारणी करावी?';

  @override
  String get aiStarterMarket => 'राहुरी आणि अहमदनगर आजचा बाजारभाव सांगा.';

  @override
  String get pollsTitle => 'शेतकरी मतदान';

  @override
  String get pollsSubtitle => 'शेती व बाजार धोरणांवर तुमचे मत नोंदवा.';

  @override
  String get voteButton => 'मत नोंदवा';

  @override
  String get votedBadge => 'मतदान झाले';

  @override
  String get pollClosed => 'मतदान बंद';

  @override
  String totalVotes(String count) {
    return '$count मते';
  }

  @override
  String daysLeft(String days) {
    return '$days दिवस बाकी';
  }

  @override
  String get fundraisingTitle => 'शेतकरी मदत निधी';

  @override
  String get fundraisingSubtitle =>
      'संकटातील शेतकरी बांधवांना थेट पारदर्शक मदत.';

  @override
  String raisedOfGoal(String raised, String goal) {
    return '₹$raised जमा / ध्येय ₹$goal';
  }

  @override
  String contributorsCount(String count) {
    return '$count योगदानकर्ते';
  }

  @override
  String get contributeNow => 'मदत करा';

  @override
  String get amountRupees => 'रक्कम (₹)';

  @override
  String get paymentMethod => 'पेमेंट पद्धत';

  @override
  String get receiptTitle => 'मदत पावती';

  @override
  String receiptCode(String code) {
    return 'पावती क्रमांक: $code';
  }

  @override
  String get statusSuccess => 'यशस्वी';

  @override
  String get statusPending => 'प्रलंबित';

  @override
  String get statusFailed => 'अयशस्वी';

  @override
  String get profileTitle => 'माझी माहिती';

  @override
  String get editProfile => 'माहिती संपादित करा';

  @override
  String get saveChanges => 'बदल जतन करा';

  @override
  String get settingsSection => 'अ‍ॅप सेटिंग्ज';

  @override
  String get languageSetting => 'भाषा';

  @override
  String get reducedMotionSetting => 'कमी हालचाल';

  @override
  String get reducedMotionDesc =>
      'स्लाइड आणि मोठे मोशन बंद करून साधा वेगवान अनुभव घ्या.';

  @override
  String get notificationsTitle => 'सूचना';

  @override
  String get markAllRead => 'सर्व वाचलेले चिन्हांकित करा';

  @override
  String get logoutAction => 'लॉगआउट करा';

  @override
  String get emptyTitle => 'माहिती उपलब्ध नाही';

  @override
  String get emptyDesc => 'सध्या या विभागात दाखवण्यासाठी कोणतीही नोंद नाही.';

  @override
  String get offlineTitle => 'इंटरनेट कनेक्शन नाही';

  @override
  String get offlineDesc => 'कृपया नेटवर्क तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get errorGeneric =>
      'माहिती लोड करताना अडचण आली. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get retryAction => 'पुन्हा प्रयत्न करा';

  @override
  String get loadMore => 'अधिक पहा';

  @override
  String get loadingMore => 'लोड होत आहे...';

  @override
  String get cancelAction => 'रद्द करा';

  @override
  String get doneAction => 'पूर्ण झाले';

  @override
  String get aiDisclaimer =>
      'टीप: कीटकनाशकांचे प्रमाण व पीक सल्ला स्थानिक कृषी अधिकाऱ्यांकडून नक्की तपासा.';

  @override
  String get aiDeleteConfirmTitle => 'चर्चा हटवायची का?';

  @override
  String get aiDeleteConfirmBody =>
      'ही चर्चा आणि त्यातील सर्व संदेश कायमचे हटवले जातील.';

  @override
  String get farmAiEntryTitle => 'शेतीविषयक सहाय्यकाला विचारा';

  @override
  String get farmAiEntrySubtitle =>
      'रोग, खते आणि बाजारभावाबद्दल झटपट कृषी मार्गदर्शन';

  @override
  String get reviewContribution => 'मदतीचे पुनरावलोकन करा';

  @override
  String get confirmAndPay => 'पुष्टी करा व पेमेंट करा';

  @override
  String get editAmount => 'रक्कम बदला';

  @override
  String get paymentNotConfiguredTitle => 'पेमेंट गेटवे कॉन्फिगर केलेले नाही';

  @override
  String get paymentNotConfiguredDesc =>
      'प्रत्यक्ष योगदान स्वीकारण्यासाठी सर्व्हरवर सुरक्षित पेमेंट सेवा सुरू करा.';

  @override
  String get unreadBadge => 'नवीन';

  @override
  String get notFoundTitle => 'हे पृष्ठ सापडले नाही';

  @override
  String get notFoundDescription => 'तुम्ही मागितलेले पृष्ठ उपलब्ध नाही.';

  @override
  String get goHome => 'मुख्यपृष्ठावर जा';

  @override
  String get adminDashboardTitle => 'प्रशासन आढावा';

  @override
  String get adminDbUp => 'माहितीकोष कार्यरत';

  @override
  String get adminDbDown => 'माहितीकोष बंद';

  @override
  String get adminTotalFarmers => 'नोंदणीकृत शेतकरी';

  @override
  String get adminPendingReports => 'प्रलंबित तपासणी';

  @override
  String get adminApprovalsToday => 'आजची मंजुरी';

  @override
  String get adminActiveMarkets => 'सक्रिय बाजार';

  @override
  String get adminTotalPolls => 'शेतकरी मतदान';

  @override
  String get adminOpenManagement => 'प्रशासन साधने उघडा';

  @override
  String get onboardingWhatWeNeed => 'काय माहिती हवी आहे';

  @override
  String get onboardingWhyWeNeed => 'का आवश्यक आहे';

  @override
  String get onboardingSubmit => 'सबमिट करा';

  @override
  String get onboardingLater => 'नंतर';

  @override
  String get onboardingStep1Input => 'पूर्ण नाव (२ ते ८० अक्षरे)';

  @override
  String get onboardingStep1Hint => 'उदा. पांडुरंग जाधव';

  @override
  String get onboardingStep1Why =>
      'प्रमाणपत्र, अर्ज आणि शासकीय योजनांसाठी तुमचे पूर्ण नाव आवश्यक आहे.';

  @override
  String get onboardingStep2Input => 'तुमचा जिल्हा निवडा';

  @override
  String get onboardingStep2Why =>
      'तुमच्या जिल्ह्यातील बाजार भाव आणि हवामान माहिती दाखवण्यासाठी.';

  @override
  String get onboardingStep3Input => 'तुमचा तालुका निवडा';

  @override
  String get onboardingStep3Why =>
      'तुमच्या तालुक्यातील APMC बाजार निवडण्यासाठी.';

  @override
  String get onboardingStep4Input => 'तुमच्या गावाचे नाव';

  @override
  String get onboardingStep4Hint => 'उदा. राहुरी खुर्द';

  @override
  String get onboardingStep4Why => 'स्थानिक अपडेट्स आणि संपर्कासाठी.';

  @override
  String get onboardingStep5Input =>
      'तुमची मुख्य पिके निवडा (एकापेक्षा जास्त चालतील)';

  @override
  String get onboardingStep5Why =>
      'तुमच्या पिकांशी संबंधित बाजार भाव आणि सूचनांसाठी.';

  @override
  String get onboardingStep6Input => 'शेतजमीन एकरमध्ये (० ते ५००)';

  @override
  String get onboardingStep6Hint => 'उदा. ४.५';

  @override
  String get onboardingStep6Why => 'नफा अंदाज आणि निविष्ठा शिफारसीसाठी.';

  @override
  String get onboardingStep7Input => 'सिंचनाचा मुख्य प्रकार निवडा';

  @override
  String get onboardingStep7Why => 'पाणी व्यवस्थापन सल्ल्यासाठी.';

  @override
  String get onboardingNameInvalid => '२ ते ८० अक्षरांतील पूर्ण नाव टाका.';

  @override
  String get onboardingVillageInvalid =>
      'पुढे जाण्यासाठी तुमच्या गावाचे नाव टाका.';

  @override
  String get onboardingLandInvalid => 'कृपया ० ते ५०० एकर दरम्यान जमीन नोंदवा.';

  @override
  String get farmerRoleBadge => 'शेतकरी';

  @override
  String acresShort(String acres) {
    return '$acres एकर';
  }

  @override
  String get langShortMr => 'म';

  @override
  String get langShortEn => 'इं';

  @override
  String get defaultBadge => 'मूळ';

  @override
  String devOtpBadge(String otp) {
    return 'तात्पुरता OTP: $otp';
  }

  @override
  String get paymentMethodUpi => 'युपीआय';

  @override
  String get paymentMethodCard => 'कार्ड';

  @override
  String get minContributionAmount => 'किमान ₹५० योगदान आवश्यक';

  @override
  String optionVotesSummary(String pct, String votes) {
    return '$pct% ($votes)';
  }

  @override
  String rupeesAmount(String amount) {
    return '₹$amount';
  }

  @override
  String get sessionExpiredNotice =>
      'तुमचे सत्र संपले आहे. कृपया पुन्हा लॉगिन करा.';

  @override
  String get adminPortalLabel => 'प्रशासन कक्ष';

  @override
  String get adminNavDashboard => 'आढावा';

  @override
  String get adminNavUsers => 'शेतकरी';

  @override
  String get adminNavReports => 'अहवाल';

  @override
  String get adminNavMarkets => 'बाजारभाव';

  @override
  String get adminNavContent => 'घोषणा';

  @override
  String get adminNavSettings => 'सेटिंग्ज';

  @override
  String get adminSearchUsers => 'नाव किंवा मोबाईल शोधा...';

  @override
  String get adminAllStatus => 'सर्व स्थिती';

  @override
  String get adminStatusActive => 'सक्रिय';

  @override
  String get adminStatusSuspended => 'निलंबित';

  @override
  String get adminStatusSubmitted => 'प्रलंबित';

  @override
  String get adminStatusApproved => 'मंजूर';

  @override
  String get adminStatusRejected => 'नाकारलेले';

  @override
  String get adminSuspendAction => 'निलंबित करा';

  @override
  String get adminActivateAction => 'सक्रिय करा';

  @override
  String get adminApproveAction => 'मंजूर करा';

  @override
  String get adminRejectAction => 'नाकारा';

  @override
  String get adminRejectReasonTitle => 'नाकारण्याचे कारण';

  @override
  String get adminRejectReasonHint => 'कारण नमूद करा (आवश्यक)';

  @override
  String get adminAddMarketPrice => 'नवीन दर';

  @override
  String get adminEditMarketPrice => 'दर संपादन';

  @override
  String get adminCropMrLabel => 'पीक (मराठी)';

  @override
  String get adminCropEnLabel => 'पीक (मराठी व इतर)';

  @override
  String get adminMarketNameLabel => 'APMC बाजार नाव';

  @override
  String get adminMinPriceLabel => 'किमान दर';

  @override
  String get adminAvgPriceLabel => 'सरासरी दर';

  @override
  String get adminMaxPriceLabel => 'कमाल दर';

  @override
  String get adminPriceOrderError =>
      'किमान <= सरासरी <= कमाल असे योग्य दर टाका.';

  @override
  String get adminDeleteAction => 'हटवा';

  @override
  String get adminEditAction => 'संपादित करा';

  @override
  String get adminAddAnnouncement => 'नवीन घोषणा';

  @override
  String get adminEditAnnouncement => 'घोषणा संपादन';

  @override
  String get adminTitleLabel => 'शीर्षक';

  @override
  String get adminCategoryLabel => 'वर्ग';

  @override
  String get adminLocationLabel => 'ठिकाण';

  @override
  String get adminSummaryLabel => 'तपशील';

  @override
  String get adminUrgentToggle => 'तातडीची सूचना';

  @override
  String get adminPublishToggle => 'लगेच प्रकाशित करा';

  @override
  String get adminPublishAction => 'प्रकाशित करा';

  @override
  String get adminUnpublishAction => 'अप्रकाशित करा';

  @override
  String get adminPollsHeading => 'मतदान व्यवस्थापन';

  @override
  String get adminNewPoll => 'नवीन मतदान';

  @override
  String get adminPollQuestion => 'मतदान प्रश्न';

  @override
  String get adminPollOptionsHint => 'पर्याय (प्रत्येक ओळीवर एक, किमान २)';

  @override
  String get adminClosePoll => 'मतदान बंद करा';

  @override
  String get adminReopenPoll => 'पुन्हा सुरू करा';

  @override
  String get adminMaintenanceMode => 'मेंटेनन्स मोड';

  @override
  String get adminOtpExpiry => 'OTP मुदत (मिनिटे)';

  @override
  String get adminSupportHours => 'मदत केंद्र वेळ';

  @override
  String get adminMaxUpload => 'कमाल आकार (मेगाबाइट)';

  @override
  String get adminSaveSettings => 'सेटिंग्ज जतन करा';

  @override
  String get adminActionSuccess => 'माहिती यशस्वीरीत्या अद्ययावत झाली.';

  @override
  String get adminExportCsv => 'अहवाल तक्ता डाउनलोड करा';

  @override
  String get adminRecentQueue => 'अलीकडील अहवाल रांग';

  @override
  String get adminWeeklyActivity => 'मागील ७ दिवसांची नोंदणी';

  @override
  String get createAction => 'तयार करा';

  @override
  String get viewAction => 'पहा';

  @override
  String get reasonLabel => 'कारण';

  @override
  String get statusLabel => 'स्थिती';

  @override
  String percentLabel(String pct) {
    return '$pct%';
  }
}
