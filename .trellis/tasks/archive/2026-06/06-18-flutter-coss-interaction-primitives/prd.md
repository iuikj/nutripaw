# Flutter COSS-equivalent interaction primitives

## Goal

Build Flutter equivalents for the COSS/Base UI interaction layer used by the existing NutriPaw web app, so native Flutter pages can replicate page structure, positions, and interaction behavior instead of degrading into generic Material screens.

## Requirements

- Treat the existing COSS/Base UI web implementation as the interaction reference, not as a literal dependency.
- Implement Flutter design-system primitives under `packages/mobile_design_system` before porting pages that depend on them.
- Preserve these COSS-derived behavior classes:
  - bottom and near-fullscreen drawers/sheets
  - stacked/collapsible top toasts with success/error/info/loading/action variants
  - confirm/alert dialogs for destructive and blocking decisions
  - collapsible disclosures
  - field/text input/textarea/select/OTP-like composition and validation layout
  - menu/action sheet behavior
  - date/number/weight pickers where current pages depend on them
  - skeleton/shimmer/loading surfaces
  - Android back and keyboard-safe behavior for overlays
- Preserve visual rules from the web design inventory:
  - NutriPaw tokens, radius, shadows, safe areas, light/dark surfaces, and compact mobile density
  - no arbitrary redesign while translating controls to Flutter
- Use mature Flutter components where appropriate, but wrap them behind project-owned widgets when behavior or visual parity matters.
- Prefer mature Flutter components for difficult controls, but define the NutriPaw wrapper contract first so page code never depends on third-party widget APIs directly.
- For every primitive, record the source COSS/web behavior being matched and any intentional Flutter-native deviation.
- Incorporate old `E:/Graduate` COSS lessons:
  - drawer/sheet surfaces follow the `Drawer + Field + Input/Textarea/DatePicker` structure used by `WeightRecordSheet`
  - auth drawer uses shared auth panel logic rather than duplicated login/register/reset forms
  - drawer-heavy panels may need keep-alive/reset-signal equivalents to avoid first-open jank while clearing transient state on close/success
  - drawer enter/exit animation should be transform-first and mobile cheap
  - toast feedback routes through one semantic service instead of ad hoc snackbar calls
  - field wrappers must own layout; unstyled/chromeless variants still need stable width and flex behavior

## Acceptance Criteria

- [x] `mobile_design_system` exposes documented primitives for sheets/drawers, toast, dialog, collapsible, fields, menus, skeletons, and key pickers.
- [x] Each primitive has a short usage example or test/demo screen in `apps/mobile`.
- [x] Toast service supports top stacked/collapsible behavior or a documented Flutter-equivalent interaction with repeated-message handling.
- [x] Drawer/sheet primitive supports safe-area bottom spacing, scroll containment, Android back close, busy-state back swallowing, and keyboard-aware layouts.
- [x] Dialog primitive supports destructive confirmation and async pending behavior.
- [x] Field primitives preserve label, helper/error text, icons, disabled/loading states, and full-width mobile layout.
- [x] Primitives are used by later page parity tasks instead of raw one-off Material widgets.
- [x] Primitive examples cover both normal and constrained mobile states: keyboard open, Android back, busy submit, long content, dark mode, and repeated toast messages.

## Completion Notes

- Verified `NutriPrimitiveCatalog` documents source web behavior and Flutter deviations for sheets, toasts, dialogs, disclosure, fields, menus, pickers, skeletons, and Markdown.
- Verified `/design-system` and widget tests cover normal and constrained primitive behavior, including repeated toasts, busy sheet back handling, keyboard insets, async dialogs, wheel pickers, and Markdown links.
- Quality gate passed on 2026-06-18 with `flutter pub get`, `dart run build_runner build` in `packages/mobile_api`, `flutter analyze`, all mobile package tests, and `flutter build apk --debug`.

## Out of Scope

- Implementing every page.
- Native AG-UI timeline/fanout widgets.
- Recreating COSS web APIs exactly in Dart.

## Technical Notes

- Existing web primitives live in `apps/web/src/components/ui`.
- Current Flutter design-system package is `packages/mobile_design_system`.
- Old COSS references:
  - `E:/Graduate/frontend/CLAUDE.md` UI component migration state
  - `E:/Graduate/.trellis/spec/frontend/frontend/component-guidelines.md`
  - `E:/Graduate/.trellis/tasks/archive/2026-05/05-13-frontend-coss-component-migration-optimization/prd.md`
  - `E:/Graduate/.trellis/tasks/archive/2026-05/05-13-auth-drawer-entry-flow/prd.md`
  - `E:/Graduate/.trellis/tasks/archive/2026-05/05-14-optimize-auth-drawer-perf/prd.md`

## Research References

- `E:/pet-food-monorepo/.trellis/tasks/archive/2026-06/06-17-design-and-page-inventory/component-design-token-inventory.md`
- `E:/pet-food-monorepo/.trellis/tasks/archive/2026-06/06-17-design-and-page-inventory/page-inventory.md`
- `E:/Graduate/.trellis/tasks/archive/2026-05/05-13-frontend-coss-component-migration-optimization/research/coss-rules-particles.md`
