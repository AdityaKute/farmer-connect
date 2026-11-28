# Farmer Connect API

Base URL: `http://localhost:8080`

## Authentication
- `POST /api/auth/otp/request`
- `POST /api/auth/otp/verify`
- `POST /api/auth/logout`

## Locations
- `GET /api/locations`
- `GET /api/locations/{id}/markets`

## Farmer
- `GET /api/farmer/dashboard`
- `GET /api/farmer/updates`
- `GET /api/farmer/market-rates`
- `PUT /api/farmer/profile`

## ShetSahakari
- `GET /api/agent/tasks`
- `POST /api/agent/reports`
- `GET /api/agent/reports`

## Admin
- `GET /api/admin/dashboard`
- `GET /api/admin/reports`
- `POST /api/admin/reports/{id}/approve`
- `POST /api/admin/reports/{id}/reject`
- `POST /api/admin/agents/{id}/approve`
- `PUT /api/admin/agents/{id}/territory`

Authentication uses a bearer JWT. Development OTP is configurable and defaults to `123456`.
