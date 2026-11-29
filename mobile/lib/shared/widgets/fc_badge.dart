import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';

enum FcBadgeTone { mint, amber, blue, purple, red, neutral }

class FcBadge extends StatelessWidget {
  const FcBadge({
    super.key,
    required this.label,
    this.tone = FcBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final FcBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      FcBadgeTone.mint => (context.fcTintMint, context.fcPrimaryDeep),
      FcBadgeTone.amber => (context.fcTintAmber, context.fcAmberText),
      FcBadgeTone.blue => (context.fcTintBlue, context.fcBlue),
      FcBadgeTone.purple => (
          context.fcTintPurple,
          context.isDarkMode ? AppColorTokens.darkPurple : AppColorTokens.purple,
        ),
      FcBadgeTone.red => (context.fcTintRed, context.fcRed),
      FcBadgeTone.neutral => (context.fcSurfaceMuted, context.fcMuted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadiusTokens.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(
                context,
                color: fg,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
