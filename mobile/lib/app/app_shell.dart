import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../core/design/spacing.dart';
import '../core/design/typography.dart';
import '../core/l10n/app_localizations.dart';
import '../core/motion/motion_tokens.dart';
import '../core/motion/reduced_motion_provider.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  static const List<String> _tabRoutes = [
    '/farmer/dashboard',
    '/farmer/market',
    '/farmer/updates',
    '/farmer/ai',
    '/farmer/profile',
  ];

  int get _selectedIndex {
    final idx = _tabRoutes.indexWhere((r) => currentLocation.startsWith(r));
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = _selectedIndex;
    final reduced = isMotionReduced(context);

    final destinations = [
      (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: l10n.navHome),
      (
        icon: Icons.storefront_outlined,
        activeIcon: Icons.storefront_rounded,
        label: l10n.navMarket,
      ),
      (
        icon: Icons.newspaper_outlined,
        activeIcon: Icons.newspaper_rounded,
        label: l10n.navUpdates,
      ),
      (
        icon: Icons.auto_awesome_outlined,
        activeIcon: Icons.auto_awesome_rounded,
        label: l10n.navAi,
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: l10n.navProfile,
      ),
    ];

    return PopScope(
      canPop: selected == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && selected != 0) {
          context.go(_tabRoutes[0]);
        }
      },
      child: Scaffold(
        backgroundColor: context.fcBackground,
        appBar: AppBar(
          leadingWidth: 52,
          leading: Padding(
            padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadiusTokens.sm),
              child: Image.asset(
                'assets/icons/farmer-favicon.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.agriculture_rounded,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          title: Text(l10n.appTitle),
          actions: [
            IconButton(
              key: const Key('shell_polls_btn'),
              icon: const Icon(Icons.how_to_vote_outlined),
              tooltip: l10n.pollsTitle,
              constraints: const BoxConstraints(
                minWidth: AppSpacing.touchMin,
                minHeight: AppSpacing.touchMin,
              ),
              onPressed: () => context.push('/polls'),
            ),
            IconButton(
              key: const Key('shell_notifications_btn'),
              icon: const Icon(Icons.notifications_outlined),
              tooltip: l10n.notificationsTitle,
              constraints: const BoxConstraints(
                minWidth: AppSpacing.touchMin,
                minHeight: AppSpacing.touchMin,
              ),
              onPressed: () => context.push('/notifications'),
            ),
          ],
        ),
        body: SafeArea(top: false, child: child),
        bottomNavigationBar: _FcAnimatedBottomBar(
          destinations: destinations,
          selectedIndex: selected,
          reducedMotion: reduced,
          onSelected: (index) {
            if (index != selected) {
              context.go(_tabRoutes[index]);
            }
          },
        ),
      ),
    );
  }
}

class _FcAnimatedBottomBar extends StatelessWidget {
  const _FcAnimatedBottomBar({
    required this.destinations,
    required this.selectedIndex,
    required this.reducedMotion,
    required this.onSelected,
  });

  final List<({IconData icon, IconData activeIcon, String label})> destinations;
  final int selectedIndex;
  final bool reducedMotion;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final dur = AppMotion.resolveDuration(AppMotion.fast, reducedMotion);

    return Container(
      decoration: BoxDecoration(
        color: context.fcSurface,
        border: Border(top: BorderSide(color: context.fcLine)),
      ),
      padding: EdgeInsets.only(bottom: bottomPad),
      height: 68 + bottomPad,
      child: LayoutBuilder(
        builder: (_, constraints) {
          final slotWidth = constraints.maxWidth / destinations.length;
          return Stack(
            children: [
              // Animated active pill indicator
              AnimatedPositioned(
                duration: dur,
                curve: AppMotion.enter,
                left: selectedIndex * slotWidth + (slotWidth - 52) / 2,
                top: 8,
                child: Container(
                  width: 52,
                  height: 30,
                  decoration: BoxDecoration(
                    color: context.fcTintMint,
                    borderRadius: BorderRadius.circular(AppRadiusTokens.pill),
                  ),
                ),
              ),
              Row(
                children: [
                  for (int i = 0; i < destinations.length; i++)
                    Expanded(
                      child: InkWell(
                        onTap: () => onSelected(i),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedScale(
                              scale: (!reducedMotion && i == selectedIndex)
                                  ? 1.12
                                  : 1.0,
                              duration: dur,
                              curve: AppMotion.enter,
                              child: Icon(
                                i == selectedIndex
                                    ? destinations[i].activeIcon
                                    : destinations[i].icon,
                                size: 22,
                                color: i == selectedIndex
                                    ? context.fcPrimaryDeep
                                    : context.fcMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              destinations[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption(
                                context,
                                color: i == selectedIndex
                                    ? context.fcPrimaryDeep
                                    : context.fcMuted,
                                weight: i == selectedIndex
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
