# FC-P22 — Poll results
Priority: P1 | Screen: Poll results | Depends on: FC-P02, FC-P21

## Prompt

[FC-P22] Poll results
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Animated poll results with live refresh.

ANIMATIONS:
- ResultBar rows fill from 0% to final percentage over 600ms with 60ms stagger per row
- CountUp for percentages
- FlipLayout reorder when rankings change: 200–320ms

REDUCED MOTION:
- Show final values immediately (no fill animation, no reorder animation)

LIVE REFRESH:
- Refresh results every 30 seconds
- ONLY while: (a) screen is visible, AND (b) poll is still open
- Cancel timer when screen leaves view

LEADER INDICATOR:
- Label the leading option with "आघाडीवर" (In the lead) as TEXT
- Never use colour alone to indicate the leader

REORDER ACCESSIBILITY:
- Announce "क्रम बदलला" (Order changed) once when rankings change
- Do NOT announce on every refresh

TESTS REQUIRED:
- ResultBar fill ends at correct percentage value
- Reorder animation triggers when rankings change
- Tie-breaking order is stable and consistent
- Timer is cancelled when screen is not visible
- Reduced motion: final values shown immediately

DEPENDS ON: FC-P02, FC-P21
