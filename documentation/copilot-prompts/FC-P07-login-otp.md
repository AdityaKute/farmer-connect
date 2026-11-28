# FC-P07 — Login + OTP
Priority: P0 | Screen: Login / OTP | Depends on: FC-P02, FC-P03, FC-P04, FC-P05, FC-P06

## Prompt

[FC-P07] Login + OTP
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Implement mobile number login with OTP verification.

PRESERVE THESE RULES:
- Mobile regex: ^[6-9]\d{9}$
- 6 OTP digits required
- 30-second resend countdown
- Masked display: '+91 98••• ••210'
- Role-based redirect after successful login

OTP FIELD:
- 6 visible boxes, backed by one hidden TextField
- autofillHints: oneTimeCode
- Auto-submit when 6 digits entered
- Paste fills all 6 boxes at once
- Backspace moves focus to previous box

ANIMATIONS:
- Step transition (phone → OTP): cross-fade + 12dp slide, 200ms
- Wrong OTP shake: 3 cycles ± 6dp horizontal, 240ms total
  - Reduced motion: show red border only (no shake)
- Button shows spinner during API call

COUNTDOWN ACCESSIBILITY:
- Announce countdown only at start and when it reaches 0
- Do NOT announce every second

TESTS REQUIRED:
- Phone number validation (valid and invalid inputs)
- OTP auto-submit at 6 digits
- Paste fills all boxes
- Fake clock test for resend countdown
- Shake animation absent when disableAnimations is true
- Role-based redirect (farmer / agent / admin)

DEPENDS ON: FC-P02, FC-P03, FC-P04, FC-P05, FC-P06
