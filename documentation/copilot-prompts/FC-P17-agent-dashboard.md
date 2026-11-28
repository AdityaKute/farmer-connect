# FC-P17 — ShetSahakari dashboard + tasks + history
Priority: P1 | Screen: Agent dashboard | Depends on: FC-P02, FC-P03, FC-P04, FC-P05

## Prompt

[FC-P17] ShetSahakari dashboard + tasks + history
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Field agent (ShetSahakari) dashboard with stats, task list, and history.

ANIMATIONS:
- Stat numbers: CountUp over 600ms
- Activity ring/donut: sweeps from 0 over 600ms
- Task list rows: StaggeredReveal with 40ms step

TASK LIST:
- TaskRow widget
- EmptyState: "सर्व काही अद्ययावत आहे" (All up to date)

LAYOUT:
- Phone: list rows for tasks
- >= 600dp: table layout for tasks

HISTORY:
- Paginated list of past submissions

TESTS REQUIRED:
- Stat CountUp ends at correct value
- Ring/donut painter geometry correct
- StaggeredReveal fires in correct order
- Phone shows list, tablet shows table (golden tests for both)

DEPENDS ON: FC-P02, FC-P03, FC-P04, FC-P05
