# Web UI Component Licences & Provenance

## `@21st-dev/cli` Registry Check

During execution, `npx --yes @21st-dev/cli` reported:

```text
Not signed in. Run 21st login or set TWENTYFIRST_TOKEN.
```

Because no authenticated `TWENTYFIRST_TOKEN` session was configured in this offline environment, no hosted third-party 21st.dev snippets were copied or installed into `src/`.

## Project UI Primitives (`src/`)

All web primitives, cards, badges, bottom sheets, skeletons, icons, and modals live directly inside this repository under the project's own source tree with zero external UI kit lock-in:

| Component / Module | Path | Provenance | Licence |
|---|---|---|---|
| `Logo`, `Card`, `Badge`, `SectionTitle`, `SkeletonBox`, `EmptyState`, `ErrorState`, `Toast`, `BottomSheet`, `ConfirmDialog` | `src/components/ui.tsx` | In-repo bespoke primitives refactored to CSS tokens, `Escape` key handling, and confirmation prompts for destructive admin/farmer actions | Project MIT |
| `Icon` SVG set | `src/components/AppIcons.tsx` | In-repo 24px outline SVGs (excluding standalone leaf branding) | Project MIT |
| `LoginView` | `LoginView.tsx`, `login.css` | In-repo accessible two-step mobile/OTP card | Project MIT |
| `usePageEntrance`, `useCountUpValue` | `src/motion/useGsap.ts` | GSAP `@gsap/react` `useGSAP()` wrapper respecting `ReducedMotionContext` & `prefers-reduced-motion` | Project MIT (wraps GSAP Standard "No Charge" License) |
