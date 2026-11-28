# FC-P33 — Sliding nav indicator
Priority: P3 | Screen: Bottom navigation | Depends on: FC-P05

## Prompt

[FC-P33] Sliding nav indicator
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Sliding bottom navigation tab indicator.

WIDGET: SlidingNavIndicator

APPEARANCE:
- Animated 3–4dp bar under the selected tab item
- Colour: primary green

ANIMATION:
- AnimatedPositioned: bar slides between tabs
- Duration: 200ms
- Curve: moveCurve (easeInOutCubic or similar smooth curve)

REDUCED MOTION:
- Indicator jumps instantly to new position (zero duration)

PERFORMANCE:
- Zero extra widget rebuilds when tab changes

LONG LABEL SAFETY:
- Long Marathi labels must wrap without moving the indicator off-centre
- Indicator position tied to tab index, not label width

TESTS REQUIRED:
- Indicator position is correct for each of the 5 tabs
- Reduced motion: indicator moves instantly (no interpolation)

DEPENDS ON: FC-P05
