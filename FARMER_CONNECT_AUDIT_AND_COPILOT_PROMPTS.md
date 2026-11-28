# Farmer Connect: Repo Audit and Focused Copilot Prompts

Audited: `Farmer_Connect.zip` (snapshot dated 22 Nov 2026) against `FARMER_CONNECT___MASTER_Prompt.md`.
Per master prompt section 29, this replaces my earlier single large prompt with a **sequence of small, dependent prompts**. Run them in order and do not start the next one until the acceptance criteria of the current one pass.

---

## 1. What changed compared with my earlier prompt

Your master prompt is the authority. It overrides several things I suggested earlier:

| Earlier suggestion | Master prompt says | Now |
|---|---|---|
| Polish and wire the React app | React is only the **reference** for screens and workflows; target is **Flutter** | Stop investing in React UI. The login screen I refined (`LoginView.tsx`, `login.css`) is a design reference for Flutter only |
| Redis for OTP/rate limits/jobs | No Redis, Kafka or Kubernetes by default | Remove Redis. Use PostgreSQL tables, in-memory rate limiting (single instance) and Spring `@Scheduled` |
| BullMQ, NestJS | Java + Spring Boot 3 | Already Spring Boot, keep it |
| Claude API called directly for Farm AI | Provider abstraction; custom agricultural model later; AI independent from main backend | Build an `AiProvider` interface; any hosted model is just a dev implementation |
| PWA offline queue | Offline-first in Flutter | Do offline in Flutter (Drift/SQLite), not in the web app |
| Role names `FARMER / AGENT / ADMIN` | `FARMER / SHETSAHAKARI / ADMIN` | Use `SHETSAHAKARI` everywhere (DB, Java, API, Flutter) |

---

## 2. Audit findings

### Critical (fix before anything else)

1. **The PostgreSQL path is broken.** `application-postgres.yml` sets `ddl-auto: validate` with Flyway enabled, but the JPA entities do not match `V1__foundation.sql`:
   - Entity `AppUser`: `Long id`, `mobile`, `name`, role `SHETSAHAKARI`, default status `ACTIVE`.
   - Migration `app_users`: `UUID id`, `phone`, `name_mr`/`name_en`, role `AGENT`, default status `PENDING`.
   - The migration also creates `states/districts/talukas/villages/crops/markets/market_prices`, but the Java code still uses a separate `Location` entity and none of those tables.
   - The app only works on **H2 with `ddl-auto: update` and Flyway disabled** (that is what the base `application.yml` does). The tested path is not the production path, and the migration has never been validated against the code.
2. **Insecure defaults live in the base `application.yml`, not in a dev profile.** With no profile set you get an H2 file database, the H2 console enabled, `ddl-auto: update`, a hardcoded fallback JWT secret and `DEV_OTP=123456`. `SecurityConfig` also permits `/h2-console/**` and disables `frameOptions` unconditionally.
3. **Authentication is a prototype:**
   - OTPs live in an in-memory `ConcurrentHashMap` and are the same fixed value for everyone.
   - `POST /api/auth/otp/request` **returns the OTP in the response** (`developmentOtp`).
   - There is no expiry, attempt limit, cooldown or rate limit.
   - Unregistered numbers get a 404 "not registered", which allows phone-number enumeration.
   - There is one 24-hour JWT with no refresh token, no revocation, and logout does nothing server-side.
   - The JWT subject is the phone number and the role comes from the token claim. A suspended user keeps access until the token expires, because the DB status is not checked on each request.
   - There are no registration endpoints at all (Farmer or ShetSahakari).
4. **Private ShetSahakari identity leaks to farmers.** `GET /api/farmer/updates` returns raw `AgriculturalReport` JPA entities, including `submittedBy` (the agent's `AppUser`, with name, mobile and village). This violates master prompt section 10. `GET /api/admin/dashboard` also returns entities. The master prompt requires DTOs everywhere.
5. **Fake data is still in the API:**
   - `farmerDashboard` hardcodes Soybean 4860 at Rahuri and Onion 2150 at Nashik.
   - `agentTasks` returns a hardcoded task.
   - The outlier rule is `1500 < price < 7000` for every crop.
   - The admin dashboard loads all users and reports with `findAll()` and counts in memory (will not scale).
6. **No audit trail, no state machine, no territory enforcement.** `approveReport` sets APPROVED without checking the current state and records nothing. `approveAgent` only flips a status. There is no territory model, no verification history and no audit log.

### Important

- Redis (compose, `.env.example`) and MinIO are provisioned but unused. Redis contradicts the master prompt; MinIO can stay for the later evidence-upload phase.
- `docker-compose.yml` hardcodes the DB password and a JWT secret. `api` runs with `postgres,dev`.
- `TASK_TRACKER.md` marks everything "Done", including authentication, verification and tests, which is not true (1 test, prototype auth). The master prompt forbids claiming completion without implementation and tests.
- Only 1 backend test (context loads) and CI has no lint, dependency scan or migration test.
- The zip contains `backend/data/*.db`, `backend/target/` and `dist/`; make sure they are in `.gitignore` and not committed. Two lock files (`package-lock.json` and `pnpm-lock.yaml`) exist; keep one.
- The React app still has hardcoded values in 6 files (`AdminDashboard`, `AdminManagement`, `AgentDashboard`, `FarmerDashboard`, `FarmerMarket`, `FarmerAi`) plus `i18n/index.tsx` and `AuthContext.tsx`. Since React is being replaced, record these in the migration matrix instead of fixing them.
- `V1` is missing things the master prompt requires: price **unit** and **modal price** on `market_prices`, `created_by/updated_by` audit fields, and everything for applications, territory, reports, polls, AI and fundraising.

### Good, keep it

Spring Boot 3.4 / Java 21, DTO-friendly structure, Flyway already wired, role-based `@PreAuthorize`, stateless security, the geography/crops/markets tables in V1, i18n catalogs in the React app (reuse the Marathi strings in Flutter ARB files), `docker-compose` with Postgres and a healthcheck.

---

## 3. Decisions (recorded so Copilot does not re-ask)

- **Flutter:** Riverpod (less boilerplate than Bloc for a small team), `go_router`, `dio`, `flutter_secure_storage`, `flutter_localizations` + ARB (gen-l10n), bundled Noto Sans Devanagari font (no runtime font download), Drift (SQLite) for offline later, `freezed` + `json_serializable` for models.
- **Backend:** modular monolith, packages per module (`authentication`, `users`, `territory`, `market`, `reports`, `verification`, `polls`, `notifications`, `farm_ai`, `fundraising`, `payments`, `file_storage`, `analytics`, `audit`). API prefix `/api/v1`.
- **Rate limiting:** Bucket4j in-memory now (single instance); revisit only with load-test evidence.
- **Jobs:** `@Scheduled` + a `job_runs` table. No message broker.
- **Baseline migration:** since nothing is deployed, **rewrite V1** as a corrected baseline instead of stacking patches. After the first real deployment, migrations become append-only.

---

## 4. Prompt sequence

Paste each prompt into Copilot Agent mode, one at a time. Attach `#file:FARMER_CONNECT___MASTER_Prompt.md` for the first one.

### P0: Stabilize the backend foundation

```
Context: Farmer Connect backend (backend/, Spring Boot 3.4, Java 21). Read FARMER_CONNECT___MASTER_Prompt.md sections 4, 16, 17, 20 and 30 first.
Goal: make PostgreSQL + Flyway the only real runtime path, remove insecure defaults, and make entities match the schema. Do NOT add features.

Tasks
1. Rewrite db/migration/V1__foundation.sql as the corrected baseline (nothing is deployed). Keep the existing geography/crops/markets/report_types/system_settings tables. Change app_users to: UUID id, phone unique, name_mr, name_en, role CHECK IN ('FARMER','SHETSAHAKARI','ADMIN'), status CHECK IN ('PENDING','ACTIVE','SUSPENDED'), locale, created_at, updated_at, created_by, updated_by. Add to market_prices: modal_price NUMERIC(12,2) and price_unit VARCHAR(16) NOT NULL DEFAULT 'QUINTAL' CHECK IN ('QUINTAL','KG','TONNE'). Add audit_logs (id, actor_id, action, entity_type, entity_id, detail JSONB, ip, created_at).
2. Rewrite the JPA entities (AppUser, Location replaced by the real geography entities, AgriculturalReport, Notification) to match the schema exactly: UUID ids, Instant timestamps, enums stored as STRING. Remove the old Location entity/repository/endpoint and expose GET /api/v1/geo/{states|districts|talukas|villages} backed by the V1 tables.
3. Configuration:
   - application.yml: no secrets, no H2, ddl-auto: validate, flyway enabled.
   - application-dev.yml (local only): dev JWT secret, DevOtpSender that logs the OTP to the console only.
   - application-demo.yml: enables the demo seeder only.
   - application-prod.yml: all secrets required from env; fail fast at startup (@ConfigurationProperties + @Validated) if JWT_SECRET is missing or shorter than 32 chars.
   - Startup guard: refuse to start if the demo or dev profile is active together with prod.
4. Remove the H2 dependency, the H2 console, permitAll for /h2-console, and the unconditional frameOptions disable. Delete backend/data and backend/target from the repo and add them (and dist/) to .gitignore. Keep only one frontend lock file (npm).
5. docker-compose.yml: remove Redis. Keep Postgres (healthcheck, named volume) and MinIO (dev only). Read DB password and JWT secret from a .env file, not literals. Update .env.example accordingly (remove REDIS_URL and DEV_OTP).
6. CORS origins come from configuration, not hardcoded localhost patterns.
7. Add a global @RestControllerAdvice returning RFC 7807 problem details (no stack traces or internal messages), a request-ID filter, and structured JSON logging that masks phone numbers.
8. Convert the demo seeder so it uses the new entities, creates clearly labeled demo records, and only runs under the demo profile.

Tests (Testcontainers PostgreSQL, no H2)
- Flyway migrates from empty to latest; entities validate (context loads with ddl-auto=validate).
- Unauthenticated request to a protected endpoint returns 401 with a problem-details body.
- Application fails to start when prod and demo are both active, and when JWT_SECRET is missing in prod.

Acceptance: mvn -B verify passes; docker compose up starts postgres + api; /actuator/health (add actuator, expose only health) is UP; no reference to H2, Redis or a hardcoded secret remains (grep to prove it). Update TASK_TRACKER.md honestly. Do not touch authentication logic yet.
```

### P1: Authentication v2 (backend)

```
Prerequisite: P0 accepted. Read master prompt section 8.1, 9 and 20.
Goal: replace the prototype AuthController with production-grade phone OTP auth. Backend only. Package: com.farmerconnect.authentication.

Tasks
1. Flyway V2: otp_challenges (id, phone_hash, otp_hash, purpose, expires_at, attempts, consumed_at, created_at), refresh_tokens (id, user_id, family_id, token_hash, device_info, expires_at, revoked_at, replaced_by, created_at), registration_tokens if needed.
2. Endpoints under /api/v1/auth: POST /otp/request, POST /otp/verify, POST /refresh, POST /logout, GET /me.
3. OTP: random 6 digits (SecureRandom), stored hashed, 5 min expiry, max 5 attempts, 60 s resend cooldown, per-phone and per-IP rate limit (Bucket4j, in-memory). Never return the OTP in any response. SmsSender interface with a LoggingSmsSender (dev profile only) and a placeholder ProductionSmsSender that fails startup in prod until a provider is configured. Do not integrate any paid provider.
4. No phone-number enumeration: otp/request returns the same generic response whether or not the number is registered. otp/verify for a valid OTP with no account returns { "registrationRequired": true, "registrationToken": "..." } (short-lived, single-purpose JWT); with an account it returns tokens.
5. Tokens: access JWT 15 min with subject = user UUID and a role claim; opaque refresh token, stored hashed, rotated on every use, reuse detection revokes the whole family. /logout revokes the refresh token family.
6. The JWT filter must load the user's current status and role from the database on each request (a short Caffeine cache is fine) so suspended users are blocked immediately and role claims are never trusted alone.
7. Status rules: PENDING and SUSPENDED users cannot obtain full tokens for restricted endpoints (define a limited "pending" scope that only allows GET /me and application-status endpoints).
8. Audit log entries for OTP requested/failed/verified, login, refresh reuse, logout (phone masked).

Tests: OTP expiry, attempt lockout, cooldown, rate limit, generic response for unknown numbers, refresh rotation, refresh reuse revokes family, suspended user blocked with a still-valid access token, role escalation by editing a token fails, OTP never present in responses or logs.
Acceptance: mvn -B verify passes; old /api/auth/** endpoints and the developmentOtp field are gone; document the contract in documentation/AUTHENTICATION_AND_AUTHORIZATION.md.
```

### P2: Registration and ShetSahakari verification

```
Prerequisite: P1 accepted. Read master prompt sections 8.2, 8.3 and 10.
Goal: Farmer registration, ShetSahakari application and admin verification, enforced in the backend AND the database.

Tasks
1. Flyway V3: farmer_profiles, shetsahakari_profiles, registration_applications (status PENDING/UNDER_REVIEW/APPROVED/REJECTED/SUSPENDED, requested territory ids, experience, documents metadata, internal_notes), verification_history (application_id, from_status, to_status, actor_id, note, created_at).
2. Endpoints: POST /api/v1/registration/farmer and /registration/shetsahakari (both require the registrationToken from P1; phone comes from the token, never from the body); GET /api/v1/registration/application (own status).
3. Duplicate identity rule: a phone that already belongs to a FARMER cannot create a ShetSahakari application and vice versa. Enforce with the unique phone in app_users, a partial unique index so only one open application per phone exists, and a database-level guard (trigger or constraint) rejecting an application whose phone is already a FARMER user. Also check in the service layer for a clear error. Add an explicit admin-only conversion endpoint (POST /api/v1/admin/users/{id}/convert-role) that requires a reason and writes an audit log.
4. Admin endpoints (ROLE_ADMIN): list applications with filter/pagination, get detail, set UNDER_REVIEW, add internal note, approve (creates/activates the ShetSahakari user and assigns an initial territory later in P3), reject (reason required), suspend. Every transition goes through a state machine class that rejects illegal transitions and writes verification_history + audit_logs.
5. The confirmation message ("under administrative review, up to 48 hours") is returned as a message KEY plus a data field; Flutter localizes it. The 48 hours is informational only; never auto-approve.
6. Notify the applicant on approve/reject (notifications table, in-app only for now).
7. All responses use DTOs. No endpoint a farmer can call exposes any ShetSahakari personal data.

Tests: master prompt scenarios 1, 2, 8 and 9 (farmer cannot become ShetSahakari; pending agent cannot use restricted endpoints; farmer cannot see agent identity; admin transition updates the correct application, illegal transitions rejected), plus the DB-level guard tested with direct SQL.
Acceptance: mvn -B verify passes; document in documentation/TERRITORY_AND_PERMISSION_RULES.md and DATABASE_DOCUMENTATION.md.
```

### P3: Territory model and authorization

```
Prerequisite: P2 accepted. Read master prompt sections 9 and 10.
Goal: territory-scoped authorization enforced in the backend.

Tasks
1. Flyway V4: territory_assignments (shetsahakari_user_id, level STATE/DISTRICT/TALUKA/VILLAGE, target id, valid_from, valid_to, assigned_by, reason) with full history (never update in place; end-date and insert).
2. TerritoryAccessService.canAct(userId, villageId | talukaId | marketId) resolving upward through the hierarchy; use it from method security (@PreAuthorize("@territory.canAct(...)")).
3. Admin endpoints to assign, change and end territories; the application approval flow from P2 must require at least one territory.
4. GET /api/v1/me/territory returns the agent's current territories (DTO).
5. Replace every string-based location filter (e.g. report.getLocation().contains(...)) with id-based hierarchy queries. Remove all hardcoded agentTasks data.

Tests: agent assigned to Rahuri cannot act for Sangamner (scenario 4); territory change takes effect immediately; history is preserved; admin can override explicitly with audit log.
Acceptance: mvn -B verify passes.
```

### P4: Market prices (no fake data)

```
Prerequisite: P3 accepted. Read master prompt sections 11, 12 and 24.
Goal: real market-price APIs and an honest data-source layer. No invented prices anywhere.

Tasks
1. Endpoints: GET /api/v1/markets (by state/district/taluka), GET /api/v1/crops?q=, GET /api/v1/prices?marketId=&cropId=&from=&to= (paginated, min/max/modal, unit, source, verified, fetchedAt), GET /api/v1/prices/compare?cropId=&marketIds=. Reject comparisons across incompatible units; never convert silently.
2. Delete the hardcoded farmerDashboard payload. Replace with GET /api/v1/farmer/dashboard that aggregates from real tables; empty data returns empty arrays plus a "no data yet" flag.
3. PriceSource interface with (a) ManualEntry (admin / approved report) and (b) a stub AgmarknetSource that is DISABLED by default. Write documentation/DATA_SOURCES.md covering official sources (e.g. Agmarknet / data.gov.in), licensing, update frequency and access requirements marked "to be verified"; do not hardcode an API key or invent responses.
4. Outlier detection: per crop+market rolling median of the last N verified prices (configurable threshold); outliers are FLAGGED for human review, never auto-rejected. Remove the 1500-7000 constant.
5. Freshness: every price DTO carries source, verified flag and last-updated timestamp.

Tests: unit-mismatch rejection, outlier flagged not rejected, unverified data labeled unverified, pagination and indexes (explain a query plan in the test docs).
Acceptance: mvn -B verify passes; grep shows no literal prices in main code.
```

### F1: Flutter foundation (can run in parallel with P0 to P2)

```
Create the Flutter app in /mobile (package name farmer_connect), Android first, iOS supported. Read master prompt sections 4.1, 6, 7 and 19. Use the React app in /src and frontend.md ONLY as the design/workflow reference; do not modify it.

Tasks
1. Feature-first structure: lib/app, lib/core (network, security, storage, localization, errors, theme, widgets), lib/features/{authentication, registration, farmer, shetsahakari, admin, market_prices, agricultural_updates, notifications, profile}, lib/shared. Domain/data/application/presentation layers per feature.
2. Riverpod, go_router (role-guarded redirects driven by /me from the backend, never by a local role variable), dio client with interceptor for access-token refresh and idempotency-key support, flutter_secure_storage for tokens, shared_preferences only for non-sensitive settings (language, last phone number).
3. Localization with gen-l10n ARB files for mr and en; port the Marathi/English strings from src/i18n/*.ts; no user-facing strings in widgets. First-launch language selection screen, persisted, changeable later in profile.
4. Design system from the existing look: green palette, large touch targets (min 48dp), bundled Noto Sans Devanagari, light theme first. Reuse the structure of the refined login screen (login.css / LoginView.tsx) for the Flutter login layout.
5. Environment config (dev/prod base URL via --dart-define), error mapping from RFC 7807 problem details to localized messages, no hardcoded success messages.
6. Placeholder role shells (Farmer, ShetSahakari, Admin) with bottom navigation and empty states; NO mock data.
7. CI: flutter analyze, flutter test; update the GitHub workflow.

Tests: widget tests for language selection persistence, router guards (unauthenticated, wrong role), localization smoke test for mr and en.
Acceptance: flutter analyze clean; flutter test passes; app launches to the language screen on first run and to login afterwards.
```

### Later prompts (I will write each one when you report the previous step)

| Order | Prompt | Depends on |
|---|---|---|
| F2 | Flutter authentication, OTP autofill (SMS Retriever/User Consent), registration screens, pending-application screen | P1, P2, F1 |
| P5 | Reports + verification workflow, evidence upload (S3-compatible storage), report types, DRAFT to PUBLISHED, admin approval publishes prices | P3, P4 |
| F3 | Farmer app: dashboard, market prices, updates, notifications, profile | P4, P5 |
| F4 | ShetSahakari app: territory, report submission with offline drafts and safe sync | P5 |
| P6 | Polls: territory-scoped creation, voting eligibility, duplicate-vote prevention, results (periodic polling first) | P3 |
| P7 | Notifications (FCM), preferences, admin analytics (SQL aggregates, real data only) | P5 |
| P8 | Farm AI: `AiProvider` abstraction, conversation storage, safety rules, speech in Flutter, custom-model readiness | P1 |
| P9 | Fundraising and payments (gateway chosen after your approval; webhook verification; legal review gate) | P1 |
| P10 | Hardening: load tests at 500/1,000/10,000 users, security review, backups, deployment, store release prep, investor demo data reset | all |

---

## 5. Required documents (create as each phase lands)

`documentation/PROJECT_AUDIT.md` (this file can seed it), `CURRENT_FEATURE_INVENTORY.md`, `REACT_TO_FLUTTER_MIGRATION.md` (table: screen, existing functionality, Flutter destination, backend dependency, status), `TECHNICAL_DEBT.md`, `IMPLEMENTATION_ROADMAP.md`, `AUTHENTICATION_AND_AUTHORIZATION.md`, `TERRITORY_AND_PERMISSION_RULES.md`, `DATA_SOURCES.md`, `DEVELOPMENT_PROGRESS.md`, `TESTING_REPORT.md`.
