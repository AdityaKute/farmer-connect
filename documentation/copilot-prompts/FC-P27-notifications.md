# FC-P27 — Notifications
Priority: P1 | Screen: Notifications | Depends on: FC-P03, FC-P05

## Prompt

[FC-P27] Notifications
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Full-screen notifications list replacing the web dropdown.

GROUPING:
- Group notifications by: आज (Today) / काल (Yesterday) / जुने (Older)

BADGE:
- Badge count pops: scale 0.8 → 1.0 over 120ms when count increases
- Badge announces: "३ न वाचलेल्या सूचना" (3 unread notifications)

ENTRY ANIMATION:
- First 8 rows: StaggeredReveal with 40ms step

MARK ALL READ:
- Fades out all highlighted (unread) rows over 200ms

READ STATE:
- Mark-as-read is NOT in the API (no endpoint)
- Track read state in local/in-memory state only
- Add a clear comment in code explaining this

PULL-TO-REFRESH: Supported.

TESTS REQUIRED:
- Badge animation absent under reduced motion
- Grouping: today / yesterday / older correct
- Empty state renders
- Error state renders
- Local read state persists within session

DEPENDS ON: FC-P03, FC-P05
