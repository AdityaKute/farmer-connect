# Farmer Connect

Farmer Connect is a responsive agricultural information platform for farmers, ShetSahakaris (field agents), and administrators, with full Marathi (`mr`) and English (`en`) support.

## Repository Structure

| Path | Description |
|---|---|
| `src/` | Redesigned React 19 + Vite 8 + Tailwind CSS v4 frontend (including language selection, farmer/agent registration, polls, and fundraising) |
| `rust-backend/` | Rust (Axum 0.7 + SQLx 0.7 + PostgreSQL) drop-in API replacement running on port `8080` |
| `backend/` | Legacy Spring Boot 3 + Spring Security + JPA API |
| `documentation/copilot-prompts/` | 34 step-by-step GitHub Copilot prompts (`FC-P00`–`FC-P33`) for migrating the frontend to Flutter |
| `documentation/COPILOT_FULL_MIGRATION_PROMPT.md` | Master GitHub Copilot prompt to migrate the entire repo to Rust + Flutter, clean up unneeded files, test, and launch |

## Development Stack

- **Web Frontend:** React 19, Vite 8, TypeScript, Tailwind CSS v4
- **Rust Backend:** Rust 1.75+, Axum 0.7, Tokio, SQLx 0.7, PostgreSQL 15+, JWT (`jsonwebtoken`)
- **Legacy Backend:** Spring Boot 3, Spring Security, Spring Data JPA (H2/PostgreSQL/MySQL)
- **Mobile Target (via Copilot Prompts):** Flutter (Dart)

## Local Setup

### 1. Web Frontend (port `8443`)

```powershell
npm install
npm run dev
```

To create a production build:

```powershell
npm run build
```

### 2. Rust / Axum Backend (port `8080`)

Requires Rust 1.75+ and PostgreSQL 15+.

```powershell
cd rust-backend
copy .env.example .env
# Edit .env and set DATABASE_URL and JWT_SECRET
psql $env:DATABASE_URL -f migrations/0001_init.sql
cargo test
cargo run
```

See [rust-backend/README.md](rust-backend/README.md) for the full endpoint list.

### 3. Legacy Spring Boot Backend (port `8080`)

```powershell
cd backend
<maven-home>\bin\mvn.cmd spring-boot:run
```

## Migrating to Rust + Flutter with GitHub Copilot

1. Open [documentation/COPILOT_FULL_MIGRATION_PROMPT.md](documentation/COPILOT_FULL_MIGRATION_PROMPT.md) and paste the prompt into **GitHub Copilot Chat (Agent mode)**.
2. Or run the individual Flutter migration prompts sequentially from [documentation/copilot-prompts/README.md](documentation/copilot-prompts/README.md) (`FC-P00` through `FC-P33`).

## Docker Foundation

```powershell
docker compose up --build
```

This starts PostgreSQL, Redis, MinIO, the API, and the web frontend. PostgreSQL data and MinIO object data are retained in named volumes.

## Seed & Development Accounts

### Rust Backend (`OTP_DEV_CODE=123456`)

| Role | Mobile | Development OTP | Notes |
|---|---|---|---|
| Admin | `9999999999` | `123456` | Seeded in `rust-backend/migrations/0001_init.sql` |
| Farmer | Any 10-digit number | `123456` | Auto-created on first OTP verification |

### Spring Boot Backend

| Role | Mobile | Development OTP |
|---|---|---|
| Farmer | `9876543210` | `123456` |
| ShetSahakari | `9876543211` | `123456` |
| Admin | `9876543212` | `123456` |
