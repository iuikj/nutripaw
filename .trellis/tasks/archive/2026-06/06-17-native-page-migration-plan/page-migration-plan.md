# Native Flutter Page Migration Order

## Boundary

Native Flutter owns shell/auth, main tabs, protected secondary flows, and the legacy `/planning` generation preview. AG-UI detailed generation stays behind the WebView bridge at `/planning/detailed` until a dedicated migration task is approved.

## Order

1. Interaction primitives: toasts, sheets, dialogs, fields, pickers, menus, disclosure, skeletons.
2. Shared product components: pet cards, meal cards, ingredient rows, metric cards, progress bars, inline alerts, step indicators, plan detail sheets.
3. Shell and auth: root toast host, protected/previewable route gates, auth drawer, login route, bottom navigation.
4. Main tabs: `/`, `/calendar`, `/plan/create`, `/plan/summary`, `/recipes`, `/profile`.
5. Protected secondary flows: `/onboarding/step1`, `/onboarding/step2`, `/onboarding/step3`, `/profile/edit`, `/pet/edit/:id`, `/pet/:id/weight`, `/dashboard/daily`, plan detail sheets.
6. Legacy generation flow: `/planning` native loading/progress/cancel handoff, with `/planning/detailed` WebView preserved for AG-UI.

## First-Wave Dependencies

| Page / Surface | State + ViewModel | Repository / API | Components | Acceptance Focus |
| --- | --- | --- | --- | --- |
| `/` | `homeViewModelProvider` | pet, nutrition, meal summaries | metric cards, meal cards, pet selector | loading/error/empty/data, plan CTA behavior |
| `/calendar` | `calendarViewModelProvider` | calendar days, todo list | calendar grid, todo rows, badges | month/date selection, empty day states |
| `/plan/create` | `planCreateViewModelProvider` | pets, plan handoff | forms, pickers, tag input | validation, generation route handoff |
| `/plan/summary` | `planSummaryViewModelProvider` | diet plan detail/save | plan day cards, plan detail sheet | preview/save states, nutrition sheet |
| `/recipes` | `recipesViewModelProvider` | ingredients, categories | filter bar, ingredient cards | search/category filtering and empty states |
| `/profile` | `profileViewModelProvider` | user, pets, preferences | profile card, pet card, confirm dialog | edit/delete entry points and logout |
| Secondary flows | feature-local flow ViewModels | user/pet/weight/meal endpoints | headers, fixed footers, pickers, image actions | fullscreen route placement, Android back, validation, sheets/dialogs/toasts |
| `/planning` | `planGenerationViewModelProvider` | plan preview handoff | progress, cancel dialog, notifications | generation progress, cancel, WebView handoff |

## Native vs WebView

- Native: all listed shell, tab, profile, pet, onboarding, dashboard, plan summary, and legacy planning shell pages.
- WebView: AG-UI detailed plan generation only, mounted at `/planning/detailed`.
- Handoff: native `/planning` can continue to `/planning/detailed`; WebView must not become a generic fallback for protected page placeholders.

## PR Slices

1. Primitives and design-system demos.
2. Shell/auth and protected route behavior.
3. Main tab pages with demo-backed ViewModels and route tests.
4. Secondary protected flows and plan detail sheets.
5. Legacy planning preview plus WebView route preservation.
6. Repository/API replacement for demo-backed page state when endpoint contracts stabilize.

## Per-Page Parity Checklist

Each page task must verify component inventory, state/API flow, interaction chain, visual tokens, loading/error/empty states, Android back behavior, keyboard-safe footers, and route restoration from path/query parameters.
