# FC-P31 — Hero transition
Priority: P3 | Screen: Updates → Detail | Depends on: FC-P13

## Prompt

[FC-P31] Hero transition
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Hero transition from Updates card to Update detail screen.

HERO SCOPE:
- Apply Hero to: category badge + title text only
- Do NOT Hero the entire card (causes layout issues)

FLIGHT DURATION: <= 300ms

REDUCED MOTION:
- Use a plain route push (no Hero widget) when reduced motion is enabled

LONG TITLE SAFETY:
- Wrap the Hero content in a Material widget inside flightShuttleBuilder
- This prevents overflow during flight when Marathi titles are long

TESTS REQUIRED:
- Forward transition: Hero tags match, flight completes
- Back transition: Hero returns correctly
- Reduced motion: plain route is used instead (no Hero tag in tree)

DEPENDS ON: FC-P13
