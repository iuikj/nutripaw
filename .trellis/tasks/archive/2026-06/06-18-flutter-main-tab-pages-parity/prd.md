# Flutter main tab pages parity

## Post-Audit Note

2026-06-19 follow-up audit found that the checked acceptance criteria below are too broad to be used as proof of faithful Web parity. The Flutter routes and shared primitives exist, but several pages still diverge from the Web UI structure, Chinese copy, sheet/form behavior, and visual hierarchy. Use `.trellis/tasks/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`, `.trellis/tasks/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`, and `.trellis/tasks/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md` as the current parity source of truth.

## Goal

Replicate the primary NutriPaw tab pages in native Flutter with matching layout, interaction logic, state flows, overlays, and visual design.

## Pages In Scope

- `/` Home
- `/calendar` Calendar
- `/recipes` Recipes
- `/plan/create` Create Plan
- `/plan/summary` Plan Summary
- `/profile` Profile

## Requirements

- Complete `06-18-flutter-toolchain-widget-previewer` before starting full page parity so reusable UI can be previewed and verified in isolation.
- Upgrade the tab shell to `StatefulShellRoute.indexedStack` before implementing main tab pages so each tab can preserve navigation and scroll state.
- Use the archived `page-inventory.md` matrix as the page-by-page contract.
- Use shared product components from `06-18-flutter-shared-page-components-parity`; do not duplicate component structures inside each page.
- Preserve route placement inside the bottom tab shell.
- Preserve unauthenticated preview states and auth prompts.
- Implement page-specific API/repository/ViewModel flows equivalent to web hooks/providers.
- Use `features/<name>/` layout with split `<name>_state.dart`, `<name>_view_model.dart`, and `<name>_page.dart` files.
- Use route IDs/query parameters for required navigation state; do not rely on `GoRouterState.extra` as the only source of detail-page identity.
- Keep DTOs behind repository boundaries and expose app/domain models or feature state to widgets.
- Replicate the current page structure and positions:
  - headers and safe-area spacing
  - pet selector/menu
  - cards, tabs, filters, sections, progress rings/bars, lists
  - bottom/floating actions and sticky areas
  - loading skeletons/spinners, empty states, error alerts
- Replicate interaction components:
  - sheets/drawers for todo, ingredient, pet selection, weight entry, plan details where used
  - stacked/collapsible toast feedback
  - confirm dialogs for destructive actions
  - collapsibles/expandable sections and calendar expansion
- Create Plan detailed generation handoff should open the AG-UI WebView island, not a native AG-UI page.
- For every page, create a parity checklist that maps:
  - web source components to Flutter components
  - web hooks/providers to Riverpod ViewModels/controllers
  - API/repository calls and optimistic update/rollback behavior
  - overlay/toast/dialog/collapsible interactions
  - layout positions, safe areas, fixed actions, and visual tokens

## Acceptance Criteria

- [x] Each page has a parity checklist comparing Flutter with the web route.
- [x] Toolchain/Widget Previewer setup is complete before page parity starts.
- [x] Bottom tab shell uses `StatefulShellRoute.indexedStack`.
- [x] Home matches pet selection, date/calendar preview, meal cards, weight entry, plan CTA, loading/error/empty behavior.
- [x] Calendar matches monthly calendar, todo CRUD sheet, todo completion, export/import entry behavior with deferred native calendar write clearly marked where needed.
- [x] Recipes matches saved plans and ingredient library tabs, filters, sheets, cards, and mutation toasts.
- [x] Create Plan matches pet selection, requirements input, no-pet state, AG-UI payload preparation, and WebView handoff.
- [x] Plan Summary matches route plan loading, generated plan rendering, save/apply behavior, empty/error states.
- [x] Profile matches user card, pet cards/actions, theme/logout/delete flows, and empty pets state.
- [x] No route is left as scaffold placeholder copy or a generic Material page.

## References

- `apps/web/src/pages/HomePage.jsx`
- `apps/web/src/pages/CalendarPage.jsx`
- `apps/web/src/pages/RecipesPage.jsx`
- `apps/web/src/pages/CreatePlan.jsx`
- `apps/web/src/pages/PlanSummary.jsx`
- `apps/web/src/pages/Profile.jsx`
- `E:/pet-food-monorepo/.trellis/tasks/archive/2026-06/06-17-design-and-page-inventory/page-inventory.md`
- `E:/pet-food-monorepo/.trellis/tasks/archive/2026-06/06-17-design-and-page-inventory/component-design-token-inventory.md`
