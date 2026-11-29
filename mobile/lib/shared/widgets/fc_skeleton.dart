import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/motion/reduced_motion_provider.dart';
import '../animations/skeleton_shimmer.dart';
import 'fc_card.dart';

/// Smoothly switches between skeleton loading placeholder and loaded content
/// using [AnimatedSwitcher], guaranteeing zero blank transition frames.
class FcLoadSwitcher extends StatelessWidget {
  const FcLoadSwitcher({
    super.key,
    required this.loading,
    required this.skeleton,
    required this.child,
  });

  final bool loading;
  final Widget skeleton;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = isMotionReduced(context);
    return AnimatedSwitcher(
      duration: AppMotion.resolveDuration(AppMotion.fast, reduced),
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exit,
      child: loading
          ? KeyedSubtree(key: const ValueKey('fc_skeleton'), child: skeleton)
          : KeyedSubtree(key: const ValueKey('fc_content'), child: child),
    );
  }
}

class FcDashboardSkeleton extends StatelessWidget {
  const FcDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FcCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonShimmer(height: 18, width: 140),
              AppSpacing.gapMd,
              SkeletonShimmer(height: 36, width: 190),
              AppSpacing.gapSm,
              SkeletonShimmer(height: 16, width: double.infinity),
            ],
          ),
        ),
        AppSpacing.gapBase,
        Row(
          children: [
            Expanded(child: SkeletonShimmer(height: 82, radius: AppRadiusTokens.md)),
            AppSpacing.gapSm,
            Expanded(child: SkeletonShimmer(height: 82, radius: AppRadiusTokens.md)),
            AppSpacing.gapSm,
            Expanded(child: SkeletonShimmer(height: 82, radius: AppRadiusTokens.md)),
          ],
        ),
        AppSpacing.gapBase,
        FcListSkeleton(itemCount: 3),
      ],
    );
  }
}

class FcListSkeleton extends StatelessWidget {
  const FcListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(itemCount, (i) {
        return Padding(
          padding: EdgeInsets.only(bottom: i == itemCount - 1 ? 0 : AppSpacing.md),
          child: const FcCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SkeletonShimmer(height: 18, width: 90, radius: AppRadiusTokens.pill),
                    Spacer(),
                    SkeletonShimmer(height: 16, width: 64),
                  ],
                ),
                AppSpacing.gapMd,
                SkeletonShimmer(height: 20, width: 220),
                AppSpacing.gapSm,
                SkeletonShimmer(height: 14, width: double.infinity),
              ],
            ),
          ),
        );
      }),
    );
  }
}
