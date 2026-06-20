# Flutter Web parity rework

## Goal

Turn the 2026-06-19 Flutter/Web parity audit into a clean set of implementation tasks that rebuild the Flutter client toward the original Web app's user-facing layout, Chinese copy, route structure, sheet/drawer interactions, and data behavior.

This parent task is a coordination and evidence-preservation task. Implementation should happen in the child rework tasks, not in old archived tasks that already claimed parity.

## Evidence To Preserve

The following artifacts are required inputs for every child task:

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Historical artifacts must be preserved, but old parity-complete claims are superseded by the 2026-06-19 audit:

- `.trellis/tasks/archive/2026-06/06-17-design-and-page-inventory/page-inventory.md`
- `.trellis/tasks/archive/2026-06/06-17-design-and-page-inventory/component-design-token-inventory.md`
- `.trellis/tasks/archive/2026-06/06-17-design-and-page-inventory/research/flutter-package-candidates.md`
- `.trellis/tasks/archive/2026-06/06-18-flutter-main-tab-pages-parity/parity-checklist.md`
- `.trellis/tasks/archive/2026-06/06-18-flutter-main-tab-pages-parity/prd.md`
- `.trellis/tasks/archive/2026-06/06-18-flutter-shared-page-components-parity/prd.md`
- `.trellis/tasks/archive/2026-06/06-18-flutter-secondary-flow-pages-parity/prd.md`

## Requirements

- Keep the audit/research outputs in place; do not move, delete, or overwrite them while implementing rework tasks.
- Treat the Web audit Markdown and JSON as the current source of truth for user-facing parity.
- Treat older parity task outputs as historical inventory only unless they agree with the 2026-06-19 audit.
- Split implementation by surface so each child task can be reviewed, tested, and finished independently.
- Prefer Flutter SDK primitives or mature packages over hand-rolled widgets when the audit identifies a standard interaction:
  - `showModalBottomSheet` plus `DraggableScrollableSheet` for complex bottom sheets.
  - `table_calendar` for Web-like calendar month/week behavior.
  - `fl_chart` for weight trend charting.
  - `add_2_calendar` for manual native calendar export.
  - `cached_network_image` after the authenticated-image cache policy is defined.
- Keep AG-UI detailed planning as a WebView island unless a child task explicitly scopes a native replacement.
- Before starting any child implementation, create or update that child task's `design.md` and `implement.md` with exact files, dependencies, and validation commands.

## Child Tasks

- `06-19-flutter-sheet-drawer-parity-rework`: repair the shared sheet/drawer contract and the first set of sheet consumers.
- `06-19-flutter-calendar-parity-rework`: rebuild the calendar page around audited month/week/date/todo behavior.
- `06-19-flutter-recipes-ingredient-parity-rework`: rebuild recipes tabs, grouped saved plans, filters, and full ingredient editing.
- `06-19-flutter-home-parity-rework`: restore the Web Home structure, pet-centric header, calendar preview, cards, and detail overlays.
- `06-19-flutter-plan-summary-detail-parity-rework`: restore plan summary, week/detail behavior, meal detail overlay, and save/apply flow.
- `06-19-flutter-secondary-flows-api-parity-rework`: remove demo/local-only secondary-flow behavior and restore API-backed profile/onboarding/pet/weight/dashboard parity.

## Acceptance Criteria

- [x] All six child tasks exist under this parent and have PRDs with explicit audit artifact dependencies.
- [x] No new implementation work is stored in archived/completed parity tasks.
- [x] The audit artifacts listed above still exist and are referenced by every child task.
- [x] Each child task identifies package/library choices before implementation starts.
- [x] Each child task has clear acceptance criteria tied to Web user-facing behavior, not just route existence.
- [x] Old archived parity artifacts remain available for history, with the 2026-06-19 audit taking precedence where they conflict.

## Out Of Scope

- Production Flutter code changes in this parent task.
- Rewriting the completed audit files unless a future task discovers a concrete factual error.
- Deleting archived Trellis artifacts that are still referenced by task history.

## Notes

- The user's concern is valid: the current Flutter app is useful, but it does not yet faithfully reproduce the original Web page structure, visual density, Chinese copy, or full interaction logic.
- The first implementation task should normally be `flutter-sheet-drawer-parity-rework`, because Calendar, Recipes, Home, and secondary flows depend on real sheet/drawer behavior.
