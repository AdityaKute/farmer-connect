# FC-P02 — Motion foundation
Priority: P0 | Screen: Whole app | Depends on: FC-P01

## Prompt

[FC-P02] Motion foundation
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Implement the core animation/motion system that all later prompts build on.

FCMOTION TOKENS:
- instant: 0ms
- fast: 120ms
- base: 200ms
- slow: 320ms
- chart: 600ms
- staggerStep: 40ms (max total stagger 320ms)

CURVES: easeOutCubic / easeInCubic / easeInOutCubic

MOTION PREFS: full | reduced | minimal tiers

COMPONENTS TO IMPLEMENT:
- MotionTimeline: orchestrates multiple animations over one AnimationController
- StaggeredReveal: fade + 8dp slide, from: start | center | edges, columns support
- Reveal: animate once on first build only
- FlipLayout: keyed children, capture Rects, invert Transform, animate to identity
- CountUp: TweenAnimationBuilder for numeric count-up
- PressableScale: 0.98 scale at 120ms on press

REDUCED MOTION RULES:
- No translation/scale animations
- Fades <= 100ms only
- Final values shown immediately

TESTS REQUIRED:
- Interval math correctness
- Prefs resolution (full/reduced/minimal)
- Stagger order verification
- Reveal fires only once
- FlipLayout reorder animation
- No leaked AnimationControllers

DEPENDS ON: FC-P01
