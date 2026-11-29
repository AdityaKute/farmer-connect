# Pinned Dependencies & Licences — Farmer Connect

## 1. Flutter Mobile (`mobile/pubspec.yaml`)

Third-party animation and shimmer packages (`shimmer`, `flutter_animate`, `lottie`, `rive`) are explicitly excluded; motion uses Flutter's native `AnimationController`, `AnimatedSwitcher`, `Hero`, and `CustomTransitionPage`.

| Package | Pinned Version | Purpose | Licence |
|---|---|---|---|
| `go_router` | `14.8.1` | Declarative routing, tab shell, custom page transitions | BSD-3-Clause |
| `dio` | `5.11.1` | HTTP client, interceptors, bounded GET retry, cancellation | MIT |
| `flutter_secure_storage` | `9.2.4` | OS Keychain (iOS) / Keystore (Android) JWT & preference storage | BSD-3-Clause |
| `flutter_localizations` | Flutter SDK (`3.50.1`) | Base locale & directionality delegates (`mr`, `en`) | BSD-3-Clause |
| `intl` | `0.20.3` | Date/number formatting & ARB codegen | BSD-3-Clause |
| `cached_network_image` | `3.4.1` | Disk-cached update detail images (images only) | MIT |
| `fl_chart` | `0.69.2` | 7d / 30d market price trend chart | MIT |
| `url_launcher` | `6.3.3` | Native `tel:` helpline call launching from Support & Suspended banner | BSD-3-Clause |
| `material_ui` | `1.11.1` | Material 3 widgets on Flutter 3.50+ without SDK deprecation warnings | BSD-3-Clause |
| `cupertino_ui` | `1.1.7` | Cupertino localization delegate support for Marathi/English | BSD-3-Clause |
| `flutter_lints` (dev) | `5.0.0` | Static analysis rules | BSD-3-Clause |

## 2. React Web (`package.json`)

| Package | Spec | Purpose | Licence |
|---|---|---|---|
| `react` / `react-dom` | `^19.0.0` | Core React 19 web runtime | MIT |
| `react-router-dom` | `^7.18.6` | Client routing + lazy-loaded admin boundary | MIT |
| `gsap` | `^3.12.7` | Web choreography, staggers, numeric count-up, `matchMedia` | GSAP Standard "No Charge" License |
| `@gsap/react` | `^2.1.2` | `useGSAP()` lifecycle hook & automatic cleanup | MIT |
| `@fontsource/hind` | `^5.2.5` | Offline bundled Devanagari font | SIL OFL-1.1 / MIT |
| `@fontsource/manrope` | `^5.2.5` | Offline bundled Latin UI font | SIL OFL-1.1 / MIT |
| `tailwindcss` / `@tailwindcss/vite` | `^4.0.0` | Utility styling via Vite plugin | MIT |

## 3. Rust API (`rust-backend/Cargo.toml`)

| Crate | Version | Purpose | Licence |
|---|---|---|---|
| `axum` | `0.7` | HTTP routing & extractors | MIT |
| `tokio` | `1` | Async runtime | MIT |
| `tower-http` | `0.5` | CORS, HTTP tracing, request ID propagation | MIT |
| `serde` / `serde_json` | `1` | JSON contract serialization | MIT OR Apache-2.0 |
| `jsonwebtoken` | `9` | HS256 JWT signing and verification | MIT |
| `sqlx` | `0.8` | PostgreSQL async connection pool & queries | MIT OR Apache-2.0 |
| `uuid` | `1` | UUID v4 identifiers | Apache-2.0 OR MIT |
| `chrono` | `0.4` | UTC timestamps | MIT OR Apache-2.0 |
| `anyhow` / `thiserror` | `1` | Error handling | MIT OR Apache-2.0 |
| `tracing` / `tracing-subscriber` | `0.1` / `0.3` | Structured logging | MIT |
| `dotenvy` | `0.15` | `.env` configuration loader | MIT |
| `rand` | `0.8` | Random helpers | MIT OR Apache-2.0 |
| `bcrypt` | `0.15` | OTP verification hash storage | MIT |
| `hmac` / `sha2` / `hex` | `0.12` / `0.10` / `0.4` | Payment webhook HMAC-SHA256 signature verification | MIT OR Apache-2.0 |
| `reqwest` | `0.12` | Outbound TLS HTTP client (weather, AI, payment gateway) | MIT OR Apache-2.0 |
