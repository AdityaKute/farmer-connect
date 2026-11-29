# QA Checklist & Verification Log — Farmer Connect

## Automated Checks Executed & Passing

| Surface | Command | Outcome | Observed Notes |
|---|---|---|---|
| **Design Tokens** | `npm run tokens` + `git diff --exit-code` | PASS | Generated `src/styles/tokens.css`, `src/motion/tokens.ts`, `mobile/lib/core/design/tokens.g.dart`; light muted contrast `5.43:1` and dark muted contrast >= `4.5:1`. |
| **React Typecheck** | `npm run typecheck` (`tsc --noEmit`) | PASS | Zero TypeScript errors across `src/` and `vite.config.ts`. |
| **React Production Build** | `npm run build` (`vite build`) | PASS (`17.12s` in Docker) | Initial bundle `dist/assets/index-CF-g1UEq.js` = `423.12 kB` (`134.91 kB` gz, `< 250 kB` target); lazy `AdminDashboard` (`2.21 kB` gz) and `AdminManagement` (`6.59 kB` gz); `index-D_EfgnRV.css` (`90.21 kB` / `27.61 kB` gz); local bundled Hind & Manrope fonts. |
| **Rust API Quality & Tests** | `cargo fmt --check`, `cargo check`, `cargo clippy --all-targets -- -D warnings`, `cargo test` (`rust-backend/`) | PASS | Zero warnings/lints; `contract_tests.rs` `2 passed; 0 failed`. |
| **Flutter Localization & Static Analysis** | `flutter gen-l10n` + `dart analyze lib test` (`mobile/`) | PASS | `No issues found!` across `lib/` and `test/`. |
| **Flutter Widget & Unit Tests** | `flutter test --no-pub` (`mobile/`) | PASS (`20 / 20`, `7s`) | All 20 tests pass: light & dark muted contrast >= `4.5:1`, motion tokens, `AnimatedProgressBar` clamp, `SkeletonShimmer` pause, `LanguageSelectScreen` (`360dp` + `2.0x`), `LoginScreen` 6-box OTP entry, `DashboardScreen` unconfigured & live `/api/weather/current` + Farm AI entry card, `PollsScreen`, `ProfileScreen` (reduced motion + irrigation edit), `FarmerConnectApp` & deep-link router guards, `ApiError` safe fallback, `FarmAiScreen` disclaimer + delete confirmation, `CampaignDetailScreen` unconfigured payment & review step, `NotificationsScreen` accessible unread badge. |
| **Docker Compose Stack & Live HTTP** | `docker compose up -d --build frontend` + `Invoke-WebRequest` | PASS | `postgres` (`:5432`, healthy), `backend` (`:8080`, healthy), `frontend` (`:8081`, running); HTTP `200` on `http://localhost:8080/health`, `http://localhost:8081/`, `http://localhost:8081/Farmer-favicon.ico`, and `http://localhost:8081/health`. |
| **Static Policy Audit** | `Select-String` source audit | PASS | `SHETSAHAKARI=0`, `BANNED=0` (`fonts.googleapis`, `fonts.gstatic`, `google_fonts`, `shimmer`), `LEAF=0` in `src/`. |

## Manual / Environment-Blocked Verification Items

The following items could not be executed in this Windows 11 environment and must run in CI (`ubuntu-latest` / `macos-latest`) or target hardware:

1. **Android Debug / Release APK Build & Emulator Run**: Blocked — `flutter doctor` reported Android SDK toolchain missing (`ANDROID_HOME` not found; `adb` unavailable). Release signing instructions are documented in `mobile/android/RELEASE_SIGNING.md`.
2. **iOS Simulator & No-Codesign IPA Build (`flutter build ios --no-codesign`)**: Blocked — requires macOS with Xcode.
3. **External Key-Backed Flows & Lighthouse Audit**: Docker PostgreSQL + Rust API + Nginx frontend run locally and pass HTTP health checks, while third-party key-backed features (OpenWeatherMap forecast, Farm AI LLM replies, Razorpay contribution webhooks) were verified against unconfigured/mock paths only, and automated Chrome Lighthouse accessibility/performance audits were not run.
4. **`@21st-dev/cli` Registry Imports**: Not signed in (`TWENTYFIRST_TOKEN` unset); native in-repo MIT components were used instead (`docs/COMPONENT_LICENCES.md`).
