# Production Readiness Report — Farmer Connect

## 1. Architecture Summary & ShetSahakari Removal

- **Frontend (`src/`):** React 19 + Vite + TypeScript web application serving Marathi (`mr`) by default with English (`en`) switching. Supports `/language`, `/login`, `/register/farmer`, all Farmer routes (`/farmer/dashboard`, `/farmer/market`, `/farmer/updates`, `/farmer/ai`, `/farmer/polls`, `/farmer/fundraising`, `/farmer/profile`), and lazy-loaded Admin routes (`/admin/dashboard`, `/admin/users`, `/admin/reports`, `/admin/markets`, `/admin/content`, `/admin/settings`).
- **Backend (`rust-backend/`):** Rust + Axum 0.7 + SQLx 0.8 + PostgreSQL 16 API service with JWT authentication (`Authorization: Bearer` + HttpOnly `fc_refresh` cookie).
- **Non-Destructive Role Removal (`SHETSAHAKARI`):**
  - Removed `src/features/agent/`, `src/features/auth/AgentRegister.tsx`, `src/features/auth/AgentPending.tsx`, `rust-backend/src/routes/agent.rs`, `/agent/*` routes, and legacy `.agent-*` / `.fc-timeline*` CSS classes.
  - Corrected `rust-backend/migrations/0002_farmer_features.sql` to remove prior `DELETE FROM users WHERE role = 'SHETSAHAKARI'` statements so historical user data is preserved.
  - Added [`rust-backend/migrations/0003_remove_shetsahakari_and_production.sql`](../rust-backend/migrations/0003_remove_shetsahakari_and_production.sql) to add `status_reason`, migrate `SHETSAHAKARI` accounts to `status = 'SUSPENDED'` and `status_reason = 'role removed'`, rename `reports.agent_id` to `submitted_by`, widen `otp_codes.code` to `VARCHAR(128)` for bcrypt hashes, extend `updates` (`published`, `updated_at`, `created_by`), and add `system_settings`, `audit_log`, and `payment_orders`.
  - Applied cleanly on the existing PostgreSQL volume: preserved existing custom farmer registrations and migrated two pre-existing `SHETSAHAKARI` users (`8888888888`, `7777777777`) to `SUSPENDED` / `role removed`. Verified `POST /api/auth/otp/verify` rejects `8888888888` with HTTP `403 ROLE_REMOVED` (`"role removed: this account type is no longer supported"`).

---

## 2. Backend Implementation, Security & Migrations

### Implemented Routes (`rust-backend/src/main.rs`)
- **Health:** `GET /health` (`SELECT 1` DB check).
- **Auth & Profile:** `POST /api/auth/otp/request`, `POST /api/auth/otp/verify`, `POST /api/auth/register`, `POST /api/auth/refresh`, `POST /api/auth/logout`, `GET|PUT|PATCH /api/auth/me`, `PUT|PATCH /api/farmer/profile`.
- **Locations & Weather:** `GET /api/locations`, `GET /api/locations/:id/markets`, `GET /api/markets`, `GET /api/weather/current` (OpenWeatherMap client when `WEATHER_API_KEY` is set; returns `503 WEATHER_NOT_CONFIGURED` otherwise).
- **Market Prices & Updates:** `GET /api/market-prices`, `GET /api/market-prices/history`, `GET /api/farmer/updates`, `GET /api/farmer/updates/:id` *(plus legacy `/api/farmer/market-rates*` compatibility aliases)*.
- **Polls:** `GET /api/polls`, `POST /api/polls/:id/vote`, `GET /api/polls/:id/results`.
- **Fundraising & Payments:** `GET /api/campaigns`, `GET /api/campaigns/:id`, `POST /api/campaigns/:id/contributions` (Razorpay Orders API when `PAYMENT_KEY_ID` & `PAYMENT_KEY_SECRET` are set; `503 PAYMENT_NOT_CONFIGURED` otherwise), `POST /api/payments/webhook` (HMAC-SHA256 verification via `PAYMENT_WEBHOOK_SECRET` + transactional campaign counter update), `GET /api/contributions/:id/receipt`.
- **Farm AI:** `GET|POST /api/ai/conversations`, `PATCH|DELETE /api/ai/conversations/:id`, `GET|POST /api/ai/conversations/:id/messages` (calls configured `openai` or `gemini` `AI_PROVIDER` when `AI_API_KEY` is set; returns `503 AI_NOT_CONFIGURED` otherwise).
- **Notifications:** `GET /api/notifications`, `PATCH|POST /api/notifications/:id/read`, `POST /api/notifications/read-all`.
- **Admin (`ADMIN` role guard + `audit_log` writes):** `GET /api/admin/dashboard`, `GET /api/admin/users`, `PATCH /api/admin/users/:id/status`, `GET /api/admin/reports`, `GET /api/admin/reports/export.csv`, `POST /api/admin/reports/:id/approve`, `POST /api/admin/reports/:id/reject`, `POST|PUT|DELETE /api/admin/market-prices`, `POST|PUT /api/admin/polls`, `GET|POST|PUT|DELETE /api/admin/content`, `POST /api/admin/content/:id/publish`, `GET|PUT /api/admin/settings`.

### Security & Production Hardening
- Bcrypt hashing for stored OTP codes (`otp_codes.code` `VARCHAR(128)`), configurable per-minute rate limiting (`OTP_RATE_LIMIT_PER_MIN` -> HTTP `429 RATE_LIMITED`), masked mobile logging (`mask_mobile`), `DefaultBodyLimit`, `CORS_ALLOWED_ORIGINS` allowlist, request ID propagation (`SetRequestIdLayer` / `PropagateRequestIdLayer`), and fail-fast `Config` checks in `APP_ENV=production`.
- Development-only report fixtures moved cleanly to [`rust-backend/scripts/seed_dev.sql`](../rust-backend/scripts/seed_dev.sql) (manual execution only).
- Unified API documentation written to [`API_DOCUMENTATION.md`](../API_DOCUMENTATION.md) (with pointer note in [`docs/API_DOCUMENTATION.md`](API_DOCUMENTATION.md)).

---

## 3. UI Design Direction, Motion & Interactive States

- **TasteSkill / Design System ([`docs/DESIGN_DIRECTION.md`](DESIGN_DIRECTION.md)):** Single-source tokens in [`design/tokens.json`](../design/tokens.json) compiled via `npm run tokens` (`--muted` contrast measured at `5.43:1` on `#F6F7F3`). Fonts (`@fontsource/hind` and `@fontsource/manrope`) are bundled locally via Vite with zero external CDN requests ([`docs/FONTS.md`](FONTS.md)).
- **GSAP Motion ([`src/motion/useGsap.ts`](../src/motion/useGsap.ts)):** Staggered entrance animations (`usePageEntrance`) and count-up counters (`useCountUpValue`) with `gsap.matchMedia()` respecting `(prefers-reduced-motion: reduce)` and in-app `ReducedMotionProvider`.
- **21st.dev & Components ([`docs/COMPONENT_LICENCES.md`](COMPONENT_LICENCES.md)):** `@21st-dev/cli` had no active `TWENTYFIRST_TOKEN` in this offline environment, so accessible in-repo MIT components were used, including `ConfirmDialog` for destructive actions (account suspend/activate, report rejection reason, market/announcement deletion, announcement unpublishing, poll closing) and `Escape`-dismissible `BottomSheet`.
- **Non-Static Wiring:** Every Admin page (`AdminDashboard` live `/health` status, activity series, date-filtered CSV export; `AdminManagement` Users filter/suspend, Reports filter/approve/reject, Market rate CRUD with `min <= avg <= max` validation, Content CRUD + publish toggle, Poll create/close, System Settings form) and Farmer page (Weather, Market filter & history charts, Updates detail, AI chat history, Polls voting, Fundraising receipts, Profile updates, Notification bell read state) maps to real backend endpoints with localized `ApiError` feedback (`src/services/errorMessages.ts`, `src/i18n/mr.ts`, `src/i18n/en.ts`).

---

## 4. Docker & Deployment Configuration

- [`Dockerfile.backend`](../Dockerfile.backend): Multi-stage `rust:1-slim-bookworm` -> `debian:bookworm-slim` build installing `curl` for container healthchecks.
- [`Dockerfile.frontend`](../Dockerfile.frontend): Multi-stage `node:22-alpine` (`npm ci && npm run build`) -> `nginx:1.27-alpine` serving `/dist` with SPA fallback and `/api/` + `/health` reverse proxy to `http://backend:8080`.
- [`docker-compose.yml`](../docker-compose.yml): Orchestrates `postgres`, `backend`, and `frontend` with healthchecks and env var pass-through matching [`.env.example`](../.env.example) and [`rust-backend/.env.example`](../rust-backend/.env.example), plus [`.dockerignore`](../.dockerignore) to keep Docker build context minimal.

---

## 5. Verification Results Observed

| Check | Command | Result |
|---|---|---|
| Design Tokens | `npm run tokens` | Passed (`muted contrast on bg = 5.43:1`) |
| TypeScript | `npm run typecheck` (`tsc --noEmit`) | Passed (0 errors) |
| Production Web Build | `npm run build` (`vite build`) | Passed in `3.62s` (`dist/` emitted with local Hind & Manrope `.woff2`/`.woff` fonts) |
| Rust Format & Clippy | `cargo fmt --check` + `cargo clippy --all-targets -- -D warnings` | Passed (0 diffs, 0 warnings) |
| Rust Contract Tests | `cargo test` (`rust-backend/`) | Passed (`2 passed; 0 failed`) |
| Rust Release Binary | `cargo build --release` | Passed in `2m 38s` (0 warnings) |
| Static Role & CDN Audit | `Select-String` across `src/`, `index.html`, `rust-backend/src/` | Passed (`SRC_ROLE_MATCHES: 0`, `RUST_ROLE_MATCHES: 0`, `CDN_FONT_MATCHES: 0`) |
| Docker Stack & Live E2E | `docker compose up -d --build --remove-orphans` + Node HTTP suite against `http://localhost:8081` | Passed: 3 services running (`postgres` healthy, `backend` healthy, `frontend` up); `/health` returned `{ status: "ok", database: "up" }`; migrated `8888888888` returned `403 ROLE_REMOVED`; OTP rate limiter returned `429 RATE_LIMITED`; Farmer & Admin flows, `403` RBAC guard, `503` unconfigured states, Market/Content CRUD (`201`/`200`/`204`), `text/csv` export, `audit_log` writes (`7` rows), and masked mobile logs (`98******10`, `99******99`, `88******88`) all verified |

---

## 6. External Configuration Blockers & Notes

1. **Unprovisioned Third-Party API Secrets:** Live external provider keys are omitted from `.env` in this environment:
   - `WEATHER_API_KEY` (OpenWeatherMap): `/api/weather/current` intentionally returns `503 WEATHER_NOT_CONFIGURED` and the UI shows a non-deceptive unconfigured card until a valid key is supplied.
   - `AI_API_KEY` / `AI_PROVIDER`: `POST /api/ai/conversations/:id/messages` intentionally returns `503 AI_NOT_CONFIGURED` until an OpenAI or Gemini key is configured.
   - `PAYMENT_KEY_ID` / `PAYMENT_KEY_SECRET` / `PAYMENT_WEBHOOK_SECRET`: `POST /api/campaigns/:id/contributions` intentionally returns `503 PAYMENT_NOT_CONFIGURED` until Razorpay credentials are configured.
2. **Offline `@21st-dev/cli` Session:** `TWENTYFIRST_TOKEN` was not present, so hosted snippets from 21st.dev were not downloaded; project MIT UI components were built cleanly in-repo (`docs/COMPONENT_LICENCES.md`).
3. **Manual Browser Click-Through:** Built SPA serving (`200` HTML at `http://localhost:8081/`) and full reverse-proxied API flows were verified automatically, while an interactive headless browser UI click-through session was not separately run.
