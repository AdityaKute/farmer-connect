# Phase 1 Architecture

## Runtime

```text
Browser / React + Vite
  -> Spring Boot REST API
  -> PostgreSQL 16
  -> Redis
  -> S3-compatible object storage (MinIO locally)
```

## Modules

- `src/`: React/Vite frontend
- `backend/`: Spring Boot API
- `backend/src/main/resources/db/migration/`: PostgreSQL Flyway migrations
- `src/i18n/`: typed Marathi and English string catalogs
- `docs/`: implementation plans and architecture decisions

## Environment profiles

- Default/H2: local development and tests; Hibernate maintains the legacy H2 schema.
- `postgres`: enables Flyway migrations and PostgreSQL datasource settings.
- `prod`: disables H2 console and reduces SQL logging; production deployments should combine `postgres,prod`.
- `demo`: explicitly enables the demo fixture seeder. It must not be used outside development/test.

## Phase 1 data foundation

The V1 PostgreSQL migration creates identity, geography, crop, market, market-price, report-type and system-setting foundations. Reference data is limited to Maharashtra geography, key crops and report categories.

## Future boundaries

The full implementation is to add modular auth, farmer, agent, market, report, content, AI and admin services behind typed DTO boundaries. Controllers remain thin and business logic remains in services.
