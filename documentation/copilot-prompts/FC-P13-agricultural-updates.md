# FC-P13 — Agricultural updates
Priority: P1 | Screen: Updates feed | Depends on: FC-P02, FC-P03, FC-P04

## Prompt

[FC-P13] Agricultural updates
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Updates/news feed screen with filter chips and animated card entry.

ANIMATIONS:
- First 4 cards: StaggeredReveal with 40ms step
- Filter chip change: AnimatedSwitcher or FlipLayout

CARDS:
- Whole card is the tap target (not just a button inside it)
- Urgent cards must announce "तातडीची सूचना" (urgent notice) first in semantics

TESTS REQUIRED:
- Chip semantics (selected state announced)
- StaggeredReveal fires for first 4 cards
- FlipLayout triggers on filter change
- Reduced motion: no entry animations

DEPENDS ON: FC-P02, FC-P03, FC-P04
