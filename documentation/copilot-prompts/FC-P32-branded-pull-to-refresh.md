# FC-P32 — Branded pull-to-refresh
Priority: P3 | Screen: All refreshable screens | Depends on: FC-P10

## Prompt

[FC-P32] Branded pull-to-refresh
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Brand-styled pull-to-refresh indicator.

FILE: lib/widgets/fc_refresh.dart

IMPLEMENTATION:
- Style RefreshIndicator with Farmer Connect brand colours (primary green)
- Optional: cheap leaf CustomPainter for a branded touch (keep it cheap — no heavy effects)

REDUCED MOTION:
- Show standard static progress indicator (no custom animation)

PERFORMANCE:
- Zero frame-time regression vs default RefreshIndicator

TESTS REQUIRED:
- Refresh callback triggers correctly
- Reduced motion shows standard static indicator

DEPENDS ON: FC-P10
