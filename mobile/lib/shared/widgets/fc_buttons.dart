import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/motion/reduced_motion_provider.dart';

class FcPrimaryButton extends StatelessWidget {
  const FcPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = AnimatedSize(
      duration: AppMotion.resolveDuration(AppMotion.fast, isMotionReduced(context)),
      curve: AppMotion.enter,
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (loading) ...[
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Colors.white,
              ),
            ),
            AppSpacing.gapSm,
          ] else if (icon != null) ...[
            Icon(icon, size: 18),
            AppSpacing.gapSm,
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    final button = ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: child,
    );

    return expand
        ? SizedBox(
            width: double.infinity,
            height: AppSpacing.touchMin,
            child: button,
          )
        : ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.touchMin),
            child: button,
          );
  }
}

class FcSecondaryButton extends StatelessWidget {
  const FcSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final btn = OutlinedButton.icon(
      onPressed: onPressed,
      icon: icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    final plainBtn = OutlinedButton(
      onPressed: onPressed,
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    final target = icon != null ? btn : plainBtn;
    return expand
        ? SizedBox(width: double.infinity, height: AppSpacing.touchMin, child: target)
        : ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.touchMin),
            child: target,
          );
  }
}

class FcGhostButton extends StatelessWidget {
  const FcGhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(AppSpacing.touchMin, AppSpacing.touchMin),
        foregroundColor: color ?? context.fcPrimary,
      ),
      child: Text(label),
    );
  }
}
