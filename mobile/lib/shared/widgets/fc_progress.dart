import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';
import '../animations/progress_bar.dart';

class FcLabeledProgress extends StatelessWidget {
  const FcLabeledProgress({
    super.key,
    required this.value,
    required this.max,
    required this.leadingText,
    required this.trailingText,
    this.color,
  });

  final num value;
  final num max;
  final String leadingText;
  final String trailingText;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ratio = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                leadingText,
                style: AppTextStyles.caption(
                  context,
                  color: context.fcInk,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              trailingText,
              style: AppTextStyles.caption(
                context,
                color: context.fcPrimary,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
        AppSpacing.gapSm,
        AnimatedProgressBar(progress: ratio, color: color),
      ],
    );
  }
}
