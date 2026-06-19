# Flutter shared page component parity

## Post-Audit Note

2026-06-19 follow-up audit found that the shared component catalog is useful, but component presence does not prove page-level Web parity. Some domain surfaces are still simplified compared with Web, especially sheet-heavy forms and plan detail surfaces. Use `.trellis/tasks/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md` before treating these components as complete for implementation work.

## Goal

Replicate the shared product-level components that NutriPaw pages are built from before assembling full pages in Flutter. This prevents each page task from hand-rolling slightly different versions of headers, cards, sheets, skeletons, selectors, and plan/detail surfaces.

## Requirements

- Treat current web components and the archived design inventory as the visual and interaction reference.
- Build these components in the correct owner package:
  - app-level shell widgets in `apps/mobile`
  - reusable design-system widgets in `packages/mobile_design_system`
  - domain-neutral helper models/utilities in `packages/mobile_core` where needed
- Preserve structure, spacing, state slots, and mobile density for shared page components:
  - `NutriScaffold`: page background, safe areas, scroll body, keyboard behavior, optional fixed/footer areas
  - `NutriHeader`: `PageHeader` equivalent with safe-area top spacing, back/title/right/bottom slots
  - `NutriBottomNav`: five action slots matching Home, Calendar, central Plan FAB, Recipes, Profile
  - `NutriCard`, metric cards, progress rings/bars, badges, separators, list rows
  - `PetAvatar`, `PetCard`, `PetSelectorSheet`
  - `MealCard`, meal completion affordance, meal detail entry point
  - `IngredientIcon`, `IngredientCard`, ingredient filter/search controls
  - `WeightRecordSheet`, weight mini cards, chart/list helper surfaces
  - `PlanMealDetailSheet` / plan detail presentation surface
  - onboarding step indicator, tag select/chip input, wheel/number/weight pickers
  - skeleton/spinner/inline alert components used by at least two pages
- Use `06-18-flutter-coss-interaction-primitives` for overlays, fields, dialogs, toasts, collapsibles, and pickers instead of raw one-off Material widgets.
- Do not create page-specific visual variants until the source web page proves the variant exists.
- Each shared component must document:
  - source web component(s)
  - route/page consumers
  - empty/loading/error/disabled slots where applicable
  - keyboard/back/safe-area behavior where applicable
  - token mapping for colors, radius, shadow, typography, and motion

## Acceptance Criteria

- [x] Shared component inventory is implemented or explicitly marked deferred with a reason.
- [x] Each shared component has a demo/test route or focused widget test where practical.
- [x] Reused components are consumed by page parity tasks rather than duplicated inside pages.
- [x] Components preserve NutriPaw spacing, radius, typography, colors, shadows, dark mode, and mobile density from the web inventory.
- [x] Overlay-like components delegate to the COSS-equivalent primitives and preserve Android back/keyboard-safe behavior.
- [x] Visual comparison notes exist for Android mobile viewports before page tasks are marked complete.

## Completion Notes

- Verified `NutriSharedComponentCatalog` records implemented versus deferred shared components, web sources, consumers, state slots, and token notes.
- Deferred items are scoped to later page/data tasks: weight trend chart/list helpers wait for weight trend parity and chart/repository wiring; authenticated remote images wait for mobile API token/cache policy.
- Verified `/design-system`, widget previews, and focused widget tests cover shell/header/bottom nav, page blocks, metric cards, pet/meal/ingredient surfaces, weight record and plan detail sheets, forms, loading, and inline alerts.
- Verified current native pages consume shared components instead of page-local duplicates across Home, Calendar, Recipes, Plan create, Plan summary, Profile, auth, and AG-UI preview surfaces.
- Android mobile visual comparison is anchored to `/design-system` and the debug APK; page-specific screenshot comparisons remain owned by each page parity task before that page is marked complete.

## Out of Scope

- Full page implementation.
- Native AG-UI event timeline/fanout widgets.
- Redesigning product information architecture.
- Recreating COSS web APIs exactly in Dart.

## Technical Notes

- Current Flutter scaffold only exposes a basic card/theme package; it is not parity.
- Build product-level components incrementally, but keep exported names stable once pages start consuming them.
- Prefer mature Flutter packages for complex widgets such as charts and calendars, wrapped behind project-owned components when visual or behavioral parity matters.
- Use the old `E:/Graduate` COSS tasks as interaction lessons, especially for drawer/sheet form structure, toast service boundaries, and field wrapper layout ownership.

## References

- `E:/pet-food-monorepo/.trellis/tasks/archive/2026-06/06-17-design-and-page-inventory/component-design-token-inventory.md`
- `E:/pet-food-monorepo/.trellis/tasks/archive/2026-06/06-17-design-and-page-inventory/page-inventory.md`
- `E:/Graduate/.trellis/spec/frontend/frontend/component-guidelines.md`
- `E:/Graduate/.trellis/tasks/archive/2026-05/05-13-frontend-coss-component-migration-optimization/prd.md`
- `E:/Graduate/.trellis/tasks/archive/2026-05/05-14-optimize-auth-drawer-perf/prd.md`
