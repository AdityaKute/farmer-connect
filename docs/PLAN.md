# Phase 1 Plan

## Repository decisions

- Keep the existing React/Vite frontend and Spring Boot backend; the specification's Node/NestJS stack is an override, not a migration requirement.
- Keep the existing `src` frontend root and `backend` module until the monorepo boundary is introduced in a later phase.
- Use PostgreSQL for production, H2 for local development, Flyway migrations for production schema changes, and Spring Profiles for environment-specific configuration.

## Phase 1 files

- `docs/DECISIONS.md`
- `docs/ARCHITECTURE.md`
- `src/i18n/index.ts`
- `src/i18n/mr.ts`
- `src/i18n/en.ts`
- `backend/src/main/resources/db/migration/V1__foundation.sql`
- `backend/src/main/resources/application-postgres.yml`
- `backend/src/main/resources/application-prod.yml`
- `backend/pom.xml`
- `Dockerfile.frontend`
- `Dockerfile.backend`
- `docker-compose.yml`
- `.env.example`
- `.github/workflows/ci.yml`
- `backend/src/test/...` baseline additions

## Phase 1 acceptance

- The project builds in a clean local checkout.
- Docker Compose starts PostgreSQL, Redis, MinIO, API and web services.
- Flyway creates the PostgreSQL foundation schema.
- Reference seeds do not contain demo users or market observations.
- Marathi and English UI strings are available from a typed i18n module.
- Lint, typecheck and the backend test suite pass.
