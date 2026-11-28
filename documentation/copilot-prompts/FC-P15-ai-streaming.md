# FC-P15 — AI streaming
Priority: P1 | Screen: Farm AI chat (streaming) | Depends on: FC-P14

## Prompt

[FC-P15] AI streaming
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Streaming AI response with thinking indicator and word-by-word reveal.

THINKING INDICATOR:
- AiThinkingIndicator: 3 dots pulsing in a 1.2s loop
- ONLY shown while AI is generating a response
- Stops immediately when done

STREAMING TEXT:
- StreamingText widget: word-by-word fade in, 120ms per newest word
- Reduced motion: show complete text instantly

SLOW NETWORK:
- After 8 seconds without receiving any data: show "नेटवर्क हळू आहे…" (Network is slow) + Cancel button
- Cancel stops the stream

DEVANAGARI RULE:
- Never reveal text character-by-character (breaks Devanagari conjuncts)
- Always reveal whole words

ACCESSIBILITY:
- Announce the full response once when streaming is complete

DATA LAYER:
- FarmAiRepository.stream(prompt) → Stream<String>
- Fake implementation emits canned text chunks

TESTS REQUIRED:
- Thinking indicator loop stops when stream is done
- Streaming chunks appear in order
- 8-second slow network state triggers correctly
- Reduced motion shows complete text immediately

DEPENDS ON: FC-P14
