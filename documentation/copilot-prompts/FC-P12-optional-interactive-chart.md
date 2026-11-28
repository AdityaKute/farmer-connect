# FC-P12 — Optional interactive chart
Priority: P2 | Screen: Market prices (enhancement) | Depends on: FC-P11

## Prompt

[FC-P12] Optional interactive chart
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Add an optional interactive line chart to the Market Prices screen using fl_chart.

BEFORE ADDING:
- Confirm fl_chart is under MIT licence
- Add to pubspec.yaml only if the project owner approves

CHART:
- fl_chart LineChart with tooltip on tap/hover

FALLBACK:
- Table view toggle — user can switch between chart and table
- Must work if fl_chart is not installed

ACCESSIBILITY:
- Table toggle must be accessible (screen reader navigable)

TESTS REQUIRED:
- Accessibility of table toggle (labeledTapTargetGuideline)
- Reduced motion shows table view by default

DEPENDS ON: FC-P11
