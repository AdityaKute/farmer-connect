# Farmer Connect — Gap Closure Report

- **Branch**: `session/gap-closure` (`origin/session/gap-closure`)
- **Latest Code Commit before Report**: `79376a5` (`phase G: document react parity`)
- **Commit History**: `cf288d1` (baseline) → `6749443` (Phase A) → `e123237` (Phase B) → `6636a2e` (Phase C) → `57c5fec` (Phase D) → `16d23ce` (Phase E) → `76172c9` (Phase F) → `79376a5` (Phase G)

## 1. Delivered Items & Evidence

| Phase | Item | Status | Files Changed / Proof Command | Observed Output Summary |
|---|---|---|---|---|
| **A1–A2** | ShetSahakari backend & role removal | **Done** | Removed `agent.rs`, `/api/admin/agents/*`, `SHETSAHAKARI` enum/arms; `rust-backend/migrations/0003_*`, `0005_*` set `SUSPENDED` + `'role removed'` (reports kept).<br>`Get-ChildItem -Recurse rust-backend\src,mobile\lib,src -File \| Select-String -Pattern 'shetsahakari'` | `0` matches returned. |
| **A3** | PostgreSQL mojibake repair & UTF-8 JSON | **Done** | `rust-backend/migrations/0005_mojibake_and_schema_gap_closure.sql`, `rust-backend/src/lib.rs` (`ensure_utf8_json`), `rust-backend/tests/contract_tests.rs`.<br>`docker exec farmerconnect-postgres-1 psql -U farmer -d farmer_connect -t -A -c "SELECT count(*) FROM (... WHERE ~ '(Ã\|à¤\|à¥\|Â)') t;"` | `0` remaining mojibake rows; pass-2 idempotency re-run updated `0` rows; `cargo test` runs `json_responses_include_utf8_charset_header` & `marathi_name_and_onboarding_round_trip_through_api_when_db_available` (`4 passed`). |
| **A4–A5** | Support, onboarding, `land_acres NUMERIC(5,1)`, bilingual names, API docs | **Done** | `0004_*`, `0005_*`, `rust-backend/src/routes/{auth,farmer,support,admin}.rs`, `rust-backend/src/models/user.rs`, `API_DOCUMENTATION.md`. | `5` unit tests + `4` contract/DB tests passed; zero clippy warnings. |
| **B** | Login `ACCOUNT_SUSPENDED` banner on OTP request & verify | **Done** | `mobile/lib/features/auth/login_screen.dart`, `mobile/lib/core/l10n/app_{mr,en}.arb`, `mobile/test/widget_test.dart`.<br>`flutter test --no-pub` | Hides OTP inputs, keeps mobile filled, renders `"खाते निलंबित आहे"` / `"Account suspended"` + reason + `CallAssistanceButton` without raw server text (2 widget tests pass). |
| **C** | Single support phone config, Call CTA, `/contact`, `NeedHelpCard` | **Done** | `mobile/lib/core/config/support.dart`, `call_assistance_button.dart`, `contact_us_screen.dart`, `need_help_card.dart`, `docs/DEPENDENCIES.md`.<br>`Get-ChildItem -Recurse mobile\lib -Filter *.dart \| Select-String -Pattern '93263'` | Matches **only** `support.dart:3` (`+919326385515`) and `support.dart:5` (`+91 93263 85515`). 4 widget tests verify button styling/number, `/contact`, unauthenticated reachability, and Farmer + Admin `NeedHelpCard`. |
| **D** | 7 single-question non-dismissible onboarding dialogs + resume | **Done** | `mobile/lib/features/onboarding/onboarding_screen.dart`, `core/api/token_storage.dart`, `core/auth/auth_store.dart`, `app/router.dart`. | 7 sequential dialogs (`१ / ७`..`७ / ७`), single-field `PATCH /api/farmer/profile`, error stays open, Back keeps answer, Later skips 5–7, local step resume & guard pass 3 widget tests. |
| **E** | Strict Marathi/English separation & `mr_IN`/`en_IN` formatting | **Done** | `mobile/l10n.yaml`, `scripts/check_language.dart`, `core/l10n/formatters.dart`, `core/config/farmer_catalog.dart`, feature screens, `docs/LANGUAGE_CHECK.md`.<br>`dart ..\scripts\check_language.dart` | `Language check passed: 262 matching Marathi/English messages and zero hardcoded UI text.` Bilingual crop/currency/Devanagari-digit isolation test passes. |
| **F** | One-way `GoRouter`, 401 expiry, `PopScope` back, responsive Admin UI | **Done** | `mobile/lib/app/{router,app_shell,admin_shell}.dart`, `core/auth/auth_store.dart`, `features/admin/{admin_dashboard,admin_management}_screen.dart`, `docs/ROUTING.md`. | Responsive `NavigationRail` (`>=840dp`) / `NavigationDrawer` + `NavigationBar` (`<840dp`), 6 new routing/401/logout/not-found/Admin-back widget tests pass. |
| **G** | React parity audit & retention decision | **Done (Kept)** | `docs/PARITY.md` (`src/**/*.tsx` kept). | Retained honestly: `FarmerDashboard`, `FarmerProfile`, `AdminDashboard`, and `AdminManagement` have 4 failing parity rows (`My Village` modal, Notification preferences, JSON export, CSV export + confirmation dialogs). |

## 2. Final Verification & Build Status (Phase H)

| Check / Build | Command Run | Result | Verbatim Summary / Exact Error |
|---|---|---|---|
| Flutter deps & l10n | `flutter.bat pub get --offline && flutter.bat gen-l10n` | **Pass** | Dependencies resolved cleanly; `app_localizations*.dart` generated (`untranslated-messages-file` empty). |
| Language & literal check | `dart.exe ..\scripts\check_language.dart` | **Pass** | `Language check passed: 262 matching Marathi/English messages and zero hardcoded UI text.` |
| Dart static analysis | `dart.exe analyze lib test` | **Pass** | `No issues found!` |
| Flutter unit & widget tests | `flutter.bat test --no-pub` | **Pass** | `00:22 +39: All tests passed!` (`2` in `api_error_test.dart`, `37` in `widget_test.dart`). |
| Android release APK | `flutter.bat build apk --release` | **Blocked (Missing SDK)** | `[!] No Android SDK found. Try setting the ANDROID_HOME environment variable.` (`exit 1`) |
| iOS build | `flutter build ios` | **Not runnable** | `requires macOS` (executed on Windows host). |
| Rust format / lint / tests | `cargo fmt --check && cargo clippy --all-targets -- -D warnings && cargo test` | **Pass** | Zero warnings; `5` unit tests + `4` contract/DB tests passed. |
| Web TypeScript & Vite build | `npm run typecheck && npm run build` | **Pass** | Tokens regenerated (`5.43:1` muted contrast); `tsc --noEmit` & `vite build` succeeded (`65 modules`, `1.93s`). |
| Docker stack & `/health` | `docker compose up -d && (Invoke-WebRequest -UseBasicParsing http://localhost:8080/health).Content` | **Pass** | `postgres` + `backend` Healthy, `frontend` Running; `{"database":"up","status":"ok",...}`. |
