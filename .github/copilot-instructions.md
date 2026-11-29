# Farmer Connect — GitHub Copilot Instructions (Flutter + Rust)

## Architecture
- **Backend (`rust-backend/`)**: Rust + Axum 0.7 + SQLx 0.7 + PostgreSQL 16 + JWT (`jsonwebtoken`), listening on `:8080`.
- **Frontend (`mobile/`)**: Flutter (Dart 3.4+) + Riverpod + GoRouter + Dio, targeting Android, iOS, and Web.
- **Prompts (`documentation/copilot-prompts/`)**: Sequential Flutter implementation prompts (`FC-P00`–`FC-P33`).

## Mandatory Rules
1. **API Parity**: All endpoints must match `API_DOCUMENTATION.md` and `rust-backend/src/routes/`.
2. **Design Tokens**: Use `AppTokens` (`#15452E`, `#1E5E3A`, `#277D49`, `#F6F7F3`, `#5F6C65`, `#8A5A0F`, `#172720`).
3. **Typography & Accessibility**: Minimum body text `14.0`, minimum caption `12.0`, minimum touch target `48dp`, and respect `MediaQuery.disableAnimationsOf(context)`.
4. **Localization**: Support Marathi (`mr`, default) and English (`en`); preserve all Marathi agricultural terminology accurately.
5. **No Stub Crashes**: Never leave `todo!()` in Rust or `UnimplementedError()` in Dart.
6. **Verification**: Run `cargo fmt --check`, `cargo clippy -- -D warnings`, `cargo test` in `rust-backend/`, and `flutter analyze`, `flutter test` in `mobile/`.
