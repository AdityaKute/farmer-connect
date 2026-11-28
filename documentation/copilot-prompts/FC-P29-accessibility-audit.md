# FC-P29 — Accessibility audit
Priority: P0 | Screen: All screens | Depends on: FC-P01..FC-P28

## Prompt

[FC-P29] Accessibility audit
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Systematic accessibility check of every screen. Run after each development phase AND at the end.

GUIDELINES TO CHECK (every screen):
- androidTapTargetGuideline
- iOSTapTargetGuideline
- labeledTapTargetGuideline
- textContrastGuideline

OVERFLOW CHECK:
- No text or layout overflow at text scale 2.0 on a 360dp-wide device

REDUCED MOTION CHECK:
- No content is hidden or missing when disableAnimations = true

OUTPUT:
- Write ACCESSIBILITY_REPORT.md in documentation/

TASTE SKILL CHECKS (verify these specific patterns):
- tiny-text: no text smaller than 12sp
- kpi-size: KPI numbers are large enough
- numeric-align: numbers right-aligned in columns
- rainbow-chart: charts never rely on colour alone
- colour-sprawl: no more than 5 semantic colours per screen
- sidebar-phone: no sidebar layout on phone screens
- placeholder-data: no placeholder/sample data in production builds
- still-page: every screen has accessible content when animations are disabled
- reduced-hidden: no content hidden only under reduced motion

TESTS REQUIRED:
- Parameterised guideline tests for every screen
- Overflow tests at text scale 2.0 for every screen
- Reduced-motion sweep: check all screens with disableAnimations=true

DEPENDS ON: FC-P01 through FC-P28
