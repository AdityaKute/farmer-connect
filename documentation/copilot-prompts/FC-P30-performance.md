# FC-P30 — Performance
Priority: P1 | Screen: Whole app | Depends on: FC-P10..FC-P28

## Prompt

[FC-P30] Performance
Read documentation/FARMER_CONNECT_UI_UX_ANIMATION_COPILOT_GUIDE.md and follow .github/copilot-instructions.md.

GOAL: Performance profiling and optimisation across the full app.

TARGET DEVICE: Low-end Android phone with <= 3 GB RAM, profile mode.

TARGET: < 5% janky frames across all scenarios.

SCENARIOS TO PROFILE:
1. Cold start → farmer dashboard
2. Scroll through Agricultural Updates list
3. Open Market Prices screen
4. Send a chat message and receive a streamed response
5. Open Notifications list

OUTPUT:
- Write PERFORMANCE_REPORT.md in documentation/
- Include before and after measurements for each scenario

ANIMATION CONTROLLER AUDIT (every screen):
- Each AnimationController created only once (not on every build)
- Every controller disposed in dispose()
- Controllers are stopped when screen is hidden or paused

TESTS REQUIRED:
- IntegrationTestWidgetsFlutterBinding with traceAction/watchPerformance for each scenario
- Unit test: MotionPrefs reaches 'minimal' tier when injected jank is simulated

DEPENDS ON: FC-P10 through FC-P28
