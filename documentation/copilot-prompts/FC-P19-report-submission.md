# FC-P19 — Report submission
Priority: P1 | Screen: Agent report form | Depends on: FC-P03, FC-P04, FC-P17

## Prompt

[FC-P19] Report submission
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Price report submission form for field agents.

VALIDATION:
- min <= avg <= max (cross-field validation)
- Show clear field-level error messages

NUMERIC INPUT:
- Accept Devanagari digits in numeric fields
- Normalise to Latin via FcFormat.parseNumber before submitting

DRAFT AUTOSAVE:
- Autosave form draft to local storage
- Debounced: do not save on every keystroke

SUBMIT:
- Show progress inside the button while submitting
- Disable button during submission (prevent double-submit)

SUCCESS:
- CheckDrawPainter: draws success checkmark over 320ms
- Show report number returned from API

OFFLINE:
- Queue submission locally
- Auto-retry when connectivity returns

TESTS REQUIRED:
- Validation: min <= avg <= max enforced
- Devanagari input normalised correctly via parseNumber
- Draft autosave triggers after debounce
- Success checkmark animation plays
- Offline queue stores submission and retries

DEPENDS ON: FC-P03, FC-P04, FC-P17
