# FC-P10 — Farmer dashboard
Priority: P1 | Screen: Farmer home | Depends on: FC-P02, FC-P03, FC-P04, FC-P05

## Prompt

[FC-P10] Farmer dashboard
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Farmer home screen with animated entry and all data states.

ANIMATION — one MotionTimeline with this sequence:
1. Greeting text: 0ms
2. Weather card: +60ms
3. Quick actions grid: StaggeredReveal (columns: 2, staggerStep: 40ms)

Content below the first viewport: appear instantly (no animation).

NO sky or rain looping animations.

INTERACTIONS:
- PressableScale on all quick action tiles

PRICE DISPLAY:
- Price change shown via text + arrow icon
- Never use colour alone to indicate change direction

WEATHER CARD:
- Show last-updated age calculated from DateTime

ALL 4 STATES for each section:
1. Skeleton: loading placeholder
2. Empty: empty state widget
3. Error: card-level retry + last good data shown if available
4. Offline: offline banner

TESTS REQUIRED:
- Fake repository in loaded / empty / error / offline states
- Golden test at 360dp width in Marathi and English
- Reduced motion: all durations zero
- Weather card semantics correct

DEPENDS ON: FC-P02, FC-P03, FC-P04, FC-P05
