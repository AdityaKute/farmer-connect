import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:farmer_connect/app/theme.dart';
import 'package:farmer_connect/core/api/api_error.dart';
import 'package:farmer_connect/core/api/dio_client.dart';
import 'package:farmer_connect/core/api/token_storage.dart';
import 'package:farmer_connect/core/auth/auth_store.dart';
import 'package:farmer_connect/core/design/tokens.g.dart';
import 'package:farmer_connect/core/l10n/app_localizations.dart';
import 'package:farmer_connect/core/l10n/fc_material_localizations.dart';
import 'package:farmer_connect/core/motion/motion_tokens.dart';
import 'package:farmer_connect/core/motion/reduced_motion_provider.dart';
import 'package:farmer_connect/features/admin/admin_dashboard_screen.dart';
import 'package:farmer_connect/features/admin/admin_management_screen.dart';
import 'package:farmer_connect/features/auth/language_select_screen.dart';
import 'package:farmer_connect/features/auth/login_screen.dart';
import 'package:farmer_connect/features/dashboard/dashboard_screen.dart';
import 'package:farmer_connect/features/farm_ai/farm_ai_screen.dart';
import 'package:farmer_connect/features/fundraising/campaign_detail_screen.dart';
import 'package:farmer_connect/features/notifications/notifications_screen.dart';
import 'package:farmer_connect/features/onboarding/onboarding_screen.dart';
import 'package:farmer_connect/features/polls/polls_screen.dart';
import 'package:farmer_connect/features/profile/profile_screen.dart';
import 'package:farmer_connect/features/support/contact_us_screen.dart';
import 'package:farmer_connect/main.dart';
import 'package:farmer_connect/shared/animations/progress_bar.dart';
import 'package:farmer_connect/shared/animations/skeleton_shimmer.dart';
import 'package:farmer_connect/shared/widgets/call_assistance_button.dart';

class _MockDioAdapter implements HttpClientAdapter {
  bool weatherConfigured = false;
  bool paymentConfigured = false;
  bool deletedConversation = false;
  bool registrationRequested = false;
  bool suspendOnRequest = false;
  bool suspendOnVerify = false;
  bool force401 = false;
  bool supportTicketRequested = false;
  bool failNextProfilePatch = false;
  Map<String, dynamic>? supportTicketPayload;
  final List<Map<String, dynamic>> profilePatches = [];
  final Map<String, dynamic> onboardingUserState = {
    'id': 'new-farmer',
    'name': 'User 5515',
    'mobile': '9876545515',
    'role': 'FARMER',
    'status': 'ACTIVE',
    'onboarding_completed': false,
  };
  String? updatedIrrigation;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final method = options.method.toUpperCase();
    int statusCode = 200;
    final Object body;

    if (force401 && !path.contains('/api/auth/')) {
      statusCode = 401;
      body = {'code': 'UNAUTHORIZED', 'message': 'Expired'};
    } else if (path.contains('/api/auth/otp/request')) {
      if (suspendOnRequest) {
        statusCode = 403;
        body = {
          'code': 'ACCOUNT_SUSPENDED',
          'message': 'RAW_SERVER_INTERNAL_TEXT',
          'reason': 'role removed',
        };
      } else {
        body = {'message': 'OTP sent', 'developmentOtp': '123456'};
      }
    } else if (path.contains('/api/auth/otp/verify')) {
      if (suspendOnVerify) {
        statusCode = 403;
        body = {
          'code': 'ACCOUNT_SUSPENDED',
          'message': 'RAW_SERVER_INTERNAL_TEXT',
          'reason': 'Manual audit review',
        };
      } else {
        body = {
          'token': 'tok-1',
          'refreshToken': 'ref-1',
          'id': 'f-1',
          'role': 'FARMER',
          'name': 'रामराव पाटील',
          'mobile': '9876543210',
          'district': 'Ahmednagar',
          'taluka': 'Rahuri',
          'village': 'राहुरी',
          'onboardingCompleted': true,
        };
      }
    } else if (path.contains('/api/auth/register')) {
      registrationRequested = true;
      body = {'token': 'test-token', 'user': {}};
    } else if (path.contains('/api/support/tickets') && method == 'POST') {
      supportTicketRequested = true;
      supportTicketPayload = options.data as Map<String, dynamic>?;
      statusCode = 201;
      body = {'reference': 'FC-SUP-test'};
    } else if (path.contains('/api/farmer/dashboard')) {
      body = {
        'farmer': 'रामराव पाटील',
        'district': 'Ahmednagar',
        'taluka': 'Rahuri',
        'village': 'राहुरी',
        if (weatherConfigured)
          'weatherConfigured': true
        else
          'weather': {'configured': false, 'message': 'Not configured'},
        'marketPrices': [
          {
            'id': 'm-1',
            'crop': 'सोयाबीन',
            'crop_en': 'Soybean',
            'district': 'Ahmednagar',
            'taluka': 'Rahuri',
            'market_name': 'राहुरी APMC',
            'unit': 'क्विंटल',
            'min_price': 4400,
            'max_price': 4980,
            'avg_price': 4860,
            'change_pct': '+2.4%',
            'verified': true,
            'updated_at': '2026-11-28T10:00:00Z',
          }
        ],
        'recentUpdates': [
          {
            'id': 'u-1',
            'category': 'हवामान',
            'tone': 'amber',
            'title': 'ढगाळ हवामान अंदाज',
            'summary': 'पुढील २४ तासांत हलक्या सरींची शक्यता.',
            'location': 'Ahmednagar',
            'urgent': false,
            'published_at': '2026-11-28T09:00:00Z',
          }
        ],
      };
    } else if (path.contains('/api/weather/current')) {
      body = {
        'configured': true,
        'location': 'Ahmednagar',
        'temperature': 31,
        'condition': 'Clear',
        'humidity': 45,
        'wind': '10 km/h',
        'rainChance': 15,
        'advisory': 'हवामान अनुकूल आहे.',
      };
    } else if (path.contains('/api/ai/conversations/') && method == 'DELETE') {
      deletedConversation = true;
      body = {'deleted': true};
    } else if (path.contains('/api/ai/conversations/') &&
        path.contains('/messages')) {
      body = {'items': []};
    } else if (path.contains('/api/ai/conversations')) {
      body = {
        'configured': true,
        'items': deletedConversation
            ? []
            : [
                {'id': 'conv-1', 'title': 'सोयाबीन सल्ला'},
              ],
      };
    } else if (path.contains('/api/campaigns/camp-1')) {
      body = {
        'campaign': {
          'id': 'camp-1',
          'title': 'सिंचन पंप मदत',
          'beneficiary': 'शेतकरी गट',
          'location': 'राहुरी',
          'story': 'सामुदायिक ठिबक सिंचन प्रकल्प.',
          'goal_amount': 50000,
          'raised_amount': 12500,
          'contributor_count': 18,
          'verified': true,
        },
        'paymentConfigured': paymentConfigured,
      };
    } else if (path.contains('/api/notifications')) {
      body = {
        'items': [
          {
            'id': 'n-1',
            'title': 'नवीन बाजारभाव सूचना',
            'body': 'सोयाबीन दर ₹4,860',
            'read': false,
            'created_at': '2026-11-28T08:00:00Z',
          }
        ],
        'page': 1,
        'page_size': 10,
        'total': 1,
      };
    } else if (path.contains('/api/farmer/profile') &&
        (method == 'PUT' || method == 'PATCH')) {
      final raw = options.data;
      if (method == 'PATCH' && failNextProfilePatch) {
        failNextProfilePatch = false;
        statusCode = 400;
        body = {'code': 'VALIDATION_ERROR', 'message': 'Invalid field'};
      } else if (method == 'PATCH' && raw is Map<String, dynamic>) {
        profilePatches.add(Map<String, dynamic>.from(raw));
        if (raw.containsKey('fullName')) {
          onboardingUserState['fullName'] = raw['fullName'];
          onboardingUserState['name'] = raw['fullName'];
        }
        if (raw.containsKey('district')) {
          onboardingUserState['district'] = raw['district'];
        }
        if (raw.containsKey('taluka')) {
          onboardingUserState['taluka'] = raw['taluka'];
        }
        if (raw.containsKey('village')) {
          onboardingUserState['village'] = raw['village'];
        }
        if (raw.containsKey('crops')) {
          onboardingUserState['crops'] = raw['crops'];
        }
        if (raw.containsKey('landAcres')) {
          onboardingUserState['land_acres'] = raw['landAcres'];
        }
        if (raw.containsKey('irrigation')) {
          onboardingUserState['irrigation'] = raw['irrigation'];
        }
        final hasReq = (onboardingUserState['fullName']
                    ?.toString()
                    .trim()
                    .isNotEmpty ??
                false) &&
            (onboardingUserState['district']?.toString().trim().isNotEmpty ??
                false) &&
            (onboardingUserState['taluka']?.toString().trim().isNotEmpty ??
                false) &&
            (onboardingUserState['village']?.toString().trim().isNotEmpty ??
                false);
        onboardingUserState['onboarding_completed'] = hasReq;
        body = Map<String, dynamic>.from(onboardingUserState);
      } else {
        if (raw is Map<String, dynamic>) {
          updatedIrrigation = raw['irrigation']?.toString();
        }
        body = {
          'id': 'f-1',
          'name': 'रामराव पाटील',
          'mobile': '9876543210',
          'role': 'FARMER',
          'status': 'ACTIVE',
          'district': 'Ahmednagar',
          'taluka': 'Rahuri',
          'irrigation': updatedIrrigation ?? 'ठिबक सिंचन',
        };
      }
    } else if (path.contains('/api/admin/dashboard')) {
      body = {
        'totalFarmers': 42,
        'pendingReports': 3,
        'approvalsToday': 5,
        'activeMarkets': 8,
        'totalPolls': 2,
        'databaseStatus': 'up',
      };
    } else if (path.contains('/api/admin/reports')) {
      body = {
        'items': [
          {
            'id': 'rep-1',
            'title': 'राहुरी बाजारभाव अहवाल',
            'location': 'Ahmednagar',
            'average_price': 4850,
            'status': 'SUBMITTED',
          }
        ],
        'page': 1,
        'page_size': 15,
        'total': 1,
      };
    } else if (path.contains('/api/farmer/polls')) {
      body = {
        'items': [
          {
            'id': 'poll-1',
            'question': 'राहुरी मंडी साप्ताहिक सोयाबीन लिलाव वेळ?',
            'district': 'Ahmednagar',
            'daysLeft': 5,
            'closed': false,
            'voted': false,
            'totalVotes': 12,
            'options': [
              {'id': 'opt-1', 'label': 'सकाळी ९:००', 'votes': 8},
              {'id': 'opt-2', 'label': 'दुपारी २:००', 'votes': 4},
            ],
          }
        ],
        'page': 1,
        'page_size': 10,
        'total': 1,
      };
    } else {
      body = {'items': [], 'page': 1, 'page_size': 10, 'total': 0};
    }

    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

double _relativeLuminance(Color c) {
  double lin(double channel) {
    return channel <= 0.03928
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
}

double _contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final bright = math.max(l1, l2);
  final dark = math.min(l1, l2);
  return (bright + 0.05) / (dark + 0.05);
}

Widget _wrapTestApp(
  Widget child, {
  double textScale = 1.0,
  bool disableAnimations = false,
  Locale locale = const Locale('mr'),
  bool reducedMotion = false,
}) {
  AppSettingsController.instance.resetForTest(
    locale: locale,
    reducedMotion: reducedMotion,
    languageSelected: true,
  );
  return MediaQuery(
    data: MediaQueryData(
      size: const Size(360, 800),
      textScaler: TextScaler.linear(textScale),
      disableAnimations: disableAnimations,
    ),
    child: AppSettingsScope(
      controller: AppSettingsController.instance,
      child: AuthScope(
        store: AuthStore.instance,
        child: MaterialApp(
          theme: AppTheme.light(reducedMotion: reducedMotion),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: FcLocalizations.delegates,
          home: Scaffold(body: child),
        ),
      ),
    ),
  );
}

void main() {
  late HttpClientAdapter originalAdapter;

  setUp(() {
    TokenStorage.useMemoryOnly = true;
    AppSettingsController.useMemoryOnly = true;
    originalAdapter = DioClient.instance.dio.httpClientAdapter;
    DioClient.instance.dio.httpClientAdapter = _MockDioAdapter();
    AuthStore.instance.setSessionForTest(
      const FarmerUser(
        id: 'f-1',
        name: 'रामराव पाटील',
        mobile: '9876543210',
        role: 'FARMER',
        status: 'ACTIVE',
        district: 'Ahmednagar',
        taluka: 'Rahuri',
        village: 'राहुरी',
        onboardingCompleted: true,
      ),
    );
  });

  tearDown(() {
    DioClient.instance.dio.httpClientAdapter = originalAdapter;
  });

  test('Muted text contrast meets 4.5:1 WCAG AA on background', () {
    final lightRatio = _contrastRatio(
      AppColorTokens.muted,
      AppColorTokens.background,
    );
    final darkRatio = _contrastRatio(
      AppColorTokens.darkMuted,
      AppColorTokens.darkBackground,
    );
    expect(lightRatio, greaterThanOrEqualTo(4.5));
    expect(darkRatio, greaterThanOrEqualTo(4.5));
  });

  test(
      'Motion tokens cap reduced fades <= 100ms and bound stagger entrance <= 400ms',
      () {
    expect(
      AppMotion.resolveDuration(AppMotion.emphasis, true).inMilliseconds,
      lessThanOrEqualTo(100),
    );
    expect(AppMotion.staggerDelayFor(4, reduced: true), Duration.zero);
    expect(
      AppMotion.staggerDelayFor(20, reduced: false).inMilliseconds +
          AppMotion.standard.inMilliseconds,
      lessThanOrEqualTo(400),
    );
  });

  testWidgets('AnimatedProgressBar clamps overshoots between 0% and 100%', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapTestApp(
        const Column(
          children: [
            AnimatedProgressBar(progress: 1.5),
            AnimatedProgressBar(progress: -0.2),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('१००%'), findsOneWidget);
    expect(find.bySemanticsLabel('०%'), findsOneWidget);

    await tester.pumpWidget(
      _wrapTestApp(
        const Column(
          children: [
            AnimatedProgressBar(progress: 1.5),
            AnimatedProgressBar(progress: -0.2),
          ],
        ),
        locale: const Locale('en'),
      ),
    );
    expect(find.bySemanticsLabel('100%'), findsOneWidget);
    expect(find.bySemanticsLabel('0%'), findsOneWidget);
  });

  testWidgets(
      'SkeletonShimmer pauses ticker cleanly when reduced motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapTestApp(
        const SkeletonShimmer(height: 24),
        disableAnimations: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(SkeletonShimmer), findsOneWidget);
  });

  testWidgets(
      'LanguageSelectScreen renders cleanly at 360dp & 200% font scale without overflow',
      (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapTestApp(
        const LanguageSelectScreen(),
        textScale: 2.0,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('मराठी'), findsOneWidget);
    expect(find.text('इंग्रजी'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('LoginScreen advances cleanly into 6-box OTP entry', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_wrapTestApp(const LoginScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const Key('login_mobile_field')), '9876543210');
    await tester.tap(find.byKey(const Key('send_otp_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('otp_box_0')), findsOneWidget);
    expect(find.byKey(const Key('otp_box_5')), findsOneWidget);
  });

  testWidgets(
      'Dashboard renders weather not-configured state & highlights at 360dp', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_wrapTestApp(const DashboardScreen()));
    await tester.pumpAndSettle();

    expect(find.text('सोयाबीन'), findsOneWidget);
    expect(
        find.text('हवामान सेवा अद्याप कॉन्फिगर केलेली नाही'), findsOneWidget);
  });

  testWidgets('PollsScreen renders radio options and single-vote selection', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapTestApp(const PollsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('सकाळी ९:००'), findsOneWidget);
    await tester.tap(find.text('सकाळी ९:००'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
  });

  testWidgets('ProfileScreen toggles in-app Reduced Motion setting', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapTestApp(const ProfileScreen()));
    await tester.pumpAndSettle();

    expect(AppSettingsController.instance.reducedMotion, isFalse);
    await tester.tap(find.byKey(const Key('reduced_motion_switch')));
    await tester.pumpAndSettle();
    expect(AppSettingsController.instance.reducedMotion, isTrue);
  });

  testWidgets('FarmerConnectApp restricts navigation to farmer-only routes', (
    tester,
  ) async {
    AppSettingsController.instance.resetForTest(
      locale: const Locale('mr'),
      reducedMotion: true,
      languageSelected: true,
    );
    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/farmer/dashboard'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('Logged-out deep links redirect to login', (tester) async {
    AuthStore.instance.setSessionForTest(null);
    AppSettingsController.instance.resetForTest(
      locale: const Locale('mr'),
      languageSelected: true,
    );

    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/farmer/dashboard'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
  });

  testWidgets('Logged-out users can submit a localized support request',
      (tester) async {
    AuthStore.instance.setSessionForTest(null);
    AppSettingsController.instance.resetForTest(
      locale: const Locale('mr'),
      languageSelected: true,
    );
    final adapter = DioClient.instance.dio.httpClientAdapter as _MockDioAdapter;

    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/contact-us'),
    );
    await tester.pumpAndSettle();

    expect(find.text('संपर्क साधा'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'रामराव पाटील');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      '९८७६५४३२१०',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'लॉगिन अडचण');
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'माझ्या खात्यात प्रवेश होत नाही.',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.tap(find.text('सहाय्य विनंती पाठवा'));
    await tester.pumpAndSettle();

    expect(adapter.supportTicketRequested, isTrue);
    expect(adapter.supportTicketPayload?['category'], 'account');
    expect(adapter.supportTicketPayload?['contact_mobile'], '9876543210');
    expect(find.textContaining('FC-SUP-test'), findsOneWidget);
  });

  testWidgets('Incomplete farmer deep links redirect to onboarding', (
    tester,
  ) async {
    AuthStore.instance.setSessionForTest(
      const FarmerUser(
        id: 'new-farmer',
        name: 'User 5515',
        mobile: '9876545515',
        role: 'FARMER',
        status: 'ACTIVE',
      ),
      pendingRegistration: true,
    );
    AppSettingsController.instance.resetForTest(
      locale: const Locale('mr'),
      languageSelected: true,
    );

    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/farmer/dashboard'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
    // Non-dismissible barrier keeps onboarding dialog open when tapping outside.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets(
      'Onboarding walks through 7 single-field steps, keeps Back answer, handles error, and completes cleanly',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final adapter = DioClient.instance.dio.httpClientAdapter as _MockDioAdapter;

    AuthStore.instance.setSessionForTest(
      const FarmerUser(
        id: 'new-farmer',
        name: 'User 5515',
        mobile: '9876545515',
        role: 'FARMER',
        status: 'ACTIVE',
        onboardingCompleted: false,
      ),
      pendingRegistration: true,
    );
    AppSettingsController.instance.resetForTest(
      locale: const Locale('mr'),
      languageSelected: true,
    );

    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/onboarding'),
    );
    await tester.pumpAndSettle();

    // Step 1/7: Full name — Submit disabled until >= 2 chars
    expect(find.text('१ / ७'), findsOneWidget);
    final submitFinder = find.byKey(const Key('onboarding_submit_button'));
    expect(
      tester
          .widget<ElevatedButton>(
            find.descendant(
                of: submitFinder, matching: find.byType(ElevatedButton)),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(
      find.byKey(const Key('onboarding_name_field')),
      'पांडुरंग जाधव',
    );
    await tester.pumpAndSettle();
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();
    expect(adapter.profilePatches.last.keys.toList(), ['fullName']);

    // Step 2/7: District — error stays open cleanly before retry succeeds
    expect(find.text('२ / ७'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_district_field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('अहमदनगर').last);
    await tester.pumpAndSettle();

    adapter.failNextProfilePatch = true;
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();
    expect(find.text('२ / ७'), findsOneWidget);
    expect(find.textContaining('अचूक'), findsOneWidget);

    await tester.tap(submitFinder);
    await tester.pumpAndSettle();
    expect(adapter.profilePatches.last.keys.toList(), ['district']);

    // Step 3/7: Taluka
    expect(find.text('३ / ७'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_taluka_field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('राहुरी').last);
    await tester.pumpAndSettle();
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();
    expect(adapter.profilePatches.last.keys.toList(), ['taluka']);

    // Step 4/7: Village — completes server onboardingCompleted = true
    expect(find.text('४ / ७'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('onboarding_village_field')),
      'राहुरी खुर्द',
    );
    await tester.pumpAndSettle();
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();
    expect(adapter.profilePatches.last.keys.toList(), ['village']);
    expect(AuthStore.instance.user?.onboardingCompleted, isTrue);

    // Step 5/7: Crops (optional) + Back keeps Village answer
    expect(find.text('५ / ७'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_back_button')));
    await tester.pumpAndSettle();
    expect(find.text('४ / ७'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('onboarding_village_field')))
          .controller
          ?.text,
      'राहुरी खुर्द',
    );
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();
    expect(find.text('५ / ७'), findsOneWidget);

    // Skip optional steps 5, 6, 7 using Later -> arrives at Farmer Home
    await tester.tap(find.byKey(const Key('onboarding_later_button')));
    await tester.pumpAndSettle();
    expect(find.text('६ / ७'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_later_button')));
    await tester.pumpAndSettle();
    expect(find.text('७ / ७'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_later_button')));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('Onboarding resumes at saved local step across app restart', (
    tester,
  ) async {
    await TokenStorage.instance.saveOnboardingStep('resume-farmer', 2);
    AuthStore.instance.setSessionForTest(
      const FarmerUser(
        id: 'resume-farmer',
        name: 'User 9988',
        mobile: '9876549988',
        role: 'FARMER',
        status: 'ACTIVE',
        district: 'Ahmednagar',
        onboardingCompleted: false,
      ),
      pendingRegistration: true,
    );
    AppSettingsController.instance.resetForTest(
      locale: const Locale('mr'),
      languageSelected: true,
    );

    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/farmer/dashboard'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('३ / ७'), findsOneWidget);
  });

  testWidgets('Onboarded farmer cannot return to authentication routes', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/login'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('Farmer deep link to an admin route redirects home', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/admin/reports'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('Android back from a farmer tab returns to farmer home', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/farmer/profile'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  test('ApiError hides raw server message for unmapped error codes', () {
    const err = ApiError(
      code: 'SQL_TRACE_999',
      message: 'SELECT * FROM internal_secret',
    );
    final msgEn = err.localizedMessage(isMarathi: false);
    final msgMr = err.localizedMessage(isMarathi: true);
    expect(msgEn, isNot(contains('internal_secret')));
    expect(msgMr, isNot(contains('internal_secret')));
    expect(msgEn, contains('Something went wrong'));
  });

  testWidgets(
      'Dashboard fetches /api/weather/current when configured and shows Farm AI card',
      (
    tester,
  ) async {
    final adapter = DioClient.instance.dio.httpClientAdapter as _MockDioAdapter;
    adapter.weatherConfigured = true;
    await tester.pumpWidget(
        _wrapTestApp(const DashboardScreen(), locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.textContaining('31°C'), findsOneWidget);
    expect(find.text('Ask Farm AI Assistant'), findsOneWidget);
  });

  testWidgets(
      'FarmAiScreen shows disclaimer and asks confirmation before deleting chat',
      (
    tester,
  ) async {
    final adapter = DioClient.instance.dio.httpClientAdapter as _MockDioAdapter;
    await tester.pumpWidget(
      _wrapTestApp(const FarmAiScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Disclaimer:'), findsOneWidget);

    await tester.tap(find.text('Conversations'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();

    expect(find.text('Delete conversation?'), findsOneWidget);
    expect(adapter.deletedConversation, isFalse);

    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(adapter.deletedConversation, isTrue);
  });

  testWidgets(
      'CampaignDetailScreen shows unconfigured payment banner and review step',
      (
    tester,
  ) async {
    final adapter = DioClient.instance.dio.httpClientAdapter as _MockDioAdapter;
    adapter.paymentConfigured = false;
    await tester.pumpWidget(
      _wrapTestApp(
        const CampaignDetailScreen(campaignId: 'camp-1'),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Payment gateway not configured'), findsOneWidget);

    adapter.paymentConfigured = true;
    await tester.pumpWidget(
      _wrapTestApp(
        const CampaignDetailScreen(
          key: ValueKey('configured'),
          campaignId: 'camp-1',
        ),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    final contributeBtn = find.text('Contribute').last;
    await tester.ensureVisible(contributeBtn);
    await tester.tap(contributeBtn);
    await tester.pumpAndSettle();
    expect(find.text('Review Contribution'), findsOneWidget);
    expect(find.text('Confirm & Pay'), findsOneWidget);
  });

  testWidgets(
      'ProfileScreen displays irrigation badge and saves edited irrigation', (
    tester,
  ) async {
    final adapter = DioClient.instance.dio.httpClientAdapter as _MockDioAdapter;
    AuthStore.instance.setSessionForTest(
      const FarmerUser(
        id: 'f-1',
        name: 'रामराव पाटील',
        mobile: '9876543210',
        role: 'FARMER',
        status: 'ACTIVE',
        district: 'Ahmednagar',
        taluka: 'Rahuri',
        irrigation: 'ठिबक सिंचन',
      ),
    );
    await tester.pumpWidget(
      _wrapTestApp(const ProfileScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Drip irrigation'), findsOneWidget);

    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Irrigation Type'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'ठिबक सिंचन'),
      'तुषार सिंचन',
    );
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(adapter.updatedIrrigation, equals('तुषार सिंचन'));
  });

  testWidgets(
      'NotificationsScreen uses accessible localized unread badge label', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapTestApp(const NotificationsScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.text('New'), findsOneWidget);
    expect(find.text('•'), findsNothing);
  });

  testWidgets(
      'LoginScreen shows suspended banner and hides OTP field on 403 ACCOUNT_SUSPENDED from OTP request',
      (
    tester,
  ) async {
    final adapter = DioClient.instance.dio.httpClientAdapter as _MockDioAdapter;
    adapter.suspendOnRequest = true;
    await tester.pumpWidget(
      _wrapTestApp(const LoginScreen(), locale: const Locale('mr')),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login_mobile_field')),
      '9876543210',
    );
    await tester.tap(find.byKey(const Key('send_otp_button')));
    await tester.pumpAndSettle();

    expect(find.text('खाते निलंबित आहे'), findsOneWidget);
    expect(find.text('RAW_SERVER_INTERNAL_TEXT'), findsNothing);
    expect(find.byKey(const Key('otp_box_0')), findsNothing);
    expect(
      find.widgetWithText(TextField, '9876543210'),
      findsOneWidget,
    );
  });

  testWidgets(
      'LoginScreen clears OTP step and shows suspended banner on 403 ACCOUNT_SUSPENDED from OTP verify',
      (
    tester,
  ) async {
    final adapter = DioClient.instance.dio.httpClientAdapter as _MockDioAdapter;
    adapter.suspendOnVerify = true;
    await tester.pumpWidget(
      _wrapTestApp(const LoginScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login_mobile_field')),
      '9876543210',
    );
    await tester.tap(find.byKey(const Key('send_otp_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('otp_box_0')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('otp_box_0')), '123456');
    await tester.pumpAndSettle();

    expect(find.text('Account suspended'), findsOneWidget);
    expect(find.text('Manual audit review'), findsOneWidget);
    expect(find.text('RAW_SERVER_INTERNAL_TEXT'), findsNothing);
    expect(find.byKey(const Key('otp_box_0')), findsNothing);
  });

  testWidgets('CallAssistanceButton renders localized label and support number',
      (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapTestApp(const CallAssistanceButton(), locale: const Locale('mr')),
    );
    await tester.pumpAndSettle();
    expect(find.text('आत्ता कॉल करा'), findsOneWidget);
    expect(find.text('+९१ ९३२६३ ८५५१५'), findsOneWidget);

    await tester.pumpWidget(
      _wrapTestApp(const CallAssistanceButton(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Call now'), findsOneWidget);
    expect(find.text('+91 93263 85515'), findsOneWidget);
  });

  testWidgets(
      'ContactUsScreen validates form fields and displays ticket reference dialog',
      (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    AuthStore.instance.setSessionForTest(null);
    await tester.pumpWidget(
      _wrapTestApp(const ContactUsScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    // Invalid empty submit triggers validation errors cleanly
    final submitBtn = find.byKey(const Key('contact_submit_button'));
    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();
    expect(find.textContaining('2 and 80'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 450));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('contact_name_field')),
      'Ramesh Shinde',
    );
    await tester.enterText(
      find.byKey(const Key('contact_mobile_field')),
      '9876543210',
    );
    await tester.enterText(
      find.byKey(const Key('contact_message_field')),
      'Need help updating my taluka records cleanly.',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.textContaining('FC-SUP-test'), findsOneWidget);
  });

  testWidgets(
      'DashboardScreen and AdminDashboardScreen both show Need help card', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapTestApp(const DashboardScreen(), locale: const Locale('mr')),
    );
    await tester.pumpAndSettle();
    expect(find.text('मदत हवी आहे?'), findsOneWidget);
    expect(find.text('सहाय्य सकाळी ८ ते रात्री ८'), findsOneWidget);

    await tester.pumpWidget(
      _wrapTestApp(const AdminDashboardScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Need help?'), findsOneWidget);
    expect(find.text('Support available 8am–8pm'), findsOneWidget);
  });

  testWidgets('LoginScreen Contact Us route is reachable without session', (
    tester,
  ) async {
    AuthStore.instance.setSessionForTest(null);
    AppSettingsController.instance.resetForTest(
      locale: const Locale('en'),
      reducedMotion: true,
      languageSelected: true,
    );
    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/login'),
    );
    await tester.pumpAndSettle();

    final contactLink = find.byKey(const Key('login_contact_button'));
    await tester.ensureVisible(contactLink);
    await tester.tap(contactLink);
    await tester.pumpAndSettle();

    expect(find.byType(ContactUsScreen), findsOneWidget);
  });

  testWidgets('Marathi and English locales isolate script, digits, and currency', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapTestApp(const DashboardScreen(), locale: const Locale('mr')),
    );
    await tester.pumpAndSettle();

    expect(find.text('सोयाबीन'), findsOneWidget);
    expect(find.text('₹४,८६०'), findsOneWidget);
    expect(find.text('+२.४%'), findsOneWidget);
    expect(find.text('Soybean'), findsNothing);

    await tester.pumpWidget(
      _wrapTestApp(const DashboardScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Soybean'), findsOneWidget);
    expect(find.text('₹4,860'), findsOneWidget);
    expect(find.text('+2.4%'), findsOneWidget);
    expect(find.text('Weather'), findsOneWidget);
    expect(find.text('सोयाबीन'), findsNothing);
  });

  testWidgets('Admin deep link to farmer route redirects to AdminDashboard', (
    tester,
  ) async {
    AuthStore.instance.setSessionForTest(
      const FarmerUser(
        id: 'admin-1',
        name: 'Admin',
        mobile: '9876540001',
        role: 'ADMIN',
        status: 'ACTIVE',
      ),
    );
    AppSettingsController.instance.resetForTest(
      locale: const Locale('en'),
      reducedMotion: true,
      languageSelected: true,
    );

    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/farmer/dashboard'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AdminDashboardScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
  });

  testWidgets('Responsive AdminShell adapts between NavigationRail and mobile nav',
      (tester) async {
    AuthStore.instance.setSessionForTest(
      const FarmerUser(
        id: 'admin-1',
        name: 'Admin',
        mobile: '9876540001',
        role: 'ADMIN',
        status: 'ACTIVE',
      ),
    );
    AppSettingsController.instance.resetForTest(
      locale: const Locale('en'),
      reducedMotion: true,
      languageSelected: true,
    );

    await tester.binding.setSurfaceSize(const Size(1024, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/admin/dashboard'),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_nav_rail')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(360, 800));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_nav_rail')), findsNothing);
    expect(find.byKey(const Key('admin_bottom_nav')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Android back from Admin tab returns cleanly to AdminDashboard', (
    tester,
  ) async {
    AuthStore.instance.setSessionForTest(
      const FarmerUser(
        id: 'admin-1',
        name: 'Admin',
        mobile: '9876540001',
        role: 'ADMIN',
        status: 'ACTIVE',
      ),
    );
    AppSettingsController.instance.resetForTest(
      locale: const Locale('en'),
      reducedMotion: true,
      languageSelected: true,
    );

    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/admin/reports'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AdminManagementScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(AdminDashboardScreen), findsOneWidget);
  });

  testWidgets('401 session expiry redirects to Login with localized notice', (
    tester,
  ) async {
    final adapter = DioClient.instance.dio.httpClientAdapter as _MockDioAdapter;
    adapter.force401 = true;

    AppSettingsController.instance.resetForTest(
      locale: const Locale('en'),
      reducedMotion: true,
      languageSelected: true,
    );
    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/farmer/dashboard'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(
      find.text('Your session expired. Please sign in again.'),
      findsOneWidget,
    );
  });

  testWidgets('Unknown route renders localized Not-Found page returning Home', (
    tester,
  ) async {
    AppSettingsController.instance.resetForTest(
      locale: const Locale('en'),
      reducedMotion: true,
      languageSelected: true,
    );
    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/does-not-exist'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Page not found'), findsOneWidget);
    await tester.tap(find.text('Go to home'));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('Logout clears session and blocks return to role dashboard', (
    tester,
  ) async {
    AppSettingsController.instance.resetForTest(
      locale: const Locale('en'),
      reducedMotion: true,
      languageSelected: true,
    );
    await tester.pumpWidget(
      const FarmerConnectApp(initialLocation: '/farmer/dashboard'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);

    await tester.runAsync(() => AuthStore.instance.logout());
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
  });
}
