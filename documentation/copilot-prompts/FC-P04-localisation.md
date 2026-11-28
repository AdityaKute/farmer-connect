# FC-P04 — Localisation
Priority: P0 | Screen: Whole app | Depends on: FC-P00, FC-P01

## Prompt

[FC-P04] Localisation
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Set up full Marathi/English localisation and the FcFormat utility API.

SETUP:
- Use gen-l10n code generation
- Create app_mr.arb (Marathi strings)
- Create app_en.arb (English strings)

FCFORMAT API — implement all of the following:
- currency(num) → '₹4,860' with Indian grouping e.g. '₹1,25,000'
- number(num)
- percent(num, showSign)
- date(DateTime)
- relative(DateTime) → '२० मि. पूर्वी' in Marathi
- toDevanagariDigits(String)
- parseNumber(String) accepting both Latin AND Devanagari digits

DEFAULT MIX:
- Latin numerals for prices
- Devanagari digits for dates and counts

LOCALE PERSISTENCE: Persist selected locale to local storage.

TESTS REQUIRED:
- currency(4860) == '₹4,860'
- currency(125000) == '₹1,25,000'
- parseNumber('४,६२०') == 4620

DEPENDS ON: FC-P00, FC-P01
