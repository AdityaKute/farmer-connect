# Gap Analysis & Inventory — Production Readiness Audit

## 1. Existing vs. Target Route & Feature Inventory

### Role & String Audit (`Section 2`)
Static grep across `src/` and `rust-backend/src/` found remaining references that violate strict `ShetSahakari` removal:
- `rust-backend/src/models/report.rs`: field `agent_id: Uuid` on `Report`.
- `rust-backend/src/routes/admin.rs`: SQL queries referencing `agent_id` and `role != 'SHETSAHAKARI'`.
- `rust-backend/src/auth/middleware.rs` & `rust-backend/src/routes/auth.rs`: literal `"SHETSAHAKARI"` / `"ShetSahakari"` comparisons and error text.
- `rust-backend/migrations/0002_farmer_features.sql`: previously attempted `DELETE FROM users WHERE role = 'SHETSAHAKARI'` rather than preserving user records via `status = 'SUSPENDED'` and `status_reason = 'role removed'`.
- `src/services/errorMessages.ts`: literal word `"ShetSahakari"` in `ROLE_REMOVED` fallback message.

### Backend Endpoint & Feature Gaps (`Section 3 & 4`)
- Missing `GET /health` database connectivity check.
- Missing `GET /api/weather/current` returning `503 WEATHER_NOT_CONFIGURED` when `WEATHER_API_KEY` is unset (currently embedded only inside `/api/farmer/dashboard`).
- Missing alias & enhanced endpoints requested in Section 4:
  - `GET /api/markets`, `GET /api/market-prices`, `GET /api/market-prices/history`
  - `POST|PUT|DELETE /api/admin/market-prices` (with audit trail)
  - `GET /api/polls`, `POST /api/polls/:id/vote`, `GET /api/polls/:id/results`, `POST|PUT /api/admin/polls`
  - `GET /api/campaigns`, `GET /api/campaigns/:id`, `POST /api/campaigns/:id/contributions`, `POST /api/payments/webhook` (signature-verified), `GET /api/contributions/:id/receipt`
  - Payment configuration check returning `503 PAYMENT_NOT_CONFIGURED` instead of fake `SUCCESS` receipts when gateway secrets are missing.
  - `GET /api/admin/users` filters (`status`, `role`, `q`) + `PATCH /api/admin/users/:id/status` (audited activate/suspend).
  - `GET /api/admin/reports` status/type filters + `GET /api/admin/reports/export.csv?from=&to=&status=` real CSV export + audited approve/reject.
  - `GET|POST /api/admin/content`, `PUT|DELETE /api/admin/content/:id`, `POST /api/admin/content/:id/publish`.
  - `GET|PUT /api/admin/settings` (validated & audited).
  - `PATCH /api/notifications/:id/read` alongside `POST` compatibility.
  - `audit_log` table capturing `(actor, action, target, before, after, timestamp)`.
  - OTP `/request` and `/verify` rate limiting, configurable CORS allowlist, request body size cap, PII-safe mobile masking in logs, and `Config` validation.
- AI provider integration (`POST /api/ai/conversations/:id/messages`): must call the configured `AI_PROVIDER` when `AI_API_KEY` is provided and return `503 AI_NOT_CONFIGURED` cleanly when missing (remove hardcoded canned agronomy responses).

### Frontend Wiring & UI Gaps (`Section 3, 5, 6`)
- `AdminDashboard`: currently lacks `/health` live status panel, `approvalsToday` metric, backend activity chart points, and date-range filtered CSV export download via `/api/admin/reports/export.csv`.
- `AdminManagement`:
  - `users`: lacks role/status filters, detail view drawer/modal, activate/suspend action with `ConfirmDialog`.
  - `reports`: lacks status filter (`SUBMITTED`/`APPROVED`/`REJECTED`), required rejection reason validation cleanly enforced, and clean detail inspection.
  - `markets`: lacked full edit/delete price management wired to `/api/admin/market-prices`.
  - `content`: was still placeholder/unwired instead of full announcement CRUD + publish/unpublish/delete with confirmation.
  - `settings`: was static alert messages instead of `GET/PUT /api/admin/settings` form persistence.
- `FarmerDashboard`: weather should query `GET /api/weather/current` (`WEATHER_NOT_CONFIGURED` handled cleanly) and village selector should persist via `PATCH /api/farmer/profile`.
- `FarmerFundraising`: lacked `GET /api/campaigns/:id`, gateway-created order + honest `PAYMENT_NOT_CONFIGURED` state when payment provider is unconfigured, and `GET /api/contributions/:id/receipt`.
- `RoleLayout` & `Notification`: bell unread count was only fetched when opening the popover rather than on mount, and notifications mark-read should call `PATCH /api/notifications/:id/read`.

### Production & Docker Gaps (`Section 7`)
- Root `Dockerfile.backend` and `Dockerfile.frontend` missing.
- `docker-compose.yml` only defined `postgres` + `api` with default secrets and lacked the `frontend` service, request/API env vars (`WEATHER_API_KEY`, `AI_PROVIDER`, `AI_API_KEY`, `PAYMENT_KEY_SECRET`, etc.), and migration `0003`.
- Root `.env.example` omitted several Section 7 variables (`APP_ENV`, `WEATHER_API_KEY`, `AI_PROVIDER`, `AI_API_KEY`, `PAYMENT_*`, `OTP_RATE_LIMIT_PER_MIN`, `MAX_BODY_BYTES`).
- Development-only seed script (`rust-backend/scripts/seed_dev.sql`) should be separated cleanly from production startup.
