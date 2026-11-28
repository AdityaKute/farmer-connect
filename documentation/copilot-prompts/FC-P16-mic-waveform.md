# FC-P16 — Mic + waveform
Priority: P2 | Screen: Farm AI chat (voice) | Depends on: FC-P14

## Prompt

[FC-P16] Mic + waveform
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Voice input with live waveform visualisation for the AI chat screen.

PACKAGE: speech_to_text (BSD-3 licence — confirm before adding)

MICWAVEFORMBUTTON:
- Tap to start recording, tap again to stop
- While listening: waveform of 24 bars driven by sound level, updated ~20 times/second via WaveformPainter (CustomPainter)
- Timer display showing elapsed recording time
- Maximum recording duration: 60 seconds (auto-stop)

OUTPUT:
- Recognised text appears in the composer text field
- Text is NOT auto-sent — user must tap Send

MARATHI:
- Check for mr_IN locale availability at runtime
- If unavailable, show a notice to the user

REDUCED MOTION:
- Static level bar + timer only (no animated waveform)

WAVEFORM ACCESSIBILITY:
- Waveform excluded from semantics tree (ExcludeSemantics)

STATES:
- Permission needed: show bottom sheet explaining why
- Permission denied: show "Open settings" link
- Error: inline error message
- No speech detected: inline notice

TESTS REQUIRED:
- Permission needed state renders correctly
- Permission denied state renders correctly
- Timer cancels on stop
- Reduced motion shows static bar
- Semantics: waveform is excluded, timer is announced

DEPENDS ON: FC-P14
