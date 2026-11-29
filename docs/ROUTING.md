# Authentication and routing

The router owns all route authorization and deep-link redirects.

```mermaid
stateDiagram-v2
    [*] --> Language: first run / no language selected
    Language --> Login: choose Marathi or English
    Login --> ContactUs: request support
    ContactUs --> Login: return
    Login --> OTP: request OTP
    OTP --> Onboarding: verified farmer needs onboarding
    OTP --> FarmerHome: verified onboarded farmer
    Onboarding --> FarmerHome: required profile fields saved
    FarmerHome --> FarmerScreens: navigate within farmer role
    FarmerScreens --> FarmerHome: Android back from a tab
    FarmerHome --> Login: logout or expired session
```

## Redirect rules

- Before a language is selected, all routes except `/language` redirect there.
- Without an authenticated farmer session, `/language`, `/login`, and `/contact` are reachable. Other paths redirect to `/login`.
- `/contact` (also available as `/contact-us`) is reachable by signed-in and signed-out users after language selection.
- An authenticated farmer with pending registration or incomplete profile fields is routed to `/register`; deep links cannot skip onboarding.
- An onboarded farmer is redirected from `/language`, `/login`, and `/register` to `/farmer/dashboard`.
- A farmer opening an `/admin/*` path is redirected to the farmer dashboard.
- Unknown paths show a localized not-found page with a button back to the farmer home or login.
- Session expiry clears the auth store; the router then redirects protected routes to login.

Onboarding completion is read from the server's `onboarding_completed` field when present. Until that field is available, the client treats missing required profile data or a generated `User <suffix>` name as incomplete.
