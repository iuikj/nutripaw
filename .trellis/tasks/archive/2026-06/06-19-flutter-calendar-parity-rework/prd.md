# Flutter calendar parity rework

## Goal

Rebuild the Flutter Calendar tab so it follows the original Web calendar's page structure, Chinese copy, month/week behavior, selected-date panel, todo editing, and calendar export flow.

## Required Audit Inputs

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Relevant audit sections: Calendar `/calendar`, Drawer And Sheet Contract, Component-Level Implications For Flutter, and `Calendar` under Major Parity Gaps.

## Confirmed Facts

- Current Flutter Calendar uses custom month header/grid code rather than a mature calendar package.
- Web target has month grid markers, selected-date panel, plan groups by pet, todo section, today action, loading shimmer, and export/import behavior.
- Todo form parity depends on the sheet/drawer rework task.

## Dependencies

- Depends on `06-19-flutter-sheet-drawer-parity-rework` for the todo form sheet contract.

## Requirements

- Use `table_calendar` unless implementation research finds a concrete blocker.
- Restore the Web-like sticky page header with Chinese title/subtitle/back behavior.
- Show month grid with today, selected day, meal/todo markers, legend, and first-load skeleton/shimmer states.
- Preserve selected-date behavior and update the selected panel when the user taps a date.
- Show diet-plan groups by pet, including collapse/progress behavior where the Web audit requires it.
- Show todo list/empty/loading/error states and open the full todo sheet for add/edit actions.
- Preserve daily dashboard navigation and selected date handoff.
- Implement manual calendar export with `add_2_calendar` or a documented platform fallback.
- Keep API-backed state behavior aligned with the Web route instead of relying on demo-only data.
- Add widget tests for date selection, marker rendering, todo add/edit opening, today action, export action, and route handoff.

## Component/Library Policy

- Prefer `table_calendar` for the calendar grid.
- Prefer `add_2_calendar` for explicit user-confirmed native calendar export.
- Reuse project design-system primitives for page header, cards, buttons, chips, skeletons, toast, and sheets.
- Do not hand-roll another custom calendar grid unless `table_calendar` cannot satisfy the audited month/week behavior.

## Acceptance Criteria

- [ ] Calendar layout, copy, selected-date flow, markers, and legend match the audited Web behavior.
- [ ] Selected-date panel includes plan groups by pet and todo section behavior described in the audit.
- [ ] Todo add/edit uses the reworked sheet contract and full audited fields.
- [ ] Today, daily dashboard, and calendar export actions perform real route/API/plugin behavior.
- [ ] Loading, empty, no-plan, and error states are represented.
- [ ] Widget tests cover the main user flows above.

## Out Of Scope

- Recipes ingredient editor parity.
- Home calendar preview parity, except shared components may be reused later.
- Silent background calendar sync.
