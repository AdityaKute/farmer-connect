# Farmer Connect — Rust/Axum Backend

A Rust implementation of the Farmer Connect API, mirroring the existing Spring Boot backend.

## Stack
- **Framework:** Axum 0.7
- **Database:** PostgreSQL via SQLx 0.7
- **Auth:** JWT via jsonwebtoken
- **Async:** Tokio

## Development

### Prerequisites
- Rust 1.75+
- PostgreSQL 15+

### Setup
```bash
cp .env.example .env
# Edit .env with your database URL

# Run migrations
psql $DATABASE_URL < migrations/0001_init.sql

# Run the server
cargo run
```

The server starts on port 8080 by default (same as Spring Boot so the React frontend works without changes).

## API Endpoints

All endpoints match the existing Spring Boot API exactly:

| Method | Path | Auth | Role |
|--------|------|------|------|
| POST | /api/auth/otp/request | No | - |
| POST | /api/auth/otp/verify | No | - |
| POST | /api/auth/logout | Yes | Any |
| GET | /api/auth/me | Yes | Any |
| GET | /api/locations | Yes | Any |
| GET | /api/locations/{id}/markets | Yes | Any |
| GET | /api/farmer/dashboard | Yes | FARMER |
| GET | /api/farmer/updates | Yes | FARMER |
| GET | /api/farmer/market-rates | Yes | FARMER |
| PUT | /api/farmer/profile | Yes | FARMER |
| GET | /api/agent/tasks | Yes | SHETSAHAKARI |
| POST | /api/agent/reports | Yes | SHETSAHAKARI |
| GET | /api/agent/reports | Yes | SHETSAHAKARI |
| GET | /api/admin/dashboard | Yes | ADMIN |
| GET | /api/admin/reports | Yes | ADMIN |
| POST | /api/admin/reports/{id}/approve | Yes | ADMIN |
| POST | /api/admin/reports/{id}/reject | Yes | ADMIN |
| POST | /api/admin/agents/{id}/approve | Yes | ADMIN |
| PUT | /api/admin/agents/{id}/territory | Yes | ADMIN |
| GET | /api/notifications | Yes | Any |

## Development OTP

Set `OTP_DEV_CODE=123456` in `.env`. Any mobile number will work with this OTP code.

## Switching from Spring Boot

The Rust backend is a drop-in replacement. The React frontend connects to `http://localhost:8080` by default (set via `VITE_API_URL`). No frontend changes needed.
