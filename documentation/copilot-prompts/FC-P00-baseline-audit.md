# FC-P00 — Baseline audit of the Flutter project (read-only)
Priority: P0 | Screen: Whole app | Depends on: none

## Prompt

[FC-P00] Baseline audit of the Flutter project (read-only)
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md (the sections named below) and follow .github/copilot-instructions.md.

GOAL: Establish what Flutter code exists, so every later prompt reuses it instead of duplicating it. Produce documentation only.
SCREEN / FEATURE: Whole app
REFERENCE: None (internal). Taste Skill rule reused: inventory before building.
IMPLEMENTATION REFERENCE: Guide Sections 1, 2 and 8.1.
INSPECT FIRST (read, do not change yet): Look for pubspec.yaml, lib/, android/, ios/, analysis_options.yaml, test/, integration_test/ (expected under mobile/; locate it). Read the React reference screens listed in guide Section 2.1, API_DOCUMENTATION.md, frontend.md and REFACTOR_PROGRESS.md.
CREATE OR MODIFY: CREATE documentation/FLUTTER_BASELINE.md only. Do not modify any other file.
DEPENDENCIES: None.
ANIMATION BEHAVIOUR: None.
INTERACTION: None.
MARATHI AND ENGLISH: Record whether Marathi/English localisation already exists (ARB files, gen-l10n config) and where the strings live.
ANDROID AND iOS: Android and iOS. No platform-specific code unless stated. Verify on a 360 dp-wide phone and at text scale 2.0.
ACCESSIBILITY AND REDUCED MOTION: Every interactive element >= 48x48 dp. Semantics labels in the active language. Record whether any Semantics usage already exists.
PERFORMANCE: Dispose every controller. RepaintBoundary around painters/moving blocks. No BackdropFilter, ShaderMask or saveLayer-heavy effects in lists. No new animation packages.
ACCEPTANCE CRITERIA:
- IF NO FLUTTER PROJECT EXISTS: stop, write nothing except a short note in documentation/FLUTTER_BASELINE.md saying so, and tell the user. Do NOT scaffold a project.
- FLUTTER_BASELINE.md lists: Flutter and Dart SDK versions, project path, state management, routing, HTTP client, local storage, l10n setup, fonts, theme, existing shared widgets, current dependencies with versions.
- A table of the 22 screens in guide Section 2.1 with status: exists / partial / missing, and the Dart file for each that exists.
- A list of conflicts between the existing Flutter code and the guide (for example a different folder layout) with a recommendation to adapt the prompts' file paths.
TESTS REQUIRED: Run flutter analyze and flutter test and record the results in the baseline file. Do not fix failures in this task.
DEPENDS ON: none
DO NOT: Do not change code, pubspec or configuration. Do not create a Flutter project.
