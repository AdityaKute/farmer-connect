# Flutter Navigation & Strict One-Way Routing (`mobile/`)

All navigation is controlled by a single `GoRouter` `redirect` guard in `mobile/lib/app/router.dart` listening to `AuthStore` and `AppSettingsController`, paired with Android `PopScope` guards on `AppShell` and `AdminShell`.

## State Machine & Guards

```
[No language] ──> /language
   │ (language selected)
   ▼
[No session]  ──> /login  ◄──────────────────────────────────────────┐
   │                 │ (403 ACCOUNT_SUSPENDED)                       │
   │                 ▼                                               │
   │          [Suspended Banner + Call CTA]                          │
   │ (OTP verified / session restored)                               │ (Logout or 401 session expired)
   ├──(role == FARMER & onboarding_completed == false)──> /onboarding│
   │                                                          │      │
   ├──(role == FARMER & onboarded)───────────────────> /farmer/* ────┤
   │                                                                 │
   └──(role == ADMIN)────────────────────────────────> /admin/*  ────┘
```

1. **Public Exceptions**: `/contact` and `/contact-us` are always reachable (even unauthenticated or before/after suspension).
2. **One-Way Transitions**: Once authenticated and onboarded, `/language`, `/login`, `/register`, and `/onboarding` redirect strictly forward to `/farmer/dashboard` or `/admin/dashboard`.
3. **Role Isolation**: `FARMER` requests to `/admin/*` redirect to `/farmer/dashboard`; `ADMIN` requests to `/farmer/*` redirect to `/admin/dashboard`.
4. **401 Session Expiry**: `DioClient` clears `TokenStorage` on unrefreshable `401` and notifies `AuthStore._handleExpired()`, which sets `sessionExpiredNotice = true` and redirects to `/login` with the localized `"Your session expired. Please sign in again."` notice.
5. **Android Back (`PopScope`)**: Back from `/farmer/dashboard` or `/admin/dashboard` exits cleanly; back from secondary tabs returns to role home (`/farmer/dashboard` or `/admin/dashboard`). Unknown URLs render `errorBuilder` with a localized Not-Found page and Go Home button.
