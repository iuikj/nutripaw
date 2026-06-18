# Flutter native base page parity

## Goal

Implement native Flutter parity for the existing non-AG-UI NutriPaw pages by replicating current page structure, element positions, interaction logic, state flows, overlays, and visual design.

## Requirements

- Do not treat this as a loose redesign. The target is structural and behavioral parity with `apps/web`.
- Use the archived inventory as the source of truth:
  - `06-17-design-and-page-inventory/page-inventory.md`
  - `06-17-design-and-page-inventory/component-design-token-inventory.md`
- Depend on `06-18-flutter-coss-interaction-primitives` for reusable overlay/form/toast/sheet primitives.
- Depend on `06-18-flutter-shared-page-components-parity` for product-level page building blocks before assembling full pages.
- Keep `/planning/detailed` and `/agui-test` WebView-first; do not block base page parity on native AG-UI.
- Migrate pages in implementation slices:
  - shared page components
  - app shell + auth parity
  - primary tab pages
  - secondary protected flows
  - legacy `/planning` generation flow
- For every page, replicate:
  - route and bottom-nav/fullscreen placement
  - top headers, safe-area spacing, body padding, card positions, sticky/fixed actions
  - loading, empty, error, retry, preview, and unauthenticated states
  - drawer/sheet/dialog/toast/collapsible behavior
  - Android back behavior
  - API/repository/ViewModel flow and optimistic update/rollback where present
  - visual tokens: fonts, radius, color, shadows, dark mode, motion density
- Build shared components first when two or more pages need the same structure.
- Do not mark a page complete while it still uses scaffold placeholder content from `apps/mobile/lib/main.dart`.
- For each implemented page or surface, keep a parity checklist that maps web source components, state hooks/providers, user interactions, overlays, toasts/dialogs, and visual token usage to Flutter equivalents.

## Acceptance Criteria

- [ ] The Flutter app no longer contains scaffold placeholder pages for the base flows.
- [ ] Main tab routes match the existing route structure: `/`, `/calendar`, `/recipes`, `/plan/create`, `/plan/summary`, `/profile`.
- [ ] Protected secondary routes match the existing route structure for onboarding/edit/weight/dashboard flows.
- [ ] Legacy `/planning` is either implemented natively with equivalent generation lifecycle or explicitly scheduled in its child task before base-page parity is considered complete.
- [ ] Screens are verified against the web source visually at Android mobile sizes.
- [ ] Sheets, toasts, confirm dialogs, collapsibles, pickers, and bottom nav behavior match the COSS-era web interactions.
- [ ] Each page has a traceable component/state/interaction parity checklist.
- [ ] `flutter analyze`, relevant tests, and `flutter build apk --debug` pass.

## Subtasks

- `06-18-flutter-shared-page-components-parity`: shared product components such as scaffold/header/bottom nav/cards/list rows/selectors/sheets/skeletons.
- `06-18-flutter-shell-auth-parity`: app shell, bottom nav, auth guards, restricted previews, auth drawer/page, back behavior.
- `06-18-flutter-main-tab-pages-parity`: Home, Calendar, Recipes, Create Plan, Plan Summary, Profile.
- `06-18-flutter-secondary-flow-pages-parity`: onboarding, profile edit, pet edit, weight trend, daily dashboard, plan detail sheets.
- `06-18-flutter-legacy-planning-flow-parity`: legacy `/planning` progress/SSE/cancel/notification/summary-handoff flow.

## Out of Scope

- Native AG-UI detailed generation.
- iOS/Web/Desktop support.
- Redesigning product IA or page content.
- Treating generic Material screens as acceptable replacements for parity pages.

## Technical Notes

- Current Flutter scaffold in `apps/mobile/lib/main.dart` only has placeholder Home/Pets/Plans routes and must be replaced during parity work.
- Use `packages/mobile_api` repositories rather than raw HTTP in pages.
- Use `packages/mobile_design_system` primitives rather than scattering raw `Scaffold`, `SnackBar`, `showModalBottomSheet`, and `AlertDialog` usage unless wrapped.
