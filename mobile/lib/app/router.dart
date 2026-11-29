import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../core/auth/auth_store.dart';
import '../core/l10n/app_localizations.dart';
import '../core/motion/page_transitions.dart';
import '../core/motion/reduced_motion_provider.dart';
import '../features/admin/admin_dashboard_screen.dart';
import '../features/admin/admin_management_screen.dart';
import '../features/auth/language_select_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/farm_ai/farm_ai_screen.dart';
import '../features/fundraising/campaign_detail_screen.dart';
import '../features/fundraising/fundraising_screen.dart';
import '../features/market/market_detail_screen.dart';
import '../features/market/market_models.dart';
import '../features/market/market_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/polls/polls_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/support/contact_us_screen.dart';
import '../features/updates/update_detail_screen.dart';
import '../features/updates/updates_models.dart';
import '../features/updates/updates_screen.dart';
import 'admin_shell.dart';
import 'app_shell.dart';

GoRouter createAppRouter({
  required AuthStore auth,
  required AppSettingsController settings,
  String? initialLocation,
}) {
  final currentUser = auth.user;
  final startLoc = initialLocation ??
      (!auth.isAuthenticated || currentUser == null
          ? (settings.languageSelected ? '/login' : '/language')
          : (currentUser.isAdmin
              ? '/admin/dashboard'
              : ((auth.onboardingWizardActive ||
                      auth.pendingRegistration ||
                      currentUser.needsOnboarding)
                  ? '/onboarding'
                  : '/farmer/dashboard')));

  return GoRouter(
    initialLocation: startLoc,
    refreshListenable: Listenable.merge([auth, settings]),
    redirect: (context, state) {
      if (auth.isRestoring) return null;

      final loc = state.matchedLocation;
      final user = auth.user;

      if (loc == '/contact' || loc == '/contact-us') return null;

      if (!settings.languageSelected && loc != '/language') {
        return '/language';
      }

      if (!auth.isAuthenticated || user == null) {
        if (loc == '/language' || loc == '/login') return null;
        return '/login';
      }

      if (user.status == 'SUSPENDED') {
        return loc == '/login' ? null : '/login';
      }

      if (user.isAdmin) {
        if (loc == '/language' ||
            loc == '/login' ||
            loc == '/register' ||
            loc == '/onboarding' ||
            loc.startsWith('/farmer')) {
          return '/admin/dashboard';
        }
        return null;
      }

      if (!user.isFarmer) {
        return loc == '/login' ? null : '/login';
      }

      final requiresOnboarding = auth.onboardingWizardActive ||
          auth.pendingRegistration ||
          user.needsOnboarding;
      if (requiresOnboarding) {
        return loc == '/onboarding' ? null : '/onboarding';
      }

      if (loc == '/login' ||
          loc == '/language' ||
          loc == '/register' ||
          loc == '/onboarding' ||
          loc.startsWith('/admin')) {
        return '/farmer/dashboard';
      }

      return null;
    },
    errorBuilder: (context, state) {
      final l10n = AppLocalizations.of(context);
      final user = auth.user;
      final homeTarget = user == null
          ? '/login'
          : (user.isAdmin ? '/admin/dashboard' : '/farmer/dashboard');
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.notFoundTitle),
                  const SizedBox(height: 8),
                  Text(l10n.notFoundDescription),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => context.go(homeTarget),
                    child: Text(l10n.goHome),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
    routes: [
      GoRoute(
        path: '/language',
        pageBuilder: (context, state) => buildFcPushPage(
          key: state.pageKey,
          context: context,
          child: const LanguageSelectScreen(),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => buildFcPushPage(
          key: state.pageKey,
          context: context,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/contact',
        pageBuilder: (context, state) => buildFcPushPage(
          key: state.pageKey,
          context: context,
          child: const ContactUsScreen(),
        ),
      ),
      GoRoute(
        path: '/contact-us',
        redirect: (_, __) => '/contact',
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => buildFcPushPage(
          key: state.pageKey,
          context: context,
          child: const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: '/register',
        redirect: (_, __) => '/onboarding',
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(
          currentLocation: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/farmer/dashboard',
            pageBuilder: (context, state) => buildFcTabPage(
              key: state.pageKey,
              context: context,
              child: const DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/farmer/market',
            pageBuilder: (context, state) => buildFcTabPage(
              key: state.pageKey,
              context: context,
              child: MarketScreen(
                initialCrop: state.uri.queryParameters['crop'],
              ),
            ),
          ),
          GoRoute(
            path: '/farmer/updates',
            pageBuilder: (context, state) => buildFcTabPage(
              key: state.pageKey,
              context: context,
              child: const UpdatesScreen(),
            ),
          ),
          GoRoute(
            path: '/farmer/ai',
            pageBuilder: (context, state) => buildFcTabPage(
              key: state.pageKey,
              context: context,
              child: const FarmAiScreen(),
            ),
          ),
          GoRoute(
            path: '/farmer/profile',
            pageBuilder: (context, state) => buildFcTabPage(
              key: state.pageKey,
              context: context,
              child: const ProfileScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/market/:id',
        pageBuilder: (context, state) => buildFcPushPage(
          key: state.pageKey,
          context: context,
          child: MarketDetailScreen(
            rateId: state.pathParameters['id'] ?? '',
            initialRate: state.extra is MarketRateItem
                ? state.extra as MarketRateItem
                : null,
          ),
        ),
      ),
      GoRoute(
        path: '/updates/:id',
        pageBuilder: (context, state) => buildFcPushPage(
          key: state.pageKey,
          context: context,
          child: UpdateDetailScreen(
            updateId: state.pathParameters['id'] ?? '',
            item: state.extra is UpdateItem ? state.extra as UpdateItem : null,
          ),
        ),
      ),
      GoRoute(
        path: '/polls',
        pageBuilder: (context, state) => buildFcPushPage(
          key: state.pageKey,
          context: context,
          child: const PollsScreen(),
        ),
      ),
      GoRoute(
        path: '/fundraising',
        pageBuilder: (context, state) => buildFcPushPage(
          key: state.pageKey,
          context: context,
          child: const FundraisingScreen(),
        ),
      ),
      GoRoute(
        path: '/campaigns/:id',
        pageBuilder: (context, state) => buildFcPushPage(
          key: state.pageKey,
          context: context,
          child: CampaignDetailScreen(
            campaignId: state.pathParameters['id'] ?? '',
            campaign: state.extra is CampaignItem
                ? state.extra as CampaignItem
                : null,
          ),
        ),
      ),
      GoRoute(
        path: '/notifications',
        pageBuilder: (context, state) => buildFcPushPage(
          key: state.pageKey,
          context: context,
          child: const NotificationsScreen(),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(
          currentLocation: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/admin/dashboard',
            pageBuilder: (context, state) => buildFcTabPage(
              key: state.pageKey,
              context: context,
              child: const AdminDashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/admin/reports',
            pageBuilder: (context, state) => buildFcTabPage(
              key: state.pageKey,
              context: context,
              child: const AdminManagementScreen(section: AdminSection.reports),
            ),
          ),
          GoRoute(
            path: '/admin/users',
            pageBuilder: (context, state) => buildFcTabPage(
              key: state.pageKey,
              context: context,
              child: const AdminManagementScreen(section: AdminSection.users),
            ),
          ),
          GoRoute(
            path: '/admin/markets',
            pageBuilder: (context, state) => buildFcTabPage(
              key: state.pageKey,
              context: context,
              child: const AdminManagementScreen(section: AdminSection.markets),
            ),
          ),
          GoRoute(
            path: '/admin/content',
            pageBuilder: (context, state) => buildFcTabPage(
              key: state.pageKey,
              context: context,
              child: const AdminManagementScreen(section: AdminSection.content),
            ),
          ),
          GoRoute(
            path: '/admin/settings',
            pageBuilder: (context, state) => buildFcTabPage(
              key: state.pageKey,
              context: context,
              child: const AdminManagementScreen(section: AdminSection.settings),
            ),
          ),
        ],
      ),
    ],
  );
}
