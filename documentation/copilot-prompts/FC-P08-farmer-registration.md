# FC-P08 — Farmer registration
Priority: P1 | Screen: Farmer registration | Depends on: FC-P03, FC-P04, FC-P07

## Prompt

[FC-P08] Farmer registration
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: 3-step registration flow for new farmers.

STEPS:
1. Personal info: name, language preference
2. Location: state → district → taluka → village (cascading dropdowns via GET /api/locations, presented as bottom sheets with search)
3. Farm details: crops, land area, irrigation type

DATA LAYER:
- FarmerRegistrationRepository interface
- Fake/mock implementation for testing

LOCATION LISTS:
- Show skeleton while loading
- Show retry on error

ANIMATIONS:
- CheckDrawPainter: draws success checkmark over 320ms on completion

TESTS REQUIRED:
- Form validation on each step
- Back/Next navigation retains entered data
- Skeleton shown during loading
- Error state shown with retry
- Reduced motion: no transition animations
- Step header semantics correct

DEPENDS ON: FC-P03, FC-P04, FC-P07
