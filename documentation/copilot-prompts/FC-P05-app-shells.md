# FC-P05 — App shells
Priority: P0 | Screen: Navigation shells | Depends on: FC-P02, FC-P03, FC-P04

## Prompt

[FC-P05] App shells
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Implement the three role-based navigation shells.

FARMER SHELL — 5 bottom tabs:
1. मुख्यपृष्ठ (Home)
2. बाजार (Market)
3. अपडेट्स (Updates)
4. कृषी AI (Farm AI)
5. प्रोफाइल (Profile)

AGENT SHELL — 5 bottom tabs:
1. मुख्यपृष्ठ (Home)
2. कामे (Tasks)
3. अहवाल नोंदवा (Report)
4. इतिहास (History)
5. प्रोफाइल (Profile)

ADMIN SHELL:
- Drawer on phone screens
- NavigationRail on screens >= 600dp
- 7 navigation items

ROUTE TRANSITIONS:
- Push: fade + 12dp upward slide, 200ms
- Pop: fade only, 120ms
- Tab switch: cross-fade 200ms, using IndexedStack to preserve state

ROLE GUARD: Redirect to correct shell based on user role.

ANDROID BACK BEHAVIOUR (PopScope):
- If tab != Home → navigate to Home tab
- If on Home → show exit confirmation or exit app

TOP BAR:
- Language toggle button
- Bell icon with badge placeholder
- Avatar showing user initials

TESTS REQUIRED:
- Tab labels in both Marathi and English
- Scroll state preservation when switching tabs (IndexedStack)
- Role-based redirect
- Reduced motion: zero duration transitions
- Golden test: bottom bar with Marathi labels at text scale 1.5

DEPENDS ON: FC-P02, FC-P03, FC-P04
