import 'package:material_ui/material_ui.dart';
import '../design/tokens.g.dart';

/// Shared motion tokens matching CSS & GSAP web values.
abstract final class AppMotion {
  static const Duration fast = AppMotionGenerated.fast; // 150ms
  static const Duration standard = AppMotionGenerated.standard; // 240ms
  static const Duration emphasis = AppMotionGenerated.emphasis; // 360ms
  static const Duration stagger = AppMotionGenerated.stagger; // 30ms
  static const int staggerMaxItems = AppMotionGenerated.staggerMaxItems; // 8
  static const Duration maxTotalEntrance = AppMotionGenerated.maxTotalEntrance; // 400ms
  static const double pageSlidePx = AppMotionGenerated.pageSlidePx; // 12px
  static const Duration reducedFade = AppMotionGenerated.reducedFade; // 80ms (<= 100ms)

  static const Curve enter = AppMotionGenerated.enter; // easeOutCubic
  static const Curve exit = AppMotionGenerated.exit; // easeInCubic
  static const Curve inOut = AppMotionGenerated.inOut; // easeInOutCubic

  /// Returns an entrance duration clamped to [reducedFade] under reduced motion.
  static Duration resolveDuration(Duration preferred, bool reduced) {
    if (reduced) {
      return preferred > reducedFade ? reducedFade : preferred;
    }
    return preferred;
  }

  /// Calculates item stagger delay while ensuring total entrance stays <= 400ms.
  static Duration staggerDelayFor(int index, {required bool reduced}) {
    if (reduced || index <= 0) return Duration.zero;
    final clampedIndex = index < staggerMaxItems ? index : staggerMaxItems - 1;
    final delayMs = clampedIndex * stagger.inMilliseconds;
    // Leave at least 160ms for item entrance so total finish <= 400ms.
    const maxDelayMs = 160;
    return Duration(milliseconds: delayMs > maxDelayMs ? maxDelayMs : delayMs);
  }
}
