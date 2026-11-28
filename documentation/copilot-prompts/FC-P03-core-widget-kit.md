# FC-P03 — Core widget kit
Priority: P0 | Screen: Whole app | Depends on: FC-P01, FC-P02

## Prompt

[FC-P03] Core widget kit
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Build the shared widget library used across all screens.

WIDGETS TO IMPLEMENT:
- FcCard: white, 1dp border #E3E9E4, radius 14dp, padding 16–20dp
- FcBadge: tones green/amber/red/blue/gray, pill shape, 12sp text
- FcButton: primary/secondary/small variants, min 48dp height
- FcChip: selectable, pill shape
- SectionTitle: H2 text + chevron action button
- QuickAction: tinted icon tile 40dp
- SkeletonBox: opacity pulse 1.2s, static under reduced motion
- EmptyState: icon + message + optional action button
- ErrorState: message + Retry button (48dp tap target)
- OfflineBanner
- FcToast: fade + 8dp slide 200ms, auto-dismiss after 4s
- NotFound page
- Unauthorized page

FCICONS MAPPING (use existing icon set, map these names):
home / market / updates / ai / profile / bell / pin / cloud / arrow / leaf / alert / seed / scheme / search / tasks / submit / history / users / reports / settings / check / clock / camera / menu / close / chevron

TESTS REQUIRED:
- Tap target guideline (all interactive elements >= 48x48 dp)
- Contrast guideline for all badge tones
- Golden tests for badge tones with Marathi text

DEPENDS ON: FC-P01, FC-P02
