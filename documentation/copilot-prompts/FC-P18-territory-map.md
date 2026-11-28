# FC-P18 — Territory map
Priority: P2 | Screen: Agent territory | Depends on: FC-P17

## Prompt

[FC-P18] Territory map
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Interactive village territory map for field agents.

MAP:
- CustomPainter drawing village polygons
- Pre-simplified polygon data: <= 500 vertices per village
- Tap on a village → BottomSheet with village reports

ANIMATION:
- One-time fade-in with <= 30ms stagger for up to 12 shapes
- No continuous or looping animations

INTERACTION:
- InteractiveViewer for pan and zoom
- RepaintBoundary around the painter widget

ACCESSIBILITY:
- ExcludeSemantics around the visual map
- Summary Semantics label describing the territory

FALLBACK:
- Hierarchical list view (state → district → taluka → village)
- Always accessible as an alternative to the map

TESTS REQUIRED:
- List fallback is fully accessible (passes labeledTapTargetGuideline)
- Painter does not trigger continuous repaints when idle
- Reduced motion: no entry animation (shapes appear immediately)

DEPENDS ON: FC-P17
