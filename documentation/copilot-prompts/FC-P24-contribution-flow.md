# FC-P24 — Contribution flow
Priority: P2 | Screen: Contribution / Payment | Depends on: FC-P23

## Prompt

[FC-P24] Contribution flow
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Campaign contribution (payment intent) flow.

AMOUNT SELECTION:
- Preset amount chips (e.g. ₹100, ₹500, ₹1000)
- Custom amount text field

REVIEW STEP:
- Show summary before confirming

DATA LAYER:
- ContributionRepository.createIntent interface
- Fake implementation with configurable outcomes: success / failure / pending

PAYMENT BUTTON:
- Disable during processing (double-tap protection)
- Show spinner/progress inside button

PENDING STATE:
- Poll for status with exponential backoff
- Show pending UI while waiting

SUCCESS:
- Campaign progress bar grows from old value to new value
- CheckDrawPainter draws success checkmark over 320ms

IMPORTANT — PR DESCRIPTION MUST STATE:
Payment compliance, refunds, receipts, and tax are NOT handled by this Flutter code. This is a UI/intent layer only.

TESTS REQUIRED:
- Idempotency: double-tap does not create two intents
- Each outcome (success / failure / pending) renders correctly
- Polling backoff intervals are correct
- Progress bar updates on success
- Reduced motion: no grow animation (final values shown)

DEPENDS ON: FC-P23
