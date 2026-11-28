# Database Documentation

## Runtime database

PostgreSQL is the only supported runtime database. Flyway migration `V1__foundation.sql`
is the baseline and Hibernate runs in validation mode.

## Core tables

- `app_users`: UUID user records for farmers, ShetSahakaris and administrators
- `states`, `districts`, `talukas`, `villages`: geography hierarchy
- `crops`, `markets`, `market_prices`: market reference data
- `agricultural_reports`: submitted and verified agricultural information
- `notifications`: in-app recipient notifications
- `audit_logs`: actor and entity audit records

Database credentials and JWT secrets must be supplied through environment variables.
