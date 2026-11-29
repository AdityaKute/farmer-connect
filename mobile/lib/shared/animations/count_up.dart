import 'package:material_ui/material_ui.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/motion/reduced_motion_provider.dart';

/// Smoothly counts up numeric KPI metrics within [AppMotion.emphasis] (360ms).
/// Immediately displays the final value when reduced motion is active.
class CountUpText extends StatefulWidget {
  const CountUpText({
    super.key,
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.formatter,
  });

  final num value;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final String Function(num)? formatter;

  @override
  State<CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends State<CountUpText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _anim;
  num _from = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.emphasis,
    );
    _anim = CurvedAnimation(parent: _controller, curve: AppMotion.enter);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTarget(widget.value);
  }

  @override
  void didUpdateWidget(covariant CountUpText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _from = oldWidget.value;
      _syncTarget(widget.value);
    }
  }

  void _syncTarget(num target) {
    if (isMotionReduced(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isMotionReduced(context)) {
      final text = widget.formatter?.call(widget.value) ??
          (widget.value is int
              ? widget.value.round().toString()
              : widget.value.toStringAsFixed(1));
      return Text('${widget.prefix}$text${widget.suffix}', style: widget.style);
    }

    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final current =
            _from + (widget.value.toDouble() - _from) * _anim.value;
        final text = widget.formatter?.call(current) ??
            (widget.value is int
                ? current.round().toString()
                : current.toStringAsFixed(1));
        return Text(
          '${widget.prefix}$text${widget.suffix}',
          style: widget.style,
        );
      },
    );
  }
}
