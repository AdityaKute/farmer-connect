# FC-P23 — Fundraising campaigns
Priority: P2 | Screen: Campaigns | Depends on: FC-P02, FC-P03, FC-P04

## Prompt

[FC-P23] Fundraising campaigns
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Fundraising campaign listing and detail screen.

CAMPAIGN CARD:
- LinearProgressFill: progress bar fills from 0 to actual value over 600ms on first appear
- Display: amount raised, goal amount, contributor count

FILTER CHIPS: सर्व (All) / जवळचे (Nearby) / माझे (Mine)

CAMPAIGN DETAIL:
- Story/description
- Campaign updates/news
- Contributor COUNT only — no personal data, no names, no photos of contributors
- Verification badge if campaign is verified

DATA LAYER:
- CampaignRepository interface
- Fake implementation for testing

RULES:
- Progress bar must never visually exceed 100% even if over-funded
- Over-funded campaigns: show a text note (e.g. "लक्ष्य पूर्ण झाले")
- Money amounts: use FcFormat.currency with Indian grouping (₹1,25,000)

TESTS REQUIRED:
- Progress clamped to 100% visually (test with 150% funded campaign)
- Currency formatted correctly with Indian grouping
- Semantics: progress value announced as percentage
- All loading/empty/error/offline states

DEPENDS ON: FC-P02, FC-P03, FC-P04
