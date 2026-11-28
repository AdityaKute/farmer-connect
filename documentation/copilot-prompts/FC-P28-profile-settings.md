# FC-P28 — Profile + settings
Priority: P1 | Screen: Profile / Settings | Depends on: FC-P02, FC-P03, FC-P04

## Prompt

[FC-P28] Profile + settings
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: User profile view and settings panel.

EDIT PROFILE:
- EditProfileSheet: slides and fades in over 200ms
- Editable fields: name, language preference
- Masked mobile display preserved (e.g. '+91 98••• ••210')

SETTINGS SWITCHES:
- Each switch animates in 120ms

REDUCE ANIMATIONS SWITCH:
- When toggled ON: call MotionPrefs.setUserReduce(true) immediately (no restart required)
- Persist the preference to local storage
- Effect visible immediately in the current session

LANGUAGE SWITCH:
- Persist selected locale to local storage
- Apply immediately without app restart

LOGOUT:
- Require confirmation dialog before logging out

BUG FIX (ShetSahakari bug):
- Always show the signed-in user's data
- NEVER show sample farmer data for an agent/admin user

TESTS REQUIRED:
- Toggling reduce-motion switch makes animated widget stop animating (probe with WidgetTester)
- Language switch persists across hot restart
- Edit profile validation
- Persisted toggles survive restart

DEPENDS ON: FC-P02, FC-P03, FC-P04
