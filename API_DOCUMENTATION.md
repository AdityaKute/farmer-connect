# Farmer Connect API Documentation

Base URL: `http://localhost:8080` (or same-origin `/api/*` via frontend Nginx reverse proxy)

All protected endpoints authenticate via `Authorization: Bearer <jwt>` (and `POST /api/auth/refresh` exchanges the HttpOnly `fc_refresh` cookie or JSON `{ refreshToken }`). All JSON endpoints respond with `Content-Type: application/json; charset=utf-8`. Supported active roles are `FARMER` and `ADMIN` (the legacy `SHETSAHAKARI` role has been removed; migrated accounts receive `403 ROLE_REMOVED` and are suspended with `suspension_reason = 'role removed'`).

---

## Standard Envelopes

### Paginated Lists

```json
{
  "items": [],
  "page": 1,
  "page_size": 20,
  "total": 42
}
```

### Errors

```json
{
  "code": "VALIDATION_ERROR",
  "message": "Human-readable message",
  "fieldErrors": {
    "mobile": "Enter a valid 10-digit Indian mobile number starting with 6-9"
  }
}
```

Common error codes:
- `400 VALIDATION_ERROR` — Invalid client input (optionally includes `fieldErrors`)
- `401 UNAUTHORIZED` / `INVALID_REFRESH_TOKEN` — Missing, expired, or invalid JWT / refresh token
- `401 INVALID_OTP` — Wrong or expired 6-digit OTP
- `403 ROLE_REMOVED` — Migrated `SHETSAHAKARI` account (no longer supported)
- `403 ACCOUNT_SUSPENDED` — Suspended account
- `403 FORBIDDEN` — Role lacks permission (e.g. non-admin hitting `/api/admin/*`)
- `404 NOT_FOUND` — Resource missing
- `409 ALREADY_VOTED` / `400 POLL_CLOSED` — Duplicate poll vote or voting on a closed poll
- `429 RATE_LIMITED` — Exceeded `OTP_RATE_LIMIT_PER_MIN` on OTP request or verify, or five support-ticket submissions per IP per hour
- `503 WEATHER_NOT_CONFIGURED` / `AI_NOT_CONFIGURED` / `PAYMENT_NOT_CONFIGURED` — External API keys omitted in server config

---

## Health

- `GET /health` — Verifies database connectivity (`SELECT 1`). Returns `200 { status: "ok", database: "up", timestamp }` or `503 { status: "error", database: "down", timestamp }`.

---

## Authentication & Profile

- `POST /api/auth/otp/request` — Body: `{ "mobile": "9876543210" }`. Validates Indian 10-digit mobile (`[6-9][0-9]{9}`), enforces rate limit (`OTP_RATE_LIMIT_PER_MIN`), rejects suspended accounts before issuing an OTP with `403 { code: "ACCOUNT_SUSPENDED", message, reason }`, stores bcrypt-hashed OTP with expiry, and masks mobile in logs.
- `POST /api/auth/otp/verify` — Body: `{ "mobile": "...", "otp": "123456" }`. Rejects suspended accounts before OTP verification, sets the HttpOnly `fc_refresh` cookie, and returns `{ token, refreshToken, isNewUser, id, role, name, fullName, mobile, district, taluka, village, crops, landAcres, irrigation, onboardingCompleted }`.
- `POST /api/auth/register` — Registers or completes a `FARMER` profile (`name`, `mobile`, `district`, `taluka`, optional `village`, `crops`, `landAcres`, `irrigation`). `onboardingCompleted` is true only when full name, village, taluka, and district are present.
- `POST /api/auth/refresh` — Issues fresh session tokens from cookie or `{ refreshToken }`.
- `POST /api/auth/logout` — Clears authentication cookies.
- `GET /api/auth/me` — Returns authenticated `User` profile, including `full_name` and `onboarding_completed`.
- `PUT | PATCH /api/auth/me` — Updates authenticated farmer profile fields (`name`, `district`, `taluka`, `village`, `crops`, `landAcres`, `irrigation`).
- `PUT | PATCH /api/farmer/profile` — Updates farmer profile (`fullName` or legacy `name`, `district`, `taluka`, `village`, comma-separated `crops`, `landAcres` in `0..=500`, and `irrigation` from `विहीर`, `ठिबक`, `ठिबक सिंचन`, `कालवा`, `पाऊस (कोरडवाहू)`, `पावसावर आधारित`, `तुषार`, or `शेततळे`). Response includes `onboarding_completed`; the server marks it complete only when full name, village, taluka, and district are present.
- `POST /api/support/tickets` — Public or authenticated support request. Body: `{ "category": "account|prices|app|other", "subject": "...", "message": "...", "name": "...", "contact_mobile": "9876543210" }`. Enforces name (2–80), subject (1–60), message (10–1000), and Indian mobile validation; rate-limits to five submissions per peer IP per hour. Returns `201 { "reference": "FC-SUP-<id>" }`.

---

## Locations & Weather

- `GET /api/locations` — Lists supported districts and talukas.
- `GET /api/locations/:id/markets` — Lists APMC markets for a location ID.
- `GET /api/markets` — Directory of APMC markets (`district`, `taluka`, `name`, `name_mr`, `name_en`).
- `GET /api/weather/current?location=<city>` — Requires `WEATHER_API_KEY`. Returns `{ configured: true, location, temperature, condition, humidity, wind, rainChance, advisory }`, or `503 WEATHER_NOT_CONFIGURED`.

---

## Farmer Features

### Dashboard & Updates
- `GET /api/farmer/dashboard` — Returns farmer dashboard metrics, bilingual crops (`name_mr`, `name_en`), and recent published updates.
- `GET /api/farmer/updates?category=&q=&page=&page_size=` — Paginated published advisories/schemes (`name_mr`, `name_en`, `summary_en`, `category_en`).
- `GET /api/farmer/updates/:id` — Single published update detail.

### Market Prices
- `GET /api/market-prices?crop=&market=&district=&taluka=&from=&to=&page=&page_size=` *(alias `/api/farmer/market-rates`)* — Paginated market prices with `name_mr`, `name_en`, `market_name_mr`, and `market_name_en`.
- `GET /api/market-prices/history?id=&crop=&range=7d|30d` *(alias `/api/farmer/market-rates/:id/history`)* — Price trend history points for charts.

### Farmer Polls
- `GET /api/polls?page=&page_size=` *(alias `/api/farmer/polls`)* — Lists active and closed polls with options and vote counts.
- `POST /api/polls/:id/vote` *(alias `/api/farmer/polls/:id/vote`)* — Body: `{ "optionId": "<uuid>" }`. Inserts unique vote per `(poll_id, user_id)`.
- `GET /api/polls/:id/results` — Detailed option breakdown and total votes.

### Fundraising & Payments
- `GET /api/campaigns?page=&page_size=` *(alias `/api/farmer/campaigns`)* — Paginated community relief campaigns.
- `GET /api/campaigns/:id` — Single campaign detail (`targetAmount`, `raisedAmount`, `supporters`).
- `POST /api/campaigns/:id/contributions` *(alias `/api/farmer/campaigns/:id/contribute`)* — Body: `{ "amount": 500, "paymentMethod": "UPI" }`. Minimum `₹50`. Creates order with configured Razorpay keys (`PAYMENT_KEY_ID`, `PAYMENT_KEY_SECRET`), or returns `503 PAYMENT_NOT_CONFIGURED`.
- `POST /api/payments/webhook` — Verifies HMAC-SHA256 (`X-Razorpay-Signature` / `X-Payment-Signature` using `PAYMENT_WEBHOOK_SECRET`), marks order `SUCCESS`/`FAILED`, and transactionally increments campaign totals.
- `GET /api/contributions/:id/receipt` — Returns verifiable payment receipt (`receipt_code`, `signature_verified`, `order_id`, `status`).

### Farm AI Assistant
- `GET /api/ai/conversations?page=&page_size=` — Lists user's AI conversations plus `{ configured, provider }`.
- `POST /api/ai/conversations` — Creates a conversation (`{ "title"?: "..." }`).
- `PATCH /api/ai/conversations/:id` — Renames a conversation.
- `DELETE /api/ai/conversations/:id` — Deletes a conversation.
- `GET /api/ai/conversations/:id/messages` — Lists conversation messages.
- `POST /api/ai/conversations/:id/messages` — Body: `{ "content": "..." }`. Calls configured `AI_PROVIDER` (`openai` or `gemini`) using `AI_API_KEY`, or returns `503 AI_NOT_CONFIGURED`.

### Notifications
- `GET /api/notifications?page=&page_size=` — Paginated user notifications.
- `PATCH | POST /api/notifications/:id/read` — Marks notification as read.
- `POST /api/notifications/read-all` — Marks all user notifications as read.

---

## Admin Endpoints (`role = "ADMIN"`)

Every admin mutation writes an immutable entry to `audit_log` (`actor_id`, `action`, `target_type`, `target_id`, `before_json`, `after_json`, `created_at`).

- `GET /api/admin/dashboard` — Live user/farmer counts, `approvalsToday`, `activityChart` time series, and `/health` database probe status.
- `GET /api/admin/users?q=&status=&role=&page=&page_size=` — Filtered, paginated users.
- `PATCH /api/admin/users/:id/status` — Body: `{ "status": "ACTIVE" | "SUSPENDED", "reason"?: "..." }`.
- `GET /api/admin/reports?status=&report_type=&from=&to=&page=&page_size=` — Filtered, paginated reports.
- `GET /api/admin/reports/export.csv?from=&to=&status=` — Streaming CSV export of reports (`Content-Type: text/csv`).
- `POST /api/admin/reports/:id/approve` — Marks report `APPROVED` (sets `verified_by`, `verified_at`).
- `POST /api/admin/reports/:id/reject` — Body: `{ "reason": "..." }` (required). Marks report `REJECTED` with `reject_reason`.
- `POST /api/admin/market-prices` *(alias `/api/admin/markets`)* — Creates market rate (`0 < minPrice <= avgPrice <= maxPrice`).
- `PUT /api/admin/market-prices/:id` — Updates market rate.
- `DELETE /api/admin/market-prices/:id` — Deletes market rate.
- `POST /api/admin/polls` — Body: `{ "question": "...", "district"?: "...", "options": ["...", "..."] }`. Creates poll with >= 2 options.
- `PUT /api/admin/polls/:id` — Body: `{ "question": "...", "district"?: "...", "closed"?: true }`. Updates or closes/reopens poll.
- `GET /api/admin/content?page=&page_size=` — Lists published and draft announcements.
- `POST /api/admin/content` — Creates announcement (`title`, `category`, `location`, `summary`, optional `tone`, `urgent`, `published`).
- `PUT /api/admin/content/:id` — Updates announcement.
- `DELETE /api/admin/content/:id` — Deletes announcement.
- `POST /api/admin/content/:id/publish` — Body: `{ "published": true | false }`. Publishes or unpublishes announcement.
- `GET /api/admin/settings` — Returns `system_settings` (`maintenanceMode`, `otpExpiryMinutes`, `supportHours`, `defaultLanguage`, `maxUploadMb`).
- `PUT /api/admin/settings` — Validates and saves `system_settings` with audit logging.
