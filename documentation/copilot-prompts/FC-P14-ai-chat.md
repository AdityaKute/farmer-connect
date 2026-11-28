# FC-P14 — AI chat
Priority: P1 | Screen: Farm AI chat | Depends on: FC-P02, FC-P03, FC-P04

## Prompt

[FC-P14] AI chat
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Conversational AI chat interface for farm queries.

BUBBLE ANIMATIONS:
- User bubble: slides in from the right, 8dp + fade, 200ms
- Assistant bubble: slides in from the left, 8dp + fade, 200ms

SUGGESTION CHIPS:
- Fade out on first message send (never shown again in that session)

COMPOSER:
- Mic ↔ Send icon: AnimatedSwitcher, 120ms
- Auto-scroll only if user is already near the bottom of the list

CONTEXT STRIP:
- Always visible above the composer

ACCESSIBILITY:
- Each bubble labelled with speaker: "तुम्ही:" (You) or "सहाय्यक:" (Assistant)

TESTS REQUIRED:
- Bubble slides from correct side (user=right, assistant=left)
- Suggestions hide after first send
- Composer state (mic vs send based on text input)
- Offline state shown correctly

DEPENDS ON: FC-P02, FC-P03, FC-P04
