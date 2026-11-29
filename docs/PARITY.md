# React-to-Flutter Feature Parity (`docs/PARITY.md`)

React files under `src/` are **retained** in this release under the React Removal Rule because four React screens still expose secondary desktop/web elements not yet ported 1-to-1 to Flutter. Every discrepancy below is listed honestly.

| React Screen (`src/`) | Flutter Target (`mobile/lib/`) | Same Elements | Same Actions Working | Same Data Source | Same Language | Status |
|---|---|---|---|---|---|---|
| `LanguageSelect.tsx` | `LanguageSelectScreen` | Pass | Pass | Local storage / prefs | Pass | **Pass** |
| `LoginPage.tsx` + `LoginView.tsx` | `LoginScreen` | Pass (+ Suspended banner, Contact CTA) | Pass | `/api/auth/otp/{request,verify}` | Pass | **Pass** |
| `FarmerRegister.tsx` | `OnboardingScreen` (7 single-question dialogs) | Improved (7 sequential dialogs vs 3-step form) | Pass (`PATCH /api/farmer/profile`) | `/api/locations`, `/api/farmer/profile` | Pass | **Pass** |
| `FarmerDashboard.tsx` | `DashboardScreen` | **Fail** (missing quick `"My Village"` picker modal in header) | Partial (village edited via Profile instead) | `/api/farmer/dashboard`, `/api/weather/current` | Pass | **Fail** |
| `FarmerMarket.tsx` | `MarketScreen` + `MarketDetailScreen` | Pass | Pass | `/api/farmer/market-rates`, `/history` | Pass (`name_mr`/`name_en`) | **Pass** |
| `FarmerUpdates.tsx` | `UpdatesScreen` + `UpdateDetailScreen` | Pass | Pass | `/api/farmer/updates`, `/:id` | Pass | **Pass** |
| `FarmerAi.tsx` | `FarmAiScreen` | Pass | Pass | `/api/ai/conversations*` | Pass | **Pass** |
| `FarmerPolls.tsx` | `PollsScreen` | Pass | Pass | `/api/farmer/polls`, `/vote` | Pass | **Pass** |
| `FarmerFundraising.tsx` | `FundraisingScreen` + `CampaignDetailScreen` | Pass | Pass | `/api/farmer/campaigns`, `/api/campaigns/*` | Pass | **Pass** |
| `FarmerProfile.tsx` | `ProfileScreen` | **Fail** (missing `Notification Settings` checkboxes modal & `Export JSON`) | Partial (`Edit`, `Language`, `Reduced Motion`, `Logout` pass) | `/api/farmer/profile`, `/api/auth/logout` | Pass | **Fail** |
| `AdminDashboard.tsx` | `AdminDashboardScreen` | **Fail** (missing From/To date filters, `Export CSV` download, `District Coverage` KPI) | Partial (navigation to queue passes) | `/api/admin/dashboard` | Pass | **Fail** |
| `AdminManagement.tsx` (Users, Reports, Markets, Content, Settings) | `AdminManagementScreen` inside `AdminShell` | **Fail** (missing user `View` detail modal and `ConfirmDialog` on Suspend/Delete/Unpublish/Close) | Pass (approve, reject reason, market/content/poll CRUD, settings PUT work) | `/api/admin/*` | Pass | **Fail** |
| `NotFound.tsx` | `GoRouter.errorBuilder` | Pass | Pass | Client route fallback | Pass | **Pass** |

## Summary of Retaining Decision
Because `FarmerDashboard`, `FarmerProfile`, `AdminDashboard`, and `AdminManagement` have failing parity rows above (`My Village` header picker, `Notification Preferences` modal, `Export My Data JSON`, `Date-filtered Export CSV`, `District Coverage` KPI, user `View` modal, and destructive-action confirmation dialogs), `src/**/*.tsx`, `index.html`, and `vite.config.ts` were **not deleted**.
