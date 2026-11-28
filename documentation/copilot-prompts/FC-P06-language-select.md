# FC-P06 — Language select
Priority: P0 | Screen: Language selection | Depends on: FC-P03, FC-P04, FC-P05

## Prompt

[FC-P06] Language select
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: First-launch language selection screen (shown only once).

GATING: Show only on first launch, gated by a storage flag. Never show again after selection.

ANIMATIONS:
- Logo + heading fade in: 200ms
- Two language cards appear via StaggeredReveal with 40ms step between them
- Card selection: border animates in 120ms, check icon scales in 120ms
- Exit/continue: fade out 120ms

PRE-SELECTION: Pre-select the device locale if it matches Marathi or English.

SEMANTICS: Cards in a mutually exclusive group (inMutuallyExclusiveGroup: true).

LAYOUT:
- Phone: cards stacked vertically
- >= 600dp: cards side by side, max width 560dp

DEPENDS ON: FC-P03, FC-P04, FC-P05
