# FC-P09 — ShetSahakari registration + pending
Priority: P1 | Screen: Agent registration / Pending | Depends on: FC-P08, FC-P20

## Prompt

[FC-P09] ShetSahakari registration + pending
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Registration flow for ShetSahakari (field agents) and the post-registration pending verification screen.

REGISTRATION FIELDS:
- Full name
- Mobile number
- District and taluka
- Optional photo upload

PENDING VERIFICATION SCREEN:
- 3-step timeline: Submitted → Under Review → Approved
- Current step highlighted
- NO looping animations on the timeline

STATUS HANDLING:
- ACTIVE: draw check via CheckDrawPainter (320ms) then navigate to agent dashboard
- SUSPENDED: show clear suspension message with reason
- PENDING: show timeline, offer pull-to-refresh

DATA LAYER:
- AgentRegistrationRepository interface
- Fake implementation with configurable status: PENDING / ACTIVE / SUSPENDED

TESTS REQUIRED:
- All 3 status states render correctly
- Pull-to-refresh triggers re-check
- On resume, re-check status automatically
- Navigation fires on ACTIVE status

DEPENDS ON: FC-P08, FC-P20
