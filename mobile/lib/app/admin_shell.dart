import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../core/auth/auth_store.dart';
import '../core/design/spacing.dart';
import '../core/design/typography.dart';
import '../core/l10n/app_localizations.dart';
import '../core/motion/reduced_motion_provider.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  static const List<String> _routes = [
    '/admin/dashboard',
    '/admin/reports',
    '/admin/users',
    '/admin/markets',
    '/admin/content',
    '/admin/settings',
  ];

  int get _selectedIndex {
    final idx = _routes.indexWhere((r) => currentLocation.startsWith(r));
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = AppSettingsScope.of(context);
    final auth = AuthScope.of(context);
    final selected = _selectedIndex;

    final destinations = [
      (
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard_rounded,
        label: l10n.adminNavDashboard,
      ),
      (
        icon: Icons.assignment_late_outlined,
        activeIcon: Icons.assignment_late_rounded,
        label: l10n.adminNavReports,
      ),
      (
        icon: Icons.people_outline_rounded,
        activeIcon: Icons.people_rounded,
        label: l10n.adminNavUsers,
      ),
      (
        icon: Icons.storefront_outlined,
        activeIcon: Icons.storefront_rounded,
        label: l10n.adminNavMarkets,
      ),
      (
        icon: Icons.campaign_outlined,
        activeIcon: Icons.campaign_rounded,
        label: l10n.adminNavContent,
      ),
      (
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings_rounded,
        label: l10n.adminNavSettings,
      ),
    ];

    Future<void> handleLogout() async {
      await auth.logout();
      if (context.mounted) context.go('/login');
    }

    return PopScope(
      canPop: selected == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && selected != 0) {
          context.go(_routes[0]);
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 840;
          final extended = constraints.maxWidth >= 1080;

          return Scaffold(
            backgroundColor: context.fcBackground,
            appBar: AppBar(
              leadingWidth: isWide ? 56 : null,
              leading: isWide
                  ? Padding(
                      padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadiusTokens.sm),
                        child: Image.asset(
                          'assets/icons/farmer-favicon.png',
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.admin_panel_settings_outlined,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  : null,
              title: Text(l10n.adminPortalLabel),
              actions: [
                TextButton(
                  onPressed: () => settings.setLocale(
                    settings.isMarathi ? 'en' : 'mr',
                  ),
                  child: Text(
                    settings.isMarathi ? l10n.langShortEn : l10n.langShortMr,
                    style: AppTextStyles.body(
                      context,
                      color: Colors.white,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('admin_contact_btn'),
                  icon: const Icon(Icons.support_agent_outlined),
                  tooltip: l10n.supportTitle,
                  onPressed: () => context.push('/contact'),
                ),
                IconButton(
                  key: const Key('admin_logout_btn'),
                  icon: const Icon(Icons.logout_rounded),
                  tooltip: l10n.logoutAction,
                  onPressed: handleLogout,
                ),
              ],
            ),
            drawer: isWide
                ? null
                : NavigationDrawer(
                    key: const Key('admin_drawer'),
                    selectedIndex: selected,
                    onDestinationSelected: (idx) {
                      Navigator.of(context).pop();
                      if (idx != selected) context.go(_routes[idx]);
                    },
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                        child: Text(
                          l10n.adminPortalLabel,
                          style: AppTextStyles.title(
                            context,
                            color: context.fcPrimaryDeep,
                          ),
                        ),
                      ),
                      for (final d in destinations)
                        NavigationDrawerDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.activeIcon),
                          label: Text(d.label),
                        ),
                      const Divider(height: 24),
                      ListTile(
                        leading: const Icon(Icons.support_agent_outlined),
                        title: Text(l10n.supportTitle),
                        onTap: () {
                          Navigator.of(context).pop();
                          context.push('/contact');
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.logout_rounded),
                        title: Text(l10n.logoutAction),
                        onTap: () {
                          Navigator.of(context).pop();
                          handleLogout();
                        },
                      ),
                    ],
                  ),
            body: SafeArea(
              top: false,
              child: isWide
                  ? Row(
                      children: [
                        NavigationRail(
                          key: const Key('admin_nav_rail'),
                          selectedIndex: selected,
                          extended: extended,
                          minWidth: 80,
                          onDestinationSelected: (idx) {
                            if (idx != selected) context.go(_routes[idx]);
                          },
                          destinations: [
                            for (final d in destinations)
                              NavigationRailDestination(
                                icon: Icon(d.icon),
                                selectedIcon: Icon(d.activeIcon),
                                label: Text(d.label),
                              ),
                          ],
                        ),
                        VerticalDivider(width: 1, color: context.fcLine),
                        Expanded(child: child),
                      ],
                    )
                  : child,
            ),
            bottomNavigationBar: isWide
                ? null
                : NavigationBar(
                    key: const Key('admin_bottom_nav'),
                    selectedIndex: selected > 3 ? 0 : selected,
                    onDestinationSelected: (idx) {
                      if (_routes[idx] != currentLocation) {
                        context.go(_routes[idx]);
                      }
                    },
                    destinations: [
                      for (int i = 0; i < 4; i++)
                        NavigationDestination(
                          icon: Icon(destinations[i].icon),
                          selectedIcon: Icon(destinations[i].activeIcon),
                          label: destinations[i].label,
                        ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
