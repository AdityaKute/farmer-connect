# FC-P01 — Design tokens
Priority: P0 | Screen: Whole app | Depends on: FC-P00

## Prompt

[FC-P01] Design tokens
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Establish the complete design token system for Farmer Connect Flutter.

COLORS:
- green900: #15452E
- green800: #1E5E3A
- primary: #277D49
- green100: #DFF2E6
- green50: #EFF8F2
- earth: #7A5A34
- ink: #17231D
- muted: #5F6C65 (fixed from #68756E)
- line: #DDE5DF
- background: #F6F7F3
- surface: #FFFFFF
- amberText: #8A5A0F
- danger: #C84C42
- info: #3E74A5
- adminShell: #172720

TYPOGRAPHY:
- h1: 24sp / weight 700
- h2: 18sp / weight 700
- body: 16sp
- secondary: 14sp
- caption: 12sp minimum
- Marathi line-height >= 1.5

SPACING: 4-dp grid

RADIUS:
- sm: 8dp
- md: 12dp
- lg: 16dp
- pill: 999dp

CARD: surface colour, 1dp border #E3E9E4, radius 14dp

THEME: Light theme only.

TESTS REQUIRED:
- Contrast ratios WCAG AA for all colour combinations
- Golden tests with Marathi text to verify line-height

DEPENDS ON: FC-P00
