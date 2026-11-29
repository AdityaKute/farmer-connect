# Cross-Platform Delivery Report — Farmer Connect

## 1. Unified Architecture Overview

Farmer Connect runs as a synchronized multi-surface platform across mobile (`mobile/`), web (`src/`), and API (`rust-backend/`), strictly enforcing role boundaries and shared design/motion contracts:

- **Mobile (`mobile/`)**: Flutter (Dart 3, Material 3) for **Farmers only** — zero `ShetSahakari` or `Admin` routes, screens, or providers remain.
- **Web (`src/`)**: React 19 + TypeScript + Vite for **Farmers** (responsive down to `360px`) and **Admins** (lazy-loaded code-split portal whose tables collapse cleanly into cards below `768px`). `ShetSahakari` UI routes and copy are removed.
- **Backend (`rust-backend/`)**: Rust + Axum + SQLx + PostgreSQL serving both surfaces under a unified `{ code, message, fieldErrors? }` error schema and `{ items, page, page_size, total }` pagination contract. Legacy `backend/` (Spring Boot) was left untouched.

## 2. Single Design Token Pipeline (`design/tokens.json`)

Created `design/tokens.json` and `scripts/build-tokens.mjs` (`npm run tokens`), generating:
- [`src/styles/tokens.css`](../src/styles/tokens.css) — CSS custom properties for light + `@media (prefers-color-scheme: dark)`.
- [`src/motion/tokens.ts`](../src/motion/tokens.ts) — Typed motion constants (`fastSec: 0.15`, `standardSec: 0.24`, `emphasisSec: 0.36`, `staggerSec: 0.03`, `staggerMaxItems: 8`, `pageSlidePx: 12`, `reducedFadeSec: 0.08`, `enterEase: 'power3.out'`).
- [`mobile/lib/core/design/tokens.g.dart`](../mobile/lib/core/design/tokens.g.dart) — Generated `AppColorTokens`, `AppTypographyTokens`, `AppSpacingTokens`, `AppRadiusTokens`, `AppElevationTokens`, `AppMotionGenerated`, and `buildGeneratedTheme(...)`.

Contrast fixes from baseline:
- Primary muted foreground raised to `#5B6861` (`5.43:1` ratio on `#F6F7F3`, verified programmatically in `build-tokens.mjs` and `mobile/test/widget_test.dart`).
- Dark mode muted foreground `#A3B4AA` verified >= `4.5:1` on `#0E1713`.
- Type scale aligned to `12 / 16 / 18 / 22 / 28`, 4-point grid spacing, minimum touch targets `48dp` (Flutter) / `44px` (web), and Marathi line height `1.55`.

CI workflow [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) runs `npm run tokens && git diff --exit-code` to guarantee generated tokens never drift out of sync.

## 3. Offline Bundled Fonts (`docs/FONTS.md`)

- **Devanagari**: `Hind` (`400`, `600`, `700`, SIL OFL 1.1)
- **Latin**: `Manrope` (`400`, `600`, `700`, `800`, SIL OFL 1.1)
- **Mobile**: TTF assets bundled in `mobile/assets/fonts/` and declared in `mobile/pubspec.yaml`.
- **Web**: `@fontsource/hind` and `@fontsource/manrope` bundled in `src/main.tsx`; Google Fonts `<link>` / `@import` completely removed (`cdn_fonts=0`).

## 4. Shared Motion & Reduced-Motion Support

- **Web (`src/motion/useGsap.ts`, `src/motion/ReducedMotionContext.tsx`)**: Powered by `@gsap/react` (`useGSAP()`) with `gsap.matchMedia()` + user-controlled Reduced Motion toggle persisted in `localStorage` (`html[data-reduced-motion="true"]`). Animates GPU properties (`autoAlpha`, `y: 12`) with `0.03s` stagger capped at `8` items, finishing <= `400ms`; reduced motion removes transforms and caps fades at `80ms`.
- **Flutter (`mobile/lib/core/motion/` & `mobile/lib/shared/animations/`)**: Custom native Flutter animations (no third-party animation/shimmer packages).
  - `buildFcTabPage` & `buildFcPushPage` (`CustomTransitionPage`) with 12px upward fade-slide + iOS edge swipe-back layer + Android `PopScope` predictive back.
  - `Hero` transitions on Market rate -> detail (`MarketDetailScreen`) and Update -> detail (`UpdateDetailScreen`).
  - `StaggeredReveal` (first load only, <= 400ms total entrance), `CountUpText`, `AnimatedProgressBar`, `AnimatedPositioned` bottom-bar indicator, and custom gradient `SkeletonShimmer` (`TickerMode` + `WidgetsBindingObserver` pause when hidden/paused/reduced).

## 5. Flutter Farmer App Architecture (`mobile/`)

Implemented modular feature architecture (`go_router`, `dio`, `flutter_secure_storage`, `flutter_localizations`, `intl`, `cached_network_image`, `fl_chart`, `material_ui`, `cupertino_ui`):
- Onboarding & Auth: `LanguageSelectScreen` (`farmer-favicon.png` branding, zero leaf icons; Android `mipmap-*/ic_launcher.png` + launch drawables and iOS `AppIcon.appiconset` replaced with custom farmer icons), `LoginScreen` (6-box auto-advancing + backspace-navigable OTP entry + paste + 30s countdown), `RegistrationScreen` (cascading District -> Taluka API directory + crop chips).
- Farmer Features: `DashboardScreen` (calls `/api/weather/current` when `weatherConfigured` is true with honest `not-configured` fallback, quick actions, Hero market & update highlights, Farm AI entry card), `MarketScreen` + `MarketDetailScreen` (`fl_chart` `7d`/`30d` price curve + pagination), `UpdatesScreen` + `UpdateDetailScreen` (debounced search + categories + deep-link detail fetch + bounded `CachedNetworkImage`), `FarmAiScreen` (conversation CRUD with delete confirmation, always-visible agronomy disclaimer, streaming word reveal, `503 AI_NOT_CONFIGURED` state), `PollsScreen` (single vote + animated result bars), `FundraisingScreen` + `CampaignDetailScreen` (detail fetch, `paymentConfigured` banner, Review -> Confirm & Pay flow, official receipt lookup via `/api/contributions/:id/receipt`), `NotificationsScreen` (accessible `"New"` unread badge, `PATCH` read + mark-all-read), `ProfileScreen` (location/crop/acreage/irrigation badges + stateful edit sheet, language switch, in-app Reduced Motion toggle, sign out).
- Router & Error Hygiene: Unknown routes render localized `notFoundTitle`/`notFoundDescription` recovery page; `ApiError` covers all backend codes and hides raw server strings on unknown codes; verified with `20 / 20` Flutter widget/unit tests and `dart analyze lib test` (`No issues found!`).

## 6. React Web App (`src/`)

- **Initial Bundle Size**: `dist/assets/index-CF-g1UEq.js` is `423.12 kB` raw / `134.91 kB` gzipped (`< 250 kB` limit), with `AdminDashboard` (`2.21 kB` gz) and `AdminManagement` (`6.59 kB` gz) loaded via `React.lazy`.
- **Dark Mode, Responsiveness & Security**: `src/index.css` and `login.css` consume `--on-primary` and semantic light/dark CSS tokens (`prefers-color-scheme: dark`); mobile filter/search inputs stay visible at `360px` (`FarmerMarket`, `FarmerUpdates`); `errorMessages.ts` masks unknown error codes with localized fallback; access JWT held only in memory alongside `HttpOnly` refresh cookie and silent `401` refresh.
- **Admin Portal**: Responds cleanly across viewports; `< 768px` table rows fold into vertical card items; `Escape` closes all modals/drawers cleanly; content create/edit supports `urgent` and `published` toggles.

## 7. Rust Backend Alignment (`rust-backend/`)

- Deleted `src/routes/agent.rs`; updated `src/models/user.rs`, `src/auth/middleware.rs`, `src/routes/auth.rs`, `src/routes/farmer.rs`, `src/routes/weather.rs`, `src/routes/payments.rs`, `src/routes/ai.rs`, `src/routes/notifications.rs`, `src/routes/admin.rs`, `src/error.rs`, and `src/config.rs`.
- Added migrations `0002_farmer_features.sql` and `0003_remove_shetsahakari_and_production.sql` defining tables/columns for `market_rates`, `updates`, `polls`, `poll_options`, `poll_votes`, `campaigns`, `contributions`, `ai_conversations`, `ai_messages`, and extended farmer profile columns.
- Verified with `cargo fmt --check`, `cargo check`, `cargo clippy --all-targets -- -D warnings`, and `cargo test` (`2 passed; 0 failed` contract tests).

## 8. Items Incomplete / Blocked by Host Environment

1. **Android Build & Emulator QA**: Requires Android SDK (`ANDROID_HOME`) + JDK on build machine or CI (`ubuntu-latest`).
2. **iOS Simulator & No-Codesign Build**: Requires macOS + Xcode.
3. **External Key-Backed E2E Flows & Lighthouse Audit**: Docker PostgreSQL, Rust backend (`:8080`), and Nginx frontend (`:8081`) run and pass HTTP `200` checks, while third-party API flows (OpenWeatherMap, Farm AI LLM, Razorpay webhooks) require live provider keys and an automated Lighthouse audit was not run.
4. **21st.dev Live Component Registry**: `@21st-dev/cli` requires user authentication (`TWENTYFIRST_TOKEN`), so bespoke local primitives in `src/components/ui.tsx` were used instead.
