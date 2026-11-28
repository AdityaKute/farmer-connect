# Architecture Decisions

## ADR-001: Retain the existing Spring Boot backend

- Decision: use Spring Boot 3 with Java 21 instead of replacing it with NestJS.
- Reason: the repository already contains a complete Spring backend and Maven build.
- Consequence: later implementation should follow Spring modules and JPA repositories, with OpenAPI and Spring Security.

## ADR-002: PostgreSQL with Flyway

- Decision: use PostgreSQL for production and H2 for rapid local development.
- Reason: PostgreSQL provides JSONB, full-text search, sequencing and production-grade constraints.
- Consequence: environment-specific Spring profiles select the datasource and migration behavior.

## ADR-003: i18n module

- Decision: use a small typed i18n module during foundation, then migrate components one screen at a time.
- Reason: no i18n dependency is currently present and this avoids a UI redesign or behavior change.
- Consequence: non-UI extraction starts with shared navigation and common labels; hardcoded text removal continues in later phases.
