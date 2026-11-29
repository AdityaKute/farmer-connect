// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Farmer Connect';

  @override
  String get appTagline =>
      'Verified mandi prices, weather alerts & agronomy advice for Maharashtra farmers';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get chooseLanguageSubtitle =>
      'You can switch languages anytime from your profile settings.';

  @override
  String get langMarathi => 'Marathi';

  @override
  String get langMarathiDesc =>
      'Full Marathi experience tailored for local farmers';

  @override
  String get langEnglish => 'English';

  @override
  String get langEnglishDesc =>
      'Clear English experience across all farmer tools';

  @override
  String get continueAction => 'Continue';

  @override
  String get skipAction => 'Skip';

  @override
  String get loginTitle => 'Farmer Sign In';

  @override
  String get accountSuspendedTitle => 'Account suspended';

  @override
  String get suspendedReasonRoleRemoved =>
      'Suspended because this account category was discontinued.';

  @override
  String get supportCallNow => 'Call now';

  @override
  String get supportCallSemantics => 'Call helpline';

  @override
  String supportCallUnavailable(String phone) {
    return 'Calling is unavailable on this device. Copy $phone.';
  }

  @override
  String get copyNumber => 'Copy number';

  @override
  String get supportTitle => 'Contact Us';

  @override
  String get needHelpTitle => 'Need help?';

  @override
  String get needHelpSubtitle => 'Support available 8am–8pm';

  @override
  String get contactUsLink => 'Contact Us';

  @override
  String get supportSubtitle =>
      'Tell us what happened and our team will follow up.';

  @override
  String get supportCategory => 'Request type';

  @override
  String get supportCategoryAccount => 'Account';

  @override
  String get supportCategoryPrices => 'Market prices';

  @override
  String get supportCategoryApp => 'App issue';

  @override
  String get supportCategoryOther => 'Other';

  @override
  String get supportName => 'Your name';

  @override
  String get supportNameInvalid => 'Enter a name between 2 and 80 characters.';

  @override
  String get supportMobile => 'Mobile number';

  @override
  String get supportMobileInvalid =>
      'Enter a valid 10-digit Indian mobile number.';

  @override
  String get supportSubject => 'Subject';

  @override
  String get supportSubjectInvalid =>
      'Enter a subject between 1 and 60 characters.';

  @override
  String get supportMessage => 'How can we help?';

  @override
  String get supportMessageInvalid =>
      'Enter a message between 10 and 1,000 characters.';

  @override
  String get supportSubmit => 'Send support request';

  @override
  String get supportTicketSent => 'Request sent';

  @override
  String get supportReference => 'Reference';

  @override
  String get supportRateLimited =>
      'Too many requests. Please try again in one hour.';

  @override
  String get supportCallPrompt => 'Need immediate help?';

  @override
  String get backAction => 'Back';

  @override
  String get closeAction => 'Close';

  @override
  String get loginSubtitle =>
      'Enter your 10-digit mobile number to receive a one-time passcode.';

  @override
  String get mobileLabel => 'Mobile';

  @override
  String get mobileHint => '9876543210';

  @override
  String get mobileInvalid =>
      'Please enter a valid 10-digit Indian mobile number starting with 6-9.';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get otpLabel => 'Enter 6-digit OTP';

  @override
  String otpSentTo(String mobile) {
    return 'OTP sent to +91 $mobile';
  }

  @override
  String resendOtpIn(String seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get verifyOtp => 'Verify & Sign In';

  @override
  String get changeNumber => 'Change mobile number';

  @override
  String get registerTitle => 'Farmer Registration';

  @override
  String get registerSubtitle =>
      'Share your taluka and crops for tailored market rates and alerts.';

  @override
  String get fullName => 'Full Name';

  @override
  String get district => 'District';

  @override
  String get taluka => 'Taluka';

  @override
  String get village => 'Village';

  @override
  String get landAcres => 'Land Area (Acres)';

  @override
  String get irrigationType => 'Irrigation Type';

  @override
  String get selectCrops => 'Select Crops';

  @override
  String get saveAndContinue => 'Complete Registration';

  @override
  String get navHome => 'Home';

  @override
  String get navMarket => 'Market';

  @override
  String get navUpdates => 'Updates';

  @override
  String get navAi => 'Farm AI';

  @override
  String get navCommunity => 'Community';

  @override
  String get navProfile => 'Profile';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get weatherCardTitle => 'Today\'s Weather';

  @override
  String get weatherNotConfigured => 'Weather service not configured';

  @override
  String get weatherNotConfiguredDesc =>
      'Live forecast is unavailable until OPENWEATHER_API_KEY is configured on the server.';

  @override
  String get marketHighlights => 'Top Market Prices';

  @override
  String get seeAll => 'See all';

  @override
  String get latestUpdates => 'Latest Farming Updates';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get actionMarket => 'Market';

  @override
  String get actionAi => 'Farm AI';

  @override
  String get actionPolls => 'Polls';

  @override
  String get actionFundraising => 'Relief Fund';

  @override
  String get filterCrop => 'Crop';

  @override
  String get filterDistrict => 'District';

  @override
  String get filterTaluka => 'Taluka';

  @override
  String get allFilter => 'All';

  @override
  String priceRange(String min, String max) {
    return 'Range: ₹$min - ₹$max';
  }

  @override
  String get perQuintal => 'per quintal';

  @override
  String get verifiedBadge => 'Verified';

  @override
  String get priceHistory7d => '7 Days';

  @override
  String get priceHistory30d => '30 Days';

  @override
  String get priceTrend => 'Price Trend';

  @override
  String get searchUpdates => 'Search updates or advisories...';

  @override
  String get urgentBadge => 'Urgent';

  @override
  String get aiNewChat => 'New Chat';

  @override
  String get aiConversations => 'Conversations';

  @override
  String get aiRename => 'Rename';

  @override
  String get aiDelete => 'Delete';

  @override
  String get aiAskHint => 'Ask anything about crops, pests or weather...';

  @override
  String get aiSend => 'Send';

  @override
  String get aiNotConfiguredTitle => 'Farm AI is not configured';

  @override
  String get aiNotConfiguredDesc =>
      'Crop advisory replies will unlock once AI_API_KEY is set on the server.';

  @override
  String get aiStarterSoybean => 'How should I manage soybean girdle beetle?';

  @override
  String get aiStarterMarket =>
      'Share today\'s rates in Rahuri and Ahmednagar.';

  @override
  String get pollsTitle => 'Farmer Polls';

  @override
  String get pollsSubtitle =>
      'Cast your vote on regional crop and mandi priorities.';

  @override
  String get voteButton => 'Cast Vote';

  @override
  String get votedBadge => 'Voted';

  @override
  String get pollClosed => 'Closed';

  @override
  String totalVotes(String count) {
    return '$count votes';
  }

  @override
  String daysLeft(String days) {
    return '${days}d left';
  }

  @override
  String get fundraisingTitle => 'Farmer Relief Campaigns';

  @override
  String get fundraisingSubtitle =>
      'Direct transparent support for farming families in need.';

  @override
  String raisedOfGoal(String raised, String goal) {
    return '₹$raised raised of ₹$goal';
  }

  @override
  String contributorsCount(String count) {
    return '$count contributors';
  }

  @override
  String get contributeNow => 'Contribute';

  @override
  String get amountRupees => 'Amount (₹)';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get receiptTitle => 'Contribution Receipt';

  @override
  String receiptCode(String code) {
    return 'Receipt: $code';
  }

  @override
  String get statusSuccess => 'Success';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusFailed => 'Failed';

  @override
  String get profileTitle => 'My Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get settingsSection => 'App Settings';

  @override
  String get languageSetting => 'Language';

  @override
  String get reducedMotionSetting => 'Reduced Motion';

  @override
  String get reducedMotionDesc =>
      'Disable sliding motion and keep subtle fast transitions.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get logoutAction => 'Sign Out';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get emptyDesc =>
      'There are no records to display in this section right now.';

  @override
  String get offlineTitle => 'No internet connection';

  @override
  String get offlineDesc => 'Please check your connection and try again.';

  @override
  String get errorGeneric =>
      'Something went wrong while loading data. Please try again.';

  @override
  String get retryAction => 'Retry';

  @override
  String get loadMore => 'Load More';

  @override
  String get loadingMore => 'Loading...';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get doneAction => 'Done';

  @override
  String get aiDisclaimer =>
      'Disclaimer: verify pesticide dosages and crop advice with local agriculture officers.';

  @override
  String get aiDeleteConfirmTitle => 'Delete conversation?';

  @override
  String get aiDeleteConfirmBody =>
      'This conversation and all its messages will be permanently removed.';

  @override
  String get farmAiEntryTitle => 'Ask Farm AI Assistant';

  @override
  String get farmAiEntrySubtitle =>
      'Instant agronomy advice for pests, fertilizers, and mandi rates';

  @override
  String get reviewContribution => 'Review Contribution';

  @override
  String get confirmAndPay => 'Confirm & Pay';

  @override
  String get editAmount => 'Edit';

  @override
  String get paymentNotConfiguredTitle => 'Payment gateway not configured';

  @override
  String get paymentNotConfiguredDesc =>
      'Configure PAYMENT_KEY_ID, PAYMENT_KEY_SECRET, and PAYMENT_WEBHOOK_SECRET on the backend to process contributions.';

  @override
  String get unreadBadge => 'New';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundDescription => 'The page you requested is unavailable.';

  @override
  String get goHome => 'Go to home';

  @override
  String get adminDashboardTitle => 'Admin Overview';

  @override
  String get adminDbUp => 'Database healthy';

  @override
  String get adminDbDown => 'Database unavailable';

  @override
  String get adminTotalFarmers => 'Registered farmers';

  @override
  String get adminPendingReports => 'Pending reviews';

  @override
  String get adminApprovalsToday => 'Approved today';

  @override
  String get adminActiveMarkets => 'Active markets';

  @override
  String get adminTotalPolls => 'Community polls';

  @override
  String get adminOpenManagement => 'Open management tools';

  @override
  String get onboardingWhatWeNeed => 'What we need';

  @override
  String get onboardingWhyWeNeed => 'Why we need it';

  @override
  String get onboardingSubmit => 'Submit';

  @override
  String get onboardingLater => 'Later';

  @override
  String get onboardingStep1Input => 'Full name (2–80 characters)';

  @override
  String get onboardingStep1Hint => 'e.g. Pandurang Jadhav';

  @override
  String get onboardingStep1Why =>
      'Your full name is needed for certificates, applications and government schemes.';

  @override
  String get onboardingStep2Input => 'Select your district';

  @override
  String get onboardingStep2Why =>
      'To show market prices and weather for your district.';

  @override
  String get onboardingStep3Input => 'Select your taluka';

  @override
  String get onboardingStep3Why => 'To choose the APMC markets in your taluka.';

  @override
  String get onboardingStep4Input => 'Your village name';

  @override
  String get onboardingStep4Hint => 'e.g. Rahuri Khurd';

  @override
  String get onboardingStep4Why => 'For local updates and contact.';

  @override
  String get onboardingStep5Input => 'Select your main crops (one or more)';

  @override
  String get onboardingStep5Why =>
      'For price alerts and notices about your crops.';

  @override
  String get onboardingStep6Input => 'Farm land area in acres (0–500)';

  @override
  String get onboardingStep6Hint => 'e.g. 4.5';

  @override
  String get onboardingStep6Why =>
      'For profit estimates and input suggestions.';

  @override
  String get onboardingStep7Input => 'Select your main irrigation source';

  @override
  String get onboardingStep7Why => 'For water-management advice.';

  @override
  String get onboardingNameInvalid =>
      'Enter a full name between 2 and 80 characters.';

  @override
  String get onboardingVillageInvalid => 'Enter your village name to continue.';

  @override
  String get onboardingLandInvalid =>
      'Enter a land area between 0 and 500 acres.';

  @override
  String get farmerRoleBadge => 'Farmer';

  @override
  String acresShort(String acres) {
    return '$acres ac';
  }

  @override
  String get langShortMr => 'MR';

  @override
  String get langShortEn => 'EN';

  @override
  String get defaultBadge => 'Default';

  @override
  String devOtpBadge(String otp) {
    return 'Dev OTP: $otp';
  }

  @override
  String get paymentMethodUpi => 'UPI';

  @override
  String get paymentMethodCard => 'Card';

  @override
  String get minContributionAmount => 'Minimum ₹50 contribution required';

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
      'Your session expired. Please sign in again.';

  @override
  String get adminPortalLabel => 'Admin Portal';

  @override
  String get adminNavDashboard => 'Overview';

  @override
  String get adminNavUsers => 'Users';

  @override
  String get adminNavReports => 'Reports';

  @override
  String get adminNavMarkets => 'Markets';

  @override
  String get adminNavContent => 'Content';

  @override
  String get adminNavSettings => 'Settings';

  @override
  String get adminSearchUsers => 'Search name or mobile...';

  @override
  String get adminAllStatus => 'All Status';

  @override
  String get adminStatusActive => 'Active';

  @override
  String get adminStatusSuspended => 'Suspended';

  @override
  String get adminStatusSubmitted => 'Submitted';

  @override
  String get adminStatusApproved => 'Approved';

  @override
  String get adminStatusRejected => 'Rejected';

  @override
  String get adminSuspendAction => 'Suspend';

  @override
  String get adminActivateAction => 'Activate';

  @override
  String get adminApproveAction => 'Approve';

  @override
  String get adminRejectAction => 'Reject';

  @override
  String get adminRejectReasonTitle => 'Rejection Reason';

  @override
  String get adminRejectReasonHint => 'Enter reason (required)';

  @override
  String get adminAddMarketPrice => 'Add Rate';

  @override
  String get adminEditMarketPrice => 'Edit Rate';

  @override
  String get adminCropMrLabel => 'Crop (Marathi)';

  @override
  String get adminCropEnLabel => 'Crop (English)';

  @override
  String get adminMarketNameLabel => 'APMC Market';

  @override
  String get adminMinPriceLabel => 'Min Price';

  @override
  String get adminAvgPriceLabel => 'Avg Price';

  @override
  String get adminMaxPriceLabel => 'Max Price';

  @override
  String get adminPriceOrderError =>
      'Enter valid positive rates with Min <= Avg <= Max.';

  @override
  String get adminDeleteAction => 'Delete';

  @override
  String get adminEditAction => 'Edit';

  @override
  String get adminAddAnnouncement => 'New Notice';

  @override
  String get adminEditAnnouncement => 'Edit Notice';

  @override
  String get adminTitleLabel => 'Title';

  @override
  String get adminCategoryLabel => 'Category';

  @override
  String get adminLocationLabel => 'Location';

  @override
  String get adminSummaryLabel => 'Summary';

  @override
  String get adminUrgentToggle => 'Urgent Advisory';

  @override
  String get adminPublishToggle => 'Publish Immediately';

  @override
  String get adminPublishAction => 'Publish';

  @override
  String get adminUnpublishAction => 'Unpublish';

  @override
  String get adminPollsHeading => 'Polls Management';

  @override
  String get adminNewPoll => 'New Poll';

  @override
  String get adminPollQuestion => 'Poll Question';

  @override
  String get adminPollOptionsHint => 'Options (one per line, min 2)';

  @override
  String get adminClosePoll => 'Close Poll';

  @override
  String get adminReopenPoll => 'Reopen';

  @override
  String get adminMaintenanceMode => 'Maintenance Mode';

  @override
  String get adminOtpExpiry => 'OTP Expiry (Minutes)';

  @override
  String get adminSupportHours => 'Support Hours';

  @override
  String get adminMaxUpload => 'Max Upload (MB)';

  @override
  String get adminSaveSettings => 'Save Settings';

  @override
  String get adminActionSuccess => 'Updated successfully.';

  @override
  String get adminExportCsv => 'Export CSV';

  @override
  String get adminRecentQueue => 'Recent Reports';

  @override
  String get adminWeeklyActivity => '7-Day Activity';

  @override
  String get createAction => 'Create';

  @override
  String get viewAction => 'View';

  @override
  String get reasonLabel => 'Reason';

  @override
  String get statusLabel => 'Status';

  @override
  String percentLabel(String pct) {
    return '$pct%';
  }
}
