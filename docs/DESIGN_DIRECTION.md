# Design Direction — Farmer Connect

## 1. Visual Identity & Colour Roles

Built strictly upon the project's established agrarian palette via [`design/tokens.json`](../design/tokens.json) and [`src/styles/tokens.css`](../src/styles/tokens.css), with all foreground pairings verified to **>= 4.5:1 WCAG AA**:

| Token | Value (Light) | Value (Dark) | Role |
|---|---|---|---|
| `--green-900` | `#15452E` | `#0E2D1E` | Farmer navigation shell & high-contrast header surface |
| `--green-800` | `#1E5E3A` | `#17462C` | Hover emphasis & weather hero surface |
| `--green-700` | `#277D49` | `#349A5E` | Primary CTAs, active tabs, positive price deltas |
| `--green-100` / `--green-50` | `#DFF2E6` / `#EFF8F2` | `#1D3C2B` / `#14291E` | Selected option fills, unread notification surface |
| `--earth` | `#7A5A34` | `#B99162` | Secondary agricultural accents |
| `--bg` | `#F6F7F3` | `#0E1713` | Canvas background |
| `--white` / `--surface` | `#FFFFFF` | `#16221C` | Elevated card & table container background |
| `--ink` | `#17231D` | `#EEF4EF` | Primary headings & body copy |
| `--muted` | `#5B6861` (`5.43:1` on `--bg`) | `#A3B4AA` | Labels, metadata, captions |
| `--line` | `#DDE5DF` | `#2B3C33` | 1px hairline card & table dividers |
| `--amber-text` / `--red` / `--blue` | `#8A5A0F` / `#B83B32` / `#366996` | `#F4C973` / `#E37067` / `#72A8D8` | Semantic warning/pending, error/urgent, info states |

## 2. Typography & Scale

- **Devanagari (default Marathi)**: `Hind` (weights 400, 600, 700, locally bundled via `@fontsource/hind`) with generous line height `--lh-marathi: 1.55`.
- **Latin & Numerals**: `Manrope` (weights 400–800 via `@fontsource/manrope`) for crisp tabular numerals and `₹` Indian digit grouping.
- **Scale**: Caption `12px`, Body `16px`, Title `18px`, Heading `22px`, Display `28px`.

## 3. Spacing, Radii, Elevation & Touch Targets

- **Grid**: 4px base (`4, 8, 12, 16, 20, 24, 32`).
- **Radii**: `8px` controls/inputs, `12px` cards/modals, `16px` heroes, `999px` chips & badges.
- **Elevation**: Flat bordered surfaces (`1px solid var(--line)`) with subtle ambient shadows only on floating modals, popovers, and toasts.
- **Targets**: All interactive controls meet minimum `44px` height/width (`48px` primary buttons) with visible `2px solid var(--green-700)` `:focus-visible` outlines. Zero overlapping text down to `360px` mobile width; admin tables collapse into structured vertical cards below `768px`.

## 4. State Design & Motion System

Every list/resource implements distinct visual states:
1. **Loading**: Content-matched `.skeleton-box` placeholders (`SkeletonBox`).
2. **Empty**: Centered icon container, plain explanation, and reset/retry CTA (`EmptyState`).
3. **Error / Offline**: Semantic danger/warning surface with localized `ApiError` copy and retry action (`ErrorState`).
4. **Not Configured**: Explicit, non-deceptive banner/card when `WEATHER_API_KEY`, `AI_API_KEY`, or `PAYMENT_KEY_SECRET` is unset.
5. **Destructive Confirmation**: `ConfirmDialog` modal requiring explicit confirmation before suspend, reject, delete, or unpublish actions.

**Motion (`src/motion/tokens.ts` + `src/motion/useGsap.ts`)**:
- `fast`: `150ms`, `standard`: `240ms`, `emphasis`: `360ms`, `stagger`: `30ms` (max 8 items on first viewport).
- Total screen entrance never blocks interaction (`<= 400ms`).
- `gsap.matchMedia()` + in-app `ReducedMotionContext` immediately remove transforms and cap opacity fades at `80ms` when `(prefers-reduced-motion: reduce)` or user setting is enabled.
