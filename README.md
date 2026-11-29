# Farmer Connect

Farmer Connect is a Marathi-first (`mr`, with English `en`) agricultural information platform for **farmers** and **administrators**, built with **React 19 + Vite + TypeScript** (`src/`) and **Rust + Axum + SQLx + PostgreSQL** (`rust-backend/`).

## Repository Structure

| Path | Description |
|---|---|
| `src/` | React 19 + Vite + TypeScript web application (Farmer & Admin workflows, GSAP motion, design tokens) |
| `rust-backend/` | Rust (Axum 0.7 + SQLx 0.8 + PostgreSQL 16 + JWT) API service on port `8080` |
| `design/` | Single-source design tokens (`design/tokens.json`) compiled to CSS & TypeScript via `npm run tokens` |
| `docs/` | Architecture, design direction, gap analysis, component/font licences, and production report |
| `.github/workflows/ci.yml` | CI checks (`tokens`, `tsc --noEmit`, `vite build`, `cargo fmt`, `cargo clippy`, `cargo test`) |

## Prerequisites

- **Node.js:** 22+ (`npm`)
- **Rust:** Stable (`cargo`, `rustfmt`, `clippy`)
- **PostgreSQL:** 16+ or **Docker Desktop**

## Quick Start with Docker Compose (Recommended)

```powershell
copy .env.example .env
docker compose up -d --build
```

This starts 3 services:
1. `postgres` — PostgreSQL 16 on port `5432` (runs `rust-backend/migrations/0001_init.sql`, `0002_farmer_features.sql`, and `0003_remove_shetsahakari_and_production.sql` on initial boot)
2. `backend` — Rust/Axum API on `http://localhost:8080` (`/health` healthcheck)
3. `frontend` — Built React SPA served by Nginx on `http://localhost:8081` (proxies `/api/` and `/health` to `backend:8080`)

## Local Development (Without Docker for App Processes)

### 1. Rust API (`rust-backend/`)

```powershell
cd rust-backend
copy .env.example .env
# Edit DATABASE_URL, JWT_SECRET, and optional WEATHER_API_KEY / AI_API_KEY / PAYMENT_*
psql $env:DATABASE_URL -f migrations/0001_init.sql
psql $env:DATABASE_URL -f migrations/0002_farmer_features.sql
psql $env:DATABASE_URL -f migrations/0003_remove_shetsahakari_and_production.sql
# Optional development report fixtures:
psql $env:DATABASE_URL -f scripts/seed_dev.sql

cargo fmt --check
cargo clippy --all-targets -- -D warnings
cargo test
cargo run
```

### 2. React Web (`src/`)

```powershell
npm ci
npm run tokens
npm run typecheck
npm run build
npm run dev
```

See [API_DOCUMENTATION.md](API_DOCUMENTATION.md) for all API endpoints and contracts.

## Development Accounts (`OTP_DEV_CODE=123456`)

| Role | Mobile | Development OTP | Notes |
|---|---|---|---|
| Admin | `9999999999` | `123456` | Seeded in `rust-backend/migrations/0001_init.sql` |
| Farmer | `9876543210` (or any valid 10-digit Indian mobile) | `123456` | Auto-created on first OTP verification |
