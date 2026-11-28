# GitHub Copilot Master Prompt — Full Migration to Rust + Flutter & Cleanup

Copy and paste the prompt below into GitHub Copilot Chat (Agent mode) in VS Code / IDE with this repository open.

---

```text
You are migrating the entire **Farmer Connect** repository to a clean **Rust (Axum + SQLx + PostgreSQL)** backend and **Flutter (Dart)** mobile/web frontend, analyzing all recent design-system and feature changes, removing obsolete Spring Boot and React/Vite files, testing both stacks, and launching the full application.

### Phase 1 — Analyze Current & Changed Code
1. Inspect the current codebase before making changes:
   - Read `API_DOCUMENTATION.md`, `DATABASE_DOCUMENTATION.md`, and `FARMER_CONNECT_AUDIT_AND_COPILOT_PROMPTS.md`.
   - Inspect the redesigned React frontend in `src/`:
     - Design tokens, typography, accessibility fixes, and animations in `src/index.css`
     - Shared UI primitives (`Logo`, `Card`, `Badge`, `SectionTitle`, `SkeletonBox`, `EmptyState`, `ErrorState`, `BottomSheet`, `Toast`) in `src/components/ui.tsx`
     - Existing & newly added screens in `src/features/`:
       - `src/features/onboarding/LanguageSelect.tsx`
       - `src/features/auth/FarmerRegister.tsx`, `AgentRegister.tsx`, `AgentPending.tsx`
       - `src/features/farmer/pages/` (`FarmerDashboard.tsx`, `FarmerMarket.tsx`, `FarmerUpdates.tsx`, `FarmerAi.tsx`, `FarmerPolls.tsx`, `FarmerFundraising.tsx`, `FarmerProfile.tsx`)
       - `src/features/agent/pages/` (`AgentDashboard.tsx`, `AgentTasks.tsx`, `AgentSubmit.tsx`, `AgentHistory.tsx`, `AgentProfile.tsx`)
       - `src/features/admin/pages/` (`AdminDashboard.tsx`, `AdminManagement.tsx`)
     - Localization files `src/i18n/mr.ts` and `src/i18n/en.ts` (preserve all Marathi strings verbatim)
     - API contract in `src/services/api.ts` and `src/types/auth.ts`
   - Inspect the existing Rust scaffold in `rust-backend/` (`Cargo.toml`, `migrations/0001_init.sql`, `src/main.rs`, `src/routes/*.rs`, `src/models/*.rs`, `src/auth/*.rs`) and compare every endpoint against `API_DOCUMENTATION.md` and `backend/` (Spring Boot).
   - Inspect `documentation/copilot-prompts/` (`README.md` and `FC-P00` through `FC-P33`).

### Phase 2 — Complete & Verify the Rust Backend (`rust-backend/`)
1. Ensure `rust-backend/` implements 100% of the API endpoints in `API_DOCUMENTATION.md` and `src/services/api.ts`:
   - Auth: `POST /api/auth/otp/request`, `POST /api/auth/otp/verify`, `POST /api/auth/logout`, `GET /api/auth/me`
   - Registration (for new screens): `POST /api/auth/register/farmer`, `POST /api/auth/register/agent`
   - Locations: `GET /api/locations`, `GET /api/locations/{id}/markets`
   - Farmer: `GET /api/farmer/dashboard`, `GET /api/farmer/updates`, `GET /api/farmer/market-rates`, `PUT /api/farmer/profile`, `GET /api/farmer/polls`, `POST /api/farmer/polls/{id}/vote`, `GET /api/farmer/campaigns`, `POST /api/farmer/campaigns/{id}/contribute`
   - Agent (ShetSahakari): `GET /api/agent/tasks`, `POST /api/agent/reports`, `GET /api/agent/reports`
   - Admin: `GET /api/admin/dashboard`, `GET /api/admin/reports`, `POST /api/admin/reports/{id}/approve`, `POST /api/admin/reports/{id}/reject`, `POST /api/admin/agents/{id}/approve`, `PUT /api/admin/agents/{id}/territory`
   - Notifications: `GET /api/notifications`
2. Replace any hardcoded stubs in `rust-backend/src/routes/farmer.rs` and `locations.rs` with real PostgreSQL queries backed by `migrations/0001_init.sql` (add `0002_*.sql` if new tables like `polls`, `poll_options`, `campaigns` are needed).
3. Add unit & integration tests in `rust-backend/tests/` covering OTP auth, JWT middleware, role-based access (`FARMER`, `SHETSAHAKARI`, `ADMIN`), and report approval.
4. Run `cargo fmt --check`, `cargo clippy -- -D warnings`, and `cargo test` in `rust-backend/`. Fix all warnings/errors.

### Phase 3 — Migrate Frontend to Flutter (`mobile/`)
1. Create a Flutter app in `mobile/` (`flutter create mobile --org com.farmerconnect --platforms android,ios,web`).
2. Follow the exact sequence and specifications in `documentation/copilot-prompts/FC-P00` through `FC-P33`:
   - Design tokens (`#15452e`, `#1e5e3a`, `#277d49`, `#f6f7f3`, `#5f6c65`, `#8a5a0f`, `#172720`), `Manrope` + `Hind` fonts, 14px min body / 12px min caption, 48dp min touch targets, `MediaQuery.disableAnimationsOf(context)` support.
   - Localization (`mr` and `en`) preserving every Marathi string from `src/i18n/mr.ts` and `src/features/`.
   - API client (`dio` or `http`) pointing to the Rust backend (`http://localhost:8080` on web/desktop, `http://10.0.2.2:8080` on Android emulator, configurable via `--dart-define=API_BASE_URL=...`).
   - All screens: LanguageSelect, Login/OTP, FarmerRegister (3-step), AgentRegister + AgentPending, Farmer (Dashboard, Market, Updates, AI Chat with streaming + waveform, Polls, Fundraising + BottomSheet, Profile), ShetSahakari (Dashboard, Tasks + Map, Submit Report + Evidence Upload, History, Profile), Admin (Dashboard, Verification Queue, Management), Notifications.
3. Run `flutter analyze` and `flutter test` in `mobile/` and ensure zero analyzer issues and all widget/unit tests pass.

### Phase 4 — Remove Unneeded Files (Only After Rust & Flutter Pass Tests)
Once `cargo test` and `flutter test` both pass and feature parity is verified:
1. Remove the legacy Spring Boot backend (`backend/`, `Dockerfile.backend`, `.github/modernize/`).
2. Remove the React/Vite web frontend and Node artifacts (`src/`, `public/`, `dist/`, `node_modules/`, `index.html`, `package.json`, `package-lock.json`, `pnpm-lock.yaml`, `tsconfig.json`, `vite.config.ts`, `Dockerfile.frontend`, `LoginView.tsx`, `login.css`, `.figma/`).
3. Remove temporary/superseded planning docs if no longer needed (`FARMER CONNECT BULD PROMPT.txt`, `REFACTOR_PROGRESS.md`, `TASK_TRACKER.md`), and update `README.md` and `docker-compose.yml` to build and run `rust-backend/` + PostgreSQL + `mobile/` (Flutter web/mobile).

### Phase 5 — Final Test & Launch
1. Start PostgreSQL (e.g. `docker compose up -d postgres`) and run migrations.
2. Launch Rust backend: `cd rust-backend && cargo run` (verify `http://localhost:8080/api/auth/otp/request` responds).
3. Run `cd mobile && flutter test && flutter run -d chrome` (or connected Android/iOS device).
4. Verify end-to-end login with mobile `9999999999` (Admin) or any 10-digit number (Farmer) using dev OTP `123456`.
```
