# FC-P11 — Market prices
Priority: P1 | Screen: Market prices | Depends on: FC-P02, FC-P03, FC-P04, FC-P10

## Prompt

[FC-P11] Market prices
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Market price listing with animated chart and CountUp.

ANIMATION TIMELINE:
1. Hero image/header: 0ms
2. CountUp for price values: 600ms duration
3. Bar chart bars grow: 320ms with 30ms stagger per bar

ON FILTER CHANGE:
- CountUp from old value to new value
- FlipLayout reorder: 200–320ms (P2 priority feature)

CHART:
- BarChartPainter using CustomPainter (do NOT use fl_chart for this prompt)
- One accent colour only
- Today's bar visually emphasised

FILTERS:
- Filter chips open a BottomSheet

TESTS REQUIRED:
- BarChartPainter geometry (bar heights, spacing)
- All loading/empty/error/offline states
- Reduced motion: show final values immediately (no grow animation)
- CountUp end value is correct

DEPENDS ON: FC-P02, FC-P03, FC-P04, FC-P10
