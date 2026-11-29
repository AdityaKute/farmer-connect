# Bundled Fonts & Licences — Farmer Connect

All fonts are bundled locally in both the Flutter mobile application (`mobile/`) and React web application (`src/`) so **zero runtime font CDN requests** (`fonts.googleapis.com` / `fonts.gstatic.com`) are made.

## Selected Families

| Role | Family | Weights Bundled | Script Coverage | Licence |
|---|---|---|---|---|
| Devanagari (Marathi primary) | **Hind** | 400 (Regular), 600 (SemiBold), 700 (Bold) | Devanagari + Latin | SIL Open Font License 1.1 (`OFL-1.1`) |
| Latin (UI & Numerals) | **Manrope** | 400, 600, 700, 800 (Variable on mobile; discrete WOFF2 subsets on web) | Latin + `₹` Rupee numeral clarity | SIL Open Font License 1.1 (`OFL-1.1`) |

## Typography Tokens (`design/tokens.json`)

- **Scale (`sp` / `px`)**: caption `12`, body `16`, title `18`, heading `22`, display `28`.
- **Line heights**: Marathi (`Devanagari`) `1.55` (>= `1.5` requirement for conjuncts & vowel matras), Latin `1.45`.
- **Spacing**: 4-point grid (`4`, `8`, `12`, `16`, `20`, `24`, `32`).
- **Minimum Touch Targets**: `48 dp` on Flutter mobile, `44 px` on React web.

## Bundling Paths

- **Flutter (`mobile/`)**:
  - `mobile/assets/fonts/Hind-Regular.ttf`
  - `mobile/assets/fonts/Hind-SemiBold.ttf`
  - `mobile/assets/fonts/Hind-Bold.ttf`
  - `mobile/assets/fonts/Manrope-Variable.ttf`
  - Registered in `mobile/pubspec.yaml` and wired through `mobile/lib/core/design/tokens.g.dart` and `mobile/lib/core/design/typography.dart`.
- **React Web (`src/`)**:
  - `@fontsource/hind` (`400.css`, `600.css`, `700.css`) and `@fontsource/manrope` (`400.css`, `600.css`, `700.css`, `800.css`) imported in `src/main.tsx` and emitted into static local `dist/assets/*.woff2` chunks by Vite.
