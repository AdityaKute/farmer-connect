# FC-P26 — Admin verification
Priority: P1 | Screen: Admin verification queue | Depends on: FC-P03, FC-P05, FC-P20

## Prompt

[FC-P26] Admin verification
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Admin verification queue and review detail for agent applications and field reports.

VERIFICATION QUEUE:
- Filter tabs: Pending / Verified / Flagged / All

REVIEW DETAIL SCREEN:
- Submitter info
- Location
- Submitted values
- Zoomable photo (InteractiveViewer)
- Status history timeline

APPROVE ACTION:
- Confirmation dialog before action
- Wait for server response
- On success: row collapses out of list via AnimatedList (200ms; instant under reduced motion)
- NO optimistic update (wait for server)
- NO Undo

REJECT ACTION:
- Required reason bottom sheet (cannot reject without a reason)

CONFLICT HANDLING:
- If record already handled by another admin: show message + refresh list

API ENDPOINTS:
- POST /api/admin/agents/{id}/approve
- PUT /api/admin/agents/{id}/territory
- POST /api/admin/reports/{id}/approve
- POST /api/admin/reports/{id}/reject

ACCESSIBILITY:
- No swipe-only actions (must have button alternative)
- After row removal, return focus to next row or queue header

TESTS REQUIRED:
- Approve flow: dialog → wait → row removed
- Reject with reason: bottom sheet required, reason submitted
- Conflict: "already handled" message shown + list refreshed
- Server failure: error shown, row NOT removed
- AnimatedList removal
- Focus returns correctly after removal
- Reduced motion: row removed instantly

DEPENDS ON: FC-P03, FC-P05, FC-P20
