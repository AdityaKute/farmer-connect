import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'motion_tokens.dart';
import 'reduced_motion_provider.dart';

/// Shared-axis / fade-through transition for primary bottom-navigation tab changes.
Page<T> buildFcTabPage<T>({
  required LocalKey key,
  required Widget child,
  required BuildContext context,
}) {
  final reduced = isMotionReduced(context);
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: AppMotion.resolveDuration(AppMotion.standard, reduced),
    reverseTransitionDuration: AppMotion.resolveDuration(AppMotion.fast, reduced),
    transitionsBuilder: (ctx, animation, secondaryAnimation, pageChild) {
      final nowReduced = isMotionReduced(ctx);
      final fade = CurvedAnimation(parent: animation, curve: AppMotion.enter);
      if (nowReduced) {
        return FadeTransition(opacity: fade, child: pageChild);
      }
      final scale = Tween<double>(begin: 0.985, end: 1.0).animate(fade);
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(
          scale: scale,
          child: pageChild,
        ),
      );
    },
  );
}

/// Pushed page transition: enter uses fade + 12px upward slide; exit fades.
/// Preserves iOS edge swipe-back gesture interactively when popped.
Page<T> buildFcPushPage<T>({
  required LocalKey key,
  required Widget child,
  required BuildContext context,
}) {
  final reduced = isMotionReduced(context);
  final wrapped = (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
      ? _IosSwipeBackLayer(child: child)
      : child;

  return CustomTransitionPage<T>(
    key: key,
    child: wrapped,
    transitionDuration: AppMotion.resolveDuration(AppMotion.standard, reduced),
    reverseTransitionDuration: AppMotion.resolveDuration(AppMotion.fast, reduced),
    transitionsBuilder: (ctx, animation, secondaryAnimation, pageChild) {
      final nowReduced = isMotionReduced(ctx);
      final isEntering = animation.status != AnimationStatus.reverse;
      final curved = CurvedAnimation(
        parent: animation,
        curve: isEntering ? AppMotion.enter : AppMotion.exit,
      );

      if (nowReduced || !isEntering) {
        return FadeTransition(opacity: curved, child: pageChild);
      }

      return AnimatedBuilder(
        animation: curved,
        builder: (_, inner) {
          final dy = (1.0 - curved.value) * AppMotion.pageSlidePx;
          return Opacity(
            opacity: curved.value,
            child: Transform.translate(
              offset: Offset(0, dy),
              child: inner,
            ),
          );
        },
        child: pageChild,
      );
    },
  );
}

class _IosSwipeBackLayer extends StatefulWidget {
  const _IosSwipeBackLayer({required this.child});
  final Widget child;

  @override
  State<_IosSwipeBackLayer> createState() => _IosSwipeBackLayerState();
}

class _IosSwipeBackLayerState extends State<_IosSwipeBackLayer> {
  double _dragX = 0.0;
  bool _tracking = false;

  @override
  Widget build(BuildContext context) {
    final reduced = isMotionReduced(context);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (details) {
        if (details.localPosition.dx <= 28 && Navigator.of(context).canPop()) {
          setState(() {
            _tracking = true;
            _dragX = 0;
          });
        }
      },
      onHorizontalDragUpdate: (details) {
        if (!_tracking) return;
        setState(() {
          _dragX = (_dragX + details.delta.dx).clamp(0.0, 260.0);
        });
      },
      onHorizontalDragEnd: (details) {
        if (!_tracking) return;
        final shouldPop =
            _dragX > 72 || (details.primaryVelocity ?? 0) > 380;
        setState(() {
          _tracking = false;
          _dragX = 0;
        });
        if (shouldPop && context.mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).maybePop();
        }
      },
      onHorizontalDragCancel: () {
        if (_tracking) {
          setState(() {
            _tracking = false;
            _dragX = 0;
          });
        }
      },
      child: reduced || _dragX == 0
          ? widget.child
          : Transform.translate(
              offset: Offset(_dragX, 0),
              child: widget.child,
            ),
    );
  }
}
