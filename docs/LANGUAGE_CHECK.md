# Language Verification & Allowlist

All user-facing copy in `mobile/` is externalized in `mobile/lib/core/l10n/app_mr.arb` and `mobile/lib/core/l10n/app_en.arb`, verified during `flutter gen-l10n` (`untranslated-messages-file: build/untranslated_messages.txt`) and `dart scripts/check_language.dart`.

## Allowlisted Cross-Locale Tokens (App-Wide)
The automated checker (`scripts/check_language.dart`) fails on any mismatched ARB key, untranslated message, Latin character in `app_mr.arb`, Devanagari character in `app_en.arb`, Latin digit outside placeholders in `app_mr.arb`, or hardcoded `Text('...')` / `label: '...'` UI literal in `mobile/lib/features/` and `mobile/lib/shared/`.

Only these exact domain tokens and format primitives are allowlisted in Marathi copy:
- Brand / product name: `Farmer Connect`
- Messaging & verification abbreviations: `SMS`, `OTP`
- Agricultural mandi acronym: `APMC`
- Unit / currency / country code primitives: `kg`, `₹`, `+91`
- Full `http://` / `https://` URLs inside message strings

## Script & Digit Formatting Rules
- **Locale `mr` (`mr_IN`)**: Devanagari script exclusively, Devanagari digits (`०–९`), Indian rupee grouping (`₹४,८६०`).
- **Locale `en` (`en_IN`)**: Latin script exclusively, ASCII digits (`0–9`), Indian rupee grouping (`₹4,860`).
- **Bilingual Server Content & Catalog Lookups**: Market crops (`name_mr` / `name_en`), APMC names (`market_name_mr` / `market_name_en`), update categories/titles, districts, talukas, crops, and irrigation types render strictly in the active language via `FarmerCatalog`, `MarketRateItem`, and `UpdateItem`.
- **Error Handling**: All API error codes map in `ApiError.localizedMessage(isMarathi: ...)` without displaying raw backend text.
