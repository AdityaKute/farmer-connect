import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_mr.dart';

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
    Locale('mr'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In mr, this message translates to:
  /// **'फार्मर कनेक्ट'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In mr, this message translates to:
  /// **'महाराष्ट्रातील शेतकऱ्यांसाठी थेट बाजारभाव, हवामान आणि कृषी सल्ला'**
  String get appTagline;

  /// No description provided for @chooseLanguage.
  ///
  /// In mr, this message translates to:
  /// **'तुमची भाषा निवडा'**
  String get chooseLanguage;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In mr, this message translates to:
  /// **'तुम्ही ही भाषा नंतर सेटिंग्जमधून कधीही बदलू शकता.'**
  String get chooseLanguageSubtitle;

  /// No description provided for @langMarathi.
  ///
  /// In mr, this message translates to:
  /// **'मराठी'**
  String get langMarathi;

  /// No description provided for @langMarathiDesc.
  ///
  /// In mr, this message translates to:
  /// **'शेतकरी मित्रांच्या सोयीसाठी संपूर्ण मराठीत'**
  String get langMarathiDesc;

  /// No description provided for @langEnglish.
  ///
  /// In mr, this message translates to:
  /// **'इंग्रजी'**
  String get langEnglish;

  /// No description provided for @langEnglishDesc.
  ///
  /// In mr, this message translates to:
  /// **'शेतकऱ्यांसाठी सर्व सेवा स्पष्ट इंग्रजीत'**
  String get langEnglishDesc;

  /// No description provided for @continueAction.
  ///
  /// In mr, this message translates to:
  /// **'पुढे जा'**
  String get continueAction;

  /// No description provided for @skipAction.
  ///
  /// In mr, this message translates to:
  /// **'नंतर'**
  String get skipAction;

  /// No description provided for @loginTitle.
  ///
  /// In mr, this message translates to:
  /// **'शेतकरी लॉगिन'**
  String get loginTitle;

  /// No description provided for @accountSuspendedTitle.
  ///
  /// In mr, this message translates to:
  /// **'खाते निलंबित आहे'**
  String get accountSuspendedTitle;

  /// No description provided for @suspendedReasonRoleRemoved.
  ///
  /// In mr, this message translates to:
  /// **'ही खाते श्रेणी बंद केल्यामुळे निलंबित करण्यात आले आहे.'**
  String get suspendedReasonRoleRemoved;

  /// No description provided for @supportCallNow.
  ///
  /// In mr, this message translates to:
  /// **'आत्ता कॉल करा'**
  String get supportCallNow;

  /// No description provided for @supportCallSemantics.
  ///
  /// In mr, this message translates to:
  /// **'सहाय्य केंद्रावर कॉल करा'**
  String get supportCallSemantics;

  /// No description provided for @supportCallUnavailable.
  ///
  /// In mr, this message translates to:
  /// **'या उपकरणावर कॉल करता येत नाही. {phone} कॉपी करा.'**
  String supportCallUnavailable(String phone);

  /// No description provided for @copyNumber.
  ///
  /// In mr, this message translates to:
  /// **'क्रमांक कॉपी करा'**
  String get copyNumber;

  /// No description provided for @supportTitle.
  ///
  /// In mr, this message translates to:
  /// **'संपर्क साधा'**
  String get supportTitle;

  /// No description provided for @needHelpTitle.
  ///
  /// In mr, this message translates to:
  /// **'मदत हवी आहे?'**
  String get needHelpTitle;

  /// No description provided for @needHelpSubtitle.
  ///
  /// In mr, this message translates to:
  /// **'सहाय्य सकाळी ८ ते रात्री ८'**
  String get needHelpSubtitle;

  /// No description provided for @contactUsLink.
  ///
  /// In mr, this message translates to:
  /// **'संपर्क साधा'**
  String get contactUsLink;

  /// No description provided for @supportSubtitle.
  ///
  /// In mr, this message translates to:
  /// **'तुमची अडचण सांगा; आमची टीम तुमच्याशी संपर्क साधेल.'**
  String get supportSubtitle;

  /// No description provided for @supportCategory.
  ///
  /// In mr, this message translates to:
  /// **'विनंतीचा प्रकार'**
  String get supportCategory;

  /// No description provided for @supportCategoryAccount.
  ///
  /// In mr, this message translates to:
  /// **'खाते'**
  String get supportCategoryAccount;

  /// No description provided for @supportCategoryPrices.
  ///
  /// In mr, this message translates to:
  /// **'बाजारभाव'**
  String get supportCategoryPrices;

  /// No description provided for @supportCategoryApp.
  ///
  /// In mr, this message translates to:
  /// **'अॅपमधील अडचण'**
  String get supportCategoryApp;

  /// No description provided for @supportCategoryOther.
  ///
  /// In mr, this message translates to:
  /// **'इतर'**
  String get supportCategoryOther;

  /// No description provided for @supportName.
  ///
  /// In mr, this message translates to:
  /// **'तुमचे नाव'**
  String get supportName;

  /// No description provided for @supportNameInvalid.
  ///
  /// In mr, this message translates to:
  /// **'२ ते ८० अक्षरांतील नाव टाका.'**
  String get supportNameInvalid;

  /// No description provided for @supportMobile.
  ///
  /// In mr, this message translates to:
  /// **'मोबाईल क्रमांक'**
  String get supportMobile;

  /// No description provided for @supportMobileInvalid.
  ///
  /// In mr, this message translates to:
  /// **'१० अंकी वैध भारतीय मोबाईल क्रमांक टाका.'**
  String get supportMobileInvalid;

  /// No description provided for @supportSubject.
  ///
  /// In mr, this message translates to:
  /// **'विषय'**
  String get supportSubject;

  /// No description provided for @supportSubjectInvalid.
  ///
  /// In mr, this message translates to:
  /// **'१ ते ६० अक्षरांचा विषय टाका.'**
  String get supportSubjectInvalid;

  /// No description provided for @supportMessage.
  ///
  /// In mr, this message translates to:
  /// **'आम्ही कशी मदत करू शकतो?'**
  String get supportMessage;

  /// No description provided for @supportMessageInvalid.
  ///
  /// In mr, this message translates to:
  /// **'१० ते १,००० अक्षरांचा संदेश टाका.'**
  String get supportMessageInvalid;

  /// No description provided for @supportSubmit.
  ///
  /// In mr, this message translates to:
  /// **'सहाय्य विनंती पाठवा'**
  String get supportSubmit;

  /// No description provided for @supportTicketSent.
  ///
  /// In mr, this message translates to:
  /// **'विनंती पाठवली'**
  String get supportTicketSent;

  /// No description provided for @supportReference.
  ///
  /// In mr, this message translates to:
  /// **'संदर्भ क्रमांक'**
  String get supportReference;

  /// No description provided for @supportRateLimited.
  ///
  /// In mr, this message translates to:
  /// **'खूप विनंत्या झाल्या आहेत. कृपया एका तासाने पुन्हा प्रयत्न करा.'**
  String get supportRateLimited;

  /// No description provided for @supportCallPrompt.
  ///
  /// In mr, this message translates to:
  /// **'तातडीने मदत हवी आहे?'**
  String get supportCallPrompt;

  /// No description provided for @backAction.
  ///
  /// In mr, this message translates to:
  /// **'मागे'**
  String get backAction;

  /// No description provided for @closeAction.
  ///
  /// In mr, this message translates to:
  /// **'बंद करा'**
  String get closeAction;

  /// No description provided for @loginSubtitle.
  ///
  /// In mr, this message translates to:
  /// **'तुमचा १०-अंकी मोबाईल क्रमांक टाकून ओटीपी मिळवा.'**
  String get loginSubtitle;

  /// No description provided for @mobileLabel.
  ///
  /// In mr, this message translates to:
  /// **'मोबाईल क्रमांक'**
  String get mobileLabel;

  /// No description provided for @mobileHint.
  ///
  /// In mr, this message translates to:
  /// **'९८७६५४३२१०'**
  String get mobileHint;

  /// No description provided for @mobileInvalid.
  ///
  /// In mr, this message translates to:
  /// **'कृपया १० अंकी वैध भारतीय मोबाईल क्रमांक टाका (६-९ ने सुरू होणारा).'**
  String get mobileInvalid;

  /// No description provided for @sendOtp.
  ///
  /// In mr, this message translates to:
  /// **'ओटीपी पाठवा'**
  String get sendOtp;

  /// No description provided for @otpLabel.
  ///
  /// In mr, this message translates to:
  /// **'६-अंकी ओटीपी प्रविष्ट करा'**
  String get otpLabel;

  /// No description provided for @otpSentTo.
  ///
  /// In mr, this message translates to:
  /// **'+91 {mobile} वर ओटीपी पाठवला आहे'**
  String otpSentTo(String mobile);

  /// No description provided for @resendOtpIn.
  ///
  /// In mr, this message translates to:
  /// **'{seconds} सेकंदांनंतर पुन्हा पाठवा'**
  String resendOtpIn(String seconds);

  /// No description provided for @resendOtp.
  ///
  /// In mr, this message translates to:
  /// **'ओटीपी पुन्हा पाठवा'**
  String get resendOtp;

  /// No description provided for @verifyOtp.
  ///
  /// In mr, this message translates to:
  /// **'पडताळणी करा व लॉगिन'**
  String get verifyOtp;

  /// No description provided for @changeNumber.
  ///
  /// In mr, this message translates to:
  /// **'मोबाईल क्रमांक बदला'**
  String get changeNumber;

  /// No description provided for @registerTitle.
  ///
  /// In mr, this message translates to:
  /// **'शेतकरी नोंदणी'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In mr, this message translates to:
  /// **'तुमचा तालुका आणि पिकांची माहिती देऊन अचूक बाजारभाव मिळवा.'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In mr, this message translates to:
  /// **'पूर्ण नाव'**
  String get fullName;

  /// No description provided for @district.
  ///
  /// In mr, this message translates to:
  /// **'जिल्हा'**
  String get district;

  /// No description provided for @taluka.
  ///
  /// In mr, this message translates to:
  /// **'तालुका'**
  String get taluka;

  /// No description provided for @village.
  ///
  /// In mr, this message translates to:
  /// **'गाव'**
  String get village;

  /// No description provided for @landAcres.
  ///
  /// In mr, this message translates to:
  /// **'जमीन (एकर)'**
  String get landAcres;

  /// No description provided for @irrigationType.
  ///
  /// In mr, this message translates to:
  /// **'सिंचन प्रकार'**
  String get irrigationType;

  /// No description provided for @selectCrops.
  ///
  /// In mr, this message translates to:
  /// **'पिके निवडा'**
  String get selectCrops;

  /// No description provided for @saveAndContinue.
  ///
  /// In mr, this message translates to:
  /// **'नोंदणी पूर्ण करा'**
  String get saveAndContinue;

  /// No description provided for @navHome.
  ///
  /// In mr, this message translates to:
  /// **'मुख्यपृष्ठ'**
  String get navHome;

  /// No description provided for @navMarket.
  ///
  /// In mr, this message translates to:
  /// **'बाजारभाव'**
  String get navMarket;

  /// No description provided for @navUpdates.
  ///
  /// In mr, this message translates to:
  /// **'अपडेट्स'**
  String get navUpdates;

  /// No description provided for @navAi.
  ///
  /// In mr, this message translates to:
  /// **'शेती सहाय्य'**
  String get navAi;

  /// No description provided for @navCommunity.
  ///
  /// In mr, this message translates to:
  /// **'समुदाय'**
  String get navCommunity;

  /// No description provided for @navProfile.
  ///
  /// In mr, this message translates to:
  /// **'प्रोफाइल'**
  String get navProfile;

  /// No description provided for @greeting.
  ///
  /// In mr, this message translates to:
  /// **'नमस्कार, {name}'**
  String greeting(String name);

  /// No description provided for @weatherCardTitle.
  ///
  /// In mr, this message translates to:
  /// **'आजचे हवामान'**
  String get weatherCardTitle;

  /// No description provided for @weatherNotConfigured.
  ///
  /// In mr, this message translates to:
  /// **'हवामान सेवा अद्याप कॉन्फिगर केलेली नाही'**
  String get weatherNotConfigured;

  /// No description provided for @weatherNotConfiguredDesc.
  ///
  /// In mr, this message translates to:
  /// **'सर्व्हरवरील हवामान सेवा सुरू केल्यानंतर थेट अंदाज उपलब्ध होईल.'**
  String get weatherNotConfiguredDesc;

  /// No description provided for @marketHighlights.
  ///
  /// In mr, this message translates to:
  /// **'आजचे प्रमुख बाजारभाव'**
  String get marketHighlights;

  /// No description provided for @seeAll.
  ///
  /// In mr, this message translates to:
  /// **'सर्व पहा'**
  String get seeAll;

  /// No description provided for @latestUpdates.
  ///
  /// In mr, this message translates to:
  /// **'ताज्या कृषी बातम्या'**
  String get latestUpdates;

  /// No description provided for @quickActions.
  ///
  /// In mr, this message translates to:
  /// **'झटपट सेवा'**
  String get quickActions;

  /// No description provided for @actionMarket.
  ///
  /// In mr, this message translates to:
  /// **'बाजारभाव'**
  String get actionMarket;

  /// No description provided for @actionAi.
  ///
  /// In mr, this message translates to:
  /// **'कृषी सहाय्य'**
  String get actionAi;

  /// No description provided for @actionPolls.
  ///
  /// In mr, this message translates to:
  /// **'मतदान'**
  String get actionPolls;

  /// No description provided for @actionFundraising.
  ///
  /// In mr, this message translates to:
  /// **'मदत निधी'**
  String get actionFundraising;

  /// No description provided for @filterCrop.
  ///
  /// In mr, this message translates to:
  /// **'पीक'**
  String get filterCrop;

  /// No description provided for @filterDistrict.
  ///
  /// In mr, this message translates to:
  /// **'जिल्हा'**
  String get filterDistrict;

  /// No description provided for @filterTaluka.
  ///
  /// In mr, this message translates to:
  /// **'तालुका'**
  String get filterTaluka;

  /// No description provided for @allFilter.
  ///
  /// In mr, this message translates to:
  /// **'सर्व'**
  String get allFilter;

  /// No description provided for @priceRange.
  ///
  /// In mr, this message translates to:
  /// **'दर पल्ला: ₹{min} - ₹{max}'**
  String priceRange(String min, String max);

  /// No description provided for @perQuintal.
  ///
  /// In mr, this message translates to:
  /// **'प्रति क्विंटल'**
  String get perQuintal;

  /// No description provided for @verifiedBadge.
  ///
  /// In mr, this message translates to:
  /// **'पडताळलेले'**
  String get verifiedBadge;

  /// No description provided for @priceHistory7d.
  ///
  /// In mr, this message translates to:
  /// **'७ दिवस'**
  String get priceHistory7d;

  /// No description provided for @priceHistory30d.
  ///
  /// In mr, this message translates to:
  /// **'३० दिवस'**
  String get priceHistory30d;

  /// No description provided for @priceTrend.
  ///
  /// In mr, this message translates to:
  /// **'दर कल तक्ता'**
  String get priceTrend;

  /// No description provided for @searchUpdates.
  ///
  /// In mr, this message translates to:
  /// **'बातम्या किंवा सल्ला शोधा...'**
  String get searchUpdates;

  /// No description provided for @urgentBadge.
  ///
  /// In mr, this message translates to:
  /// **'तातडीचे'**
  String get urgentBadge;

  /// No description provided for @aiNewChat.
  ///
  /// In mr, this message translates to:
  /// **'नवीन चर्चा'**
  String get aiNewChat;

  /// No description provided for @aiConversations.
  ///
  /// In mr, this message translates to:
  /// **'मागील चर्चा'**
  String get aiConversations;

  /// No description provided for @aiRename.
  ///
  /// In mr, this message translates to:
  /// **'नाव बदला'**
  String get aiRename;

  /// No description provided for @aiDelete.
  ///
  /// In mr, this message translates to:
  /// **'हटवा'**
  String get aiDelete;

  /// No description provided for @aiAskHint.
  ///
  /// In mr, this message translates to:
  /// **'तुमचा शेतीविषयक प्रश्न विचारा...'**
  String get aiAskHint;

  /// No description provided for @aiSend.
  ///
  /// In mr, this message translates to:
  /// **'पाठवा'**
  String get aiSend;

  /// No description provided for @aiNotConfiguredTitle.
  ///
  /// In mr, this message translates to:
  /// **'शेती सल्ला सेवा अद्याप सुरू नाही'**
  String get aiNotConfiguredTitle;

  /// No description provided for @aiNotConfiguredDesc.
  ///
  /// In mr, this message translates to:
  /// **'सर्व्हरवरील सेवा सुरू केल्यानंतर पीक सल्ला उपलब्ध होईल.'**
  String get aiNotConfiguredDesc;

  /// No description provided for @aiStarterSoybean.
  ///
  /// In mr, this message translates to:
  /// **'सोयाबीनवरील चक्री भुंग्यासाठी काय फवारणी करावी?'**
  String get aiStarterSoybean;

  /// No description provided for @aiStarterMarket.
  ///
  /// In mr, this message translates to:
  /// **'राहुरी आणि अहमदनगर आजचा बाजारभाव सांगा.'**
  String get aiStarterMarket;

  /// No description provided for @pollsTitle.
  ///
  /// In mr, this message translates to:
  /// **'शेतकरी मतदान'**
  String get pollsTitle;

  /// No description provided for @pollsSubtitle.
  ///
  /// In mr, this message translates to:
  /// **'शेती व बाजार धोरणांवर तुमचे मत नोंदवा.'**
  String get pollsSubtitle;

  /// No description provided for @voteButton.
  ///
  /// In mr, this message translates to:
  /// **'मत नोंदवा'**
  String get voteButton;

  /// No description provided for @votedBadge.
  ///
  /// In mr, this message translates to:
  /// **'मतदान झाले'**
  String get votedBadge;

  /// No description provided for @pollClosed.
  ///
  /// In mr, this message translates to:
  /// **'मतदान बंद'**
  String get pollClosed;

  /// No description provided for @totalVotes.
  ///
  /// In mr, this message translates to:
  /// **'{count} मते'**
  String totalVotes(String count);

  /// No description provided for @daysLeft.
  ///
  /// In mr, this message translates to:
  /// **'{days} दिवस बाकी'**
  String daysLeft(String days);

  /// No description provided for @fundraisingTitle.
  ///
  /// In mr, this message translates to:
  /// **'शेतकरी मदत निधी'**
  String get fundraisingTitle;

  /// No description provided for @fundraisingSubtitle.
  ///
  /// In mr, this message translates to:
  /// **'संकटातील शेतकरी बांधवांना थेट पारदर्शक मदत.'**
  String get fundraisingSubtitle;

  /// No description provided for @raisedOfGoal.
  ///
  /// In mr, this message translates to:
  /// **'₹{raised} जमा / ध्येय ₹{goal}'**
  String raisedOfGoal(String raised, String goal);

  /// No description provided for @contributorsCount.
  ///
  /// In mr, this message translates to:
  /// **'{count} योगदानकर्ते'**
  String contributorsCount(String count);

  /// No description provided for @contributeNow.
  ///
  /// In mr, this message translates to:
  /// **'मदत करा'**
  String get contributeNow;

  /// No description provided for @amountRupees.
  ///
  /// In mr, this message translates to:
  /// **'रक्कम (₹)'**
  String get amountRupees;

  /// No description provided for @paymentMethod.
  ///
  /// In mr, this message translates to:
  /// **'पेमेंट पद्धत'**
  String get paymentMethod;

  /// No description provided for @receiptTitle.
  ///
  /// In mr, this message translates to:
  /// **'मदत पावती'**
  String get receiptTitle;

  /// No description provided for @receiptCode.
  ///
  /// In mr, this message translates to:
  /// **'पावती क्रमांक: {code}'**
  String receiptCode(String code);

  /// No description provided for @statusSuccess.
  ///
  /// In mr, this message translates to:
  /// **'यशस्वी'**
  String get statusSuccess;

  /// No description provided for @statusPending.
  ///
  /// In mr, this message translates to:
  /// **'प्रलंबित'**
  String get statusPending;

  /// No description provided for @statusFailed.
  ///
  /// In mr, this message translates to:
  /// **'अयशस्वी'**
  String get statusFailed;

  /// No description provided for @profileTitle.
  ///
  /// In mr, this message translates to:
  /// **'माझी माहिती'**
  String get profileTitle;

  /// No description provided for @editProfile.
  ///
  /// In mr, this message translates to:
  /// **'माहिती संपादित करा'**
  String get editProfile;

  /// No description provided for @saveChanges.
  ///
  /// In mr, this message translates to:
  /// **'बदल जतन करा'**
  String get saveChanges;

  /// No description provided for @settingsSection.
  ///
  /// In mr, this message translates to:
  /// **'अ‍ॅप सेटिंग्ज'**
  String get settingsSection;

  /// No description provided for @languageSetting.
  ///
  /// In mr, this message translates to:
  /// **'भाषा'**
  String get languageSetting;

  /// No description provided for @reducedMotionSetting.
  ///
  /// In mr, this message translates to:
  /// **'कमी हालचाल'**
  String get reducedMotionSetting;

  /// No description provided for @reducedMotionDesc.
  ///
  /// In mr, this message translates to:
  /// **'स्लाइड आणि मोठे मोशन बंद करून साधा वेगवान अनुभव घ्या.'**
  String get reducedMotionDesc;

  /// No description provided for @notificationsTitle.
  ///
  /// In mr, this message translates to:
  /// **'सूचना'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In mr, this message translates to:
  /// **'सर्व वाचलेले चिन्हांकित करा'**
  String get markAllRead;

  /// No description provided for @logoutAction.
  ///
  /// In mr, this message translates to:
  /// **'लॉगआउट करा'**
  String get logoutAction;

  /// No description provided for @emptyTitle.
  ///
  /// In mr, this message translates to:
  /// **'माहिती उपलब्ध नाही'**
  String get emptyTitle;

  /// No description provided for @emptyDesc.
  ///
  /// In mr, this message translates to:
  /// **'सध्या या विभागात दाखवण्यासाठी कोणतीही नोंद नाही.'**
  String get emptyDesc;

  /// No description provided for @offlineTitle.
  ///
  /// In mr, this message translates to:
  /// **'इंटरनेट कनेक्शन नाही'**
  String get offlineTitle;

  /// No description provided for @offlineDesc.
  ///
  /// In mr, this message translates to:
  /// **'कृपया नेटवर्क तपासा आणि पुन्हा प्रयत्न करा.'**
  String get offlineDesc;

  /// No description provided for @errorGeneric.
  ///
  /// In mr, this message translates to:
  /// **'माहिती लोड करताना अडचण आली. कृपया पुन्हा प्रयत्न करा.'**
  String get errorGeneric;

  /// No description provided for @retryAction.
  ///
  /// In mr, this message translates to:
  /// **'पुन्हा प्रयत्न करा'**
  String get retryAction;

  /// No description provided for @loadMore.
  ///
  /// In mr, this message translates to:
  /// **'अधिक पहा'**
  String get loadMore;

  /// No description provided for @loadingMore.
  ///
  /// In mr, this message translates to:
  /// **'लोड होत आहे...'**
  String get loadingMore;

  /// No description provided for @cancelAction.
  ///
  /// In mr, this message translates to:
  /// **'रद्द करा'**
  String get cancelAction;

  /// No description provided for @doneAction.
  ///
  /// In mr, this message translates to:
  /// **'पूर्ण झाले'**
  String get doneAction;

  /// No description provided for @aiDisclaimer.
  ///
  /// In mr, this message translates to:
  /// **'टीप: कीटकनाशकांचे प्रमाण व पीक सल्ला स्थानिक कृषी अधिकाऱ्यांकडून नक्की तपासा.'**
  String get aiDisclaimer;

  /// No description provided for @aiDeleteConfirmTitle.
  ///
  /// In mr, this message translates to:
  /// **'चर्चा हटवायची का?'**
  String get aiDeleteConfirmTitle;

  /// No description provided for @aiDeleteConfirmBody.
  ///
  /// In mr, this message translates to:
  /// **'ही चर्चा आणि त्यातील सर्व संदेश कायमचे हटवले जातील.'**
  String get aiDeleteConfirmBody;

  /// No description provided for @farmAiEntryTitle.
  ///
  /// In mr, this message translates to:
  /// **'शेतीविषयक सहाय्यकाला विचारा'**
  String get farmAiEntryTitle;

  /// No description provided for @farmAiEntrySubtitle.
  ///
  /// In mr, this message translates to:
  /// **'रोग, खते आणि बाजारभावाबद्दल झटपट कृषी मार्गदर्शन'**
  String get farmAiEntrySubtitle;

  /// No description provided for @reviewContribution.
  ///
  /// In mr, this message translates to:
  /// **'मदतीचे पुनरावलोकन करा'**
  String get reviewContribution;

  /// No description provided for @confirmAndPay.
  ///
  /// In mr, this message translates to:
  /// **'पुष्टी करा व पेमेंट करा'**
  String get confirmAndPay;

  /// No description provided for @editAmount.
  ///
  /// In mr, this message translates to:
  /// **'रक्कम बदला'**
  String get editAmount;

  /// No description provided for @paymentNotConfiguredTitle.
  ///
  /// In mr, this message translates to:
  /// **'पेमेंट गेटवे कॉन्फिगर केलेले नाही'**
  String get paymentNotConfiguredTitle;

  /// No description provided for @paymentNotConfiguredDesc.
  ///
  /// In mr, this message translates to:
  /// **'प्रत्यक्ष योगदान स्वीकारण्यासाठी सर्व्हरवर सुरक्षित पेमेंट सेवा सुरू करा.'**
  String get paymentNotConfiguredDesc;

  /// No description provided for @unreadBadge.
  ///
  /// In mr, this message translates to:
  /// **'नवीन'**
  String get unreadBadge;

  /// No description provided for @notFoundTitle.
  ///
  /// In mr, this message translates to:
  /// **'हे पृष्ठ सापडले नाही'**
  String get notFoundTitle;

  /// No description provided for @notFoundDescription.
  ///
  /// In mr, this message translates to:
  /// **'तुम्ही मागितलेले पृष्ठ उपलब्ध नाही.'**
  String get notFoundDescription;

  /// No description provided for @goHome.
  ///
  /// In mr, this message translates to:
  /// **'मुख्यपृष्ठावर जा'**
  String get goHome;

  /// No description provided for @adminDashboardTitle.
  ///
  /// In mr, this message translates to:
  /// **'प्रशासन आढावा'**
  String get adminDashboardTitle;

  /// No description provided for @adminDbUp.
  ///
  /// In mr, this message translates to:
  /// **'माहितीकोष कार्यरत'**
  String get adminDbUp;

  /// No description provided for @adminDbDown.
  ///
  /// In mr, this message translates to:
  /// **'माहितीकोष बंद'**
  String get adminDbDown;

  /// No description provided for @adminTotalFarmers.
  ///
  /// In mr, this message translates to:
  /// **'नोंदणीकृत शेतकरी'**
  String get adminTotalFarmers;

  /// No description provided for @adminPendingReports.
  ///
  /// In mr, this message translates to:
  /// **'प्रलंबित तपासणी'**
  String get adminPendingReports;

  /// No description provided for @adminApprovalsToday.
  ///
  /// In mr, this message translates to:
  /// **'आजची मंजुरी'**
  String get adminApprovalsToday;

  /// No description provided for @adminActiveMarkets.
  ///
  /// In mr, this message translates to:
  /// **'सक्रिय बाजार'**
  String get adminActiveMarkets;

  /// No description provided for @adminTotalPolls.
  ///
  /// In mr, this message translates to:
  /// **'शेतकरी मतदान'**
  String get adminTotalPolls;

  /// No description provided for @adminOpenManagement.
  ///
  /// In mr, this message translates to:
  /// **'प्रशासन साधने उघडा'**
  String get adminOpenManagement;

  /// No description provided for @onboardingWhatWeNeed.
  ///
  /// In mr, this message translates to:
  /// **'काय माहिती हवी आहे'**
  String get onboardingWhatWeNeed;

  /// No description provided for @onboardingWhyWeNeed.
  ///
  /// In mr, this message translates to:
  /// **'का आवश्यक आहे'**
  String get onboardingWhyWeNeed;

  /// No description provided for @onboardingSubmit.
  ///
  /// In mr, this message translates to:
  /// **'सबमिट करा'**
  String get onboardingSubmit;

  /// No description provided for @onboardingLater.
  ///
  /// In mr, this message translates to:
  /// **'नंतर'**
  String get onboardingLater;

  /// No description provided for @onboardingStep1Input.
  ///
  /// In mr, this message translates to:
  /// **'पूर्ण नाव (२ ते ८० अक्षरे)'**
  String get onboardingStep1Input;

  /// No description provided for @onboardingStep1Hint.
  ///
  /// In mr, this message translates to:
  /// **'उदा. पांडुरंग जाधव'**
  String get onboardingStep1Hint;

  /// No description provided for @onboardingStep1Why.
  ///
  /// In mr, this message translates to:
  /// **'प्रमाणपत्र, अर्ज आणि शासकीय योजनांसाठी तुमचे पूर्ण नाव आवश्यक आहे.'**
  String get onboardingStep1Why;

  /// No description provided for @onboardingStep2Input.
  ///
  /// In mr, this message translates to:
  /// **'तुमचा जिल्हा निवडा'**
  String get onboardingStep2Input;

  /// No description provided for @onboardingStep2Why.
  ///
  /// In mr, this message translates to:
  /// **'तुमच्या जिल्ह्यातील बाजार भाव आणि हवामान माहिती दाखवण्यासाठी.'**
  String get onboardingStep2Why;

  /// No description provided for @onboardingStep3Input.
  ///
  /// In mr, this message translates to:
  /// **'तुमचा तालुका निवडा'**
  String get onboardingStep3Input;

  /// No description provided for @onboardingStep3Why.
  ///
  /// In mr, this message translates to:
  /// **'तुमच्या तालुक्यातील APMC बाजार निवडण्यासाठी.'**
  String get onboardingStep3Why;

  /// No description provided for @onboardingStep4Input.
  ///
  /// In mr, this message translates to:
  /// **'तुमच्या गावाचे नाव'**
  String get onboardingStep4Input;

  /// No description provided for @onboardingStep4Hint.
  ///
  /// In mr, this message translates to:
  /// **'उदा. राहुरी खुर्द'**
  String get onboardingStep4Hint;

  /// No description provided for @onboardingStep4Why.
  ///
  /// In mr, this message translates to:
  /// **'स्थानिक अपडेट्स आणि संपर्कासाठी.'**
  String get onboardingStep4Why;

  /// No description provided for @onboardingStep5Input.
  ///
  /// In mr, this message translates to:
  /// **'तुमची मुख्य पिके निवडा (एकापेक्षा जास्त चालतील)'**
  String get onboardingStep5Input;

  /// No description provided for @onboardingStep5Why.
  ///
  /// In mr, this message translates to:
  /// **'तुमच्या पिकांशी संबंधित बाजार भाव आणि सूचनांसाठी.'**
  String get onboardingStep5Why;

  /// No description provided for @onboardingStep6Input.
  ///
  /// In mr, this message translates to:
  /// **'शेतजमीन एकरमध्ये (० ते ५००)'**
  String get onboardingStep6Input;

  /// No description provided for @onboardingStep6Hint.
  ///
  /// In mr, this message translates to:
  /// **'उदा. ४.५'**
  String get onboardingStep6Hint;

  /// No description provided for @onboardingStep6Why.
  ///
  /// In mr, this message translates to:
  /// **'नफा अंदाज आणि निविष्ठा शिफारसीसाठी.'**
  String get onboardingStep6Why;

  /// No description provided for @onboardingStep7Input.
  ///
  /// In mr, this message translates to:
  /// **'सिंचनाचा मुख्य प्रकार निवडा'**
  String get onboardingStep7Input;

  /// No description provided for @onboardingStep7Why.
  ///
  /// In mr, this message translates to:
  /// **'पाणी व्यवस्थापन सल्ल्यासाठी.'**
  String get onboardingStep7Why;

  /// No description provided for @onboardingNameInvalid.
  ///
  /// In mr, this message translates to:
  /// **'२ ते ८० अक्षरांतील पूर्ण नाव टाका.'**
  String get onboardingNameInvalid;

  /// No description provided for @onboardingVillageInvalid.
  ///
  /// In mr, this message translates to:
  /// **'पुढे जाण्यासाठी तुमच्या गावाचे नाव टाका.'**
  String get onboardingVillageInvalid;

  /// No description provided for @onboardingLandInvalid.
  ///
  /// In mr, this message translates to:
  /// **'कृपया ० ते ५०० एकर दरम्यान जमीन नोंदवा.'**
  String get onboardingLandInvalid;

  /// No description provided for @farmerRoleBadge.
  ///
  /// In mr, this message translates to:
  /// **'शेतकरी'**
  String get farmerRoleBadge;

  /// No description provided for @acresShort.
  ///
  /// In mr, this message translates to:
  /// **'{acres} एकर'**
  String acresShort(String acres);

  /// No description provided for @langShortMr.
  ///
  /// In mr, this message translates to:
  /// **'म'**
  String get langShortMr;

  /// No description provided for @langShortEn.
  ///
  /// In mr, this message translates to:
  /// **'इं'**
  String get langShortEn;

  /// No description provided for @defaultBadge.
  ///
  /// In mr, this message translates to:
  /// **'मूळ'**
  String get defaultBadge;

  /// No description provided for @devOtpBadge.
  ///
  /// In mr, this message translates to:
  /// **'तात्पुरता OTP: {otp}'**
  String devOtpBadge(String otp);

  /// No description provided for @paymentMethodUpi.
  ///
  /// In mr, this message translates to:
  /// **'युपीआय'**
  String get paymentMethodUpi;

  /// No description provided for @paymentMethodCard.
  ///
  /// In mr, this message translates to:
  /// **'कार्ड'**
  String get paymentMethodCard;

  /// No description provided for @minContributionAmount.
  ///
  /// In mr, this message translates to:
  /// **'किमान ₹५० योगदान आवश्यक'**
  String get minContributionAmount;

  /// No description provided for @optionVotesSummary.
  ///
  /// In mr, this message translates to:
  /// **'{pct}% ({votes})'**
  String optionVotesSummary(String pct, String votes);

  /// No description provided for @rupeesAmount.
  ///
  /// In mr, this message translates to:
  /// **'₹{amount}'**
  String rupeesAmount(String amount);

  /// No description provided for @percentLabel.
  ///
  /// In mr, this message translates to:
  /// **'{pct}%'**
  String percentLabel(String pct);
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
      <String>['en', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
