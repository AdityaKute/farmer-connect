import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/motion/reduced_motion_provider.dart';

/// Custom gradient-sweep skeleton placeholder implemented directly with Flutter's
/// AnimationController (no third-party shimmer package). Pauses automatically
/// when reduced motion is enabled, ticker mode is disabled, or app is paused.
class SkeletonShimmer extends StatefulWidget {
  const SkeletonShimmer({
    super.key,
    required this.height,
    this.width = double.infinity,
    this.radius = AppRadiusTokens.sm,
  });

  final double height;
  final double width;
  final double radius;

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  bool _appPaused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAnimationState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appPaused =
        state == AppLifecycleState.paused || state == AppLifecycleState.inactive;
    _updateAnimationState();
  }

  void _updateAnimationState() {
    final reduced = isMotionReduced(context);
    final ticking = TickerMode.valuesOf(context).enabled;
    if (reduced || !ticking || _appPaused) {
      if (_controller.isAnimating) _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = context.fcSurfaceMuted;
    final highlight = context.isDarkMode
        ? const Color(0xFF283D32)
        : const Color(0xFFFFFFFF);
    final reduced = isMotionReduced(context);

    if (reduced) {
      return Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final slide = -1.0 + _controller.value * 3.0;
        return Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(slide - 1.0, 0),
              end: Alignment(slide, 0),
              colors: [baseColor, highlight, baseColor],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}
