import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/motion/reduced_motion_provider.dart';

/// Staggers the initial entrance of list cards (30ms per item, max 8 items,
/// total completion <= 400ms). Plays once on first mount and never blocks content.
class StaggeredReveal extends StatefulWidget {
  const StaggeredReveal({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  State<StaggeredReveal> createState() => _StaggeredRevealState();
}

class _StaggeredRevealState extends State<StaggeredReveal>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final reduced = isMotionReduced(context);
    final delay = AppMotion.staggerDelayFor(widget.index, reduced: reduced);
    final duration = AppMotion.resolveDuration(AppMotion.standard, reduced);

    _controller = AnimationController(vsync: this, duration: duration);
    if (reduced || widget.index >= AppMotion.staggerMaxItems) {
      _controller!.forward();
    } else if (delay == Duration.zero) {
      _controller!.forward();
    } else {
      _timer = Timer(delay, () {
        if (mounted) _controller?.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return widget.child;

    final reduced = isMotionReduced(context);
    final curved = CurvedAnimation(parent: controller, curve: AppMotion.enter);

    return AnimatedBuilder(
      animation: curved,
      builder: (_, child) {
        final dy = reduced ? 0.0 : (1.0 - curved.value) * AppMotion.pageSlidePx;
        return Opacity(
          opacity: curved.value,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
