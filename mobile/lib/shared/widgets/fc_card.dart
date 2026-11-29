import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/motion/reduced_motion_provider.dart';

class FcCard extends StatefulWidget {
  const FcCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.backgroundColor,
    this.borderColor,
    this.radius = AppRadiusTokens.md,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;

  @override
  State<FcCard> createState() => _FcCardState();
}

class _FcCardState extends State<FcCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = isMotionReduced(context);
    final bg = widget.backgroundColor ?? context.fcSurface;
    final line = widget.borderColor ?? context.fcLine;

    final card = Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(widget.radius),
        side: BorderSide(color: line),
      ),
      clipBehavior: Clip.antiAlias,
      child: widget.onTap == null
          ? Padding(padding: widget.padding, child: widget.child)
          : InkWell(
              onTap: widget.onTap,
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.touchMin,
                ),
                child: Padding(padding: widget.padding, child: widget.child),
              ),
            ),
    );

    if (widget.onTap == null || reduced) return card;

    return AnimatedScale(
      scale: _pressed ? 0.985 : 1.0,
      duration: AppMotion.fast,
      curve: AppMotion.enter,
      child: card,
    );
  }
}
