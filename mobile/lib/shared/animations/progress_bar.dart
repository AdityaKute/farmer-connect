import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/formatters.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/motion/reduced_motion_provider.dart';

/// Progress bar that animates smoothly within [AppMotion.standard] and clamps cleanly to [0, 1].
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.progress,
    this.height = 8,
    this.color,
    this.backgroundColor,
  });

  final double progress;
  final double height;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final reduced = isMotionReduced(context);
    final isMarathi = AppSettingsScope.of(context).isMarathi;
    final l10n = AppLocalizations.of(context);
    final fillColor = color ?? context.fcPrimary;
    final trackColor = backgroundColor ?? context.fcSurfaceMuted;
    final semanticPct = l10n.percentLabel(
      formatLocaleDigits((clamped * 100).round(), isMarathi: isMarathi),
    );

    return Semantics(
      label: semanticPct,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadiusTokens.pill),
        child: Container(
          height: height,
          width: double.infinity,
          color: trackColor,
          child: LayoutBuilder(
            builder: (_, constraints) {
              return Align(
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: AppMotion.resolveDuration(AppMotion.standard, reduced),
                  curve: AppMotion.enter,
                  width: constraints.maxWidth * clamped,
                  height: height,
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: BorderRadius.circular(AppRadiusTokens.pill),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
