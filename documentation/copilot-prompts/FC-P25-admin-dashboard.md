# FC-P25 — Admin dashboard
Priority: P1 | Screen: Admin home | Depends on: FC-P03, FC-P11, FC-P17

## Prompt

[FC-P25] Admin dashboard
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Admin dashboard with KPIs, activity chart, donut chart, and verification queue.

ANIMATIONS:
- KpiCard numbers: CountUp over 600ms
- Activity bar chart: BarChartPainter grows bars over 320ms
- Donut chart: DonutPainter sweeps arcs from 0 over 600ms

REUSE: Use the same BarChartPainter from FC-P11 (do not duplicate).

LAYOUT:
- Phone: single column
- >= 600dp: NavigationRail + 2-column content area

QUEUE:
- Verification queue rows visible on dashboard
- Tapping a row opens FC-P26 verification detail

DONUT CHART ACCESSIBILITY:
- List all donut categories as text beside the chart
- Never rely on colour alone

TESTS REQUIRED:
- Donut arc angles sum to exactly 360 degrees
- Bar heights proportional to data values
- All loading/empty/error/offline states
- Phone layout golden
- Tablet layout golden

DEPENDS ON: FC-P03, FC-P11, FC-P17
