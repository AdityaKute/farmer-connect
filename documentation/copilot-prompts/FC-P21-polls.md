# FC-P21 — Polls
Priority: P1 | Screen: Polls | Depends on: FC-P03, FC-P04, FC-P05

## Prompt

[FC-P21] Polls
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Poll creation and voting for farmers and agents.

POLL CREATE SCREEN:
- Question field: max 140 characters with live character counter
- Options: 2 to 6 options
  - AnimatedList for add/remove with 200ms animation
- End date picker
- Preview step before publishing
- Publish action

POLL CARD — VOTING:
- Tap option to vote
- Submit vote to server
- After submitting: show results (see FC-P22)
- One vote only, cannot change after submitting
- Closed poll: show results only, no vote option

DATA LAYER:
- PollRepository interface
- Fake implementation for testing

TESTS REQUIRED:
- Validation: question required, 2–6 options required, end date required
- AnimatedList: adding option animates in, removing animates out
- Vote flow: select → submit → results shown
- Closed poll: no voting UI shown
- Offline: show message that voting requires connectivity
- Semantics: options are a radio group (inMutuallyExclusiveGroup)

DEPENDS ON: FC-P03, FC-P04, FC-P05
