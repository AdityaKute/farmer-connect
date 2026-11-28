# Farmer Connect

Farmer Connect is a responsive agricultural information platform for farmers, ShetSahakaris (field agents), and administrators.

## Development stack

- React 19, Vite 8, TypeScript, Tailwind CSS
- Spring Boot 3, Spring Security, Spring Data JPA
- H2 for development; PostgreSQL/MySQL-compatible JPA configuration

## Local setup

```powershell
npm install
npm run dev
```

Start the API:

```powershell
cd backend
<maven-home>\bin\mvn.cmd spring-boot:run
```

The frontend runs on port 8443. The API runs on port 8080.

## Docker foundation

```powershell
docker compose up --build
```

This starts PostgreSQL, Redis, MinIO, the API and the web frontend. PostgreSQL data and MinIO object data are retained in named volumes.

## Seed development accounts

| Role | Mobile | Development OTP |
|---|---|---|
| Farmer | 9876543210 | 123456 |
| ShetSahakari | 9876543211 | 123456 |
| Admin | 9876543212 | 123456 |
