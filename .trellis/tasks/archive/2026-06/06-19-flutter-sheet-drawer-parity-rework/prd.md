# Flutter sheet drawer parity rework

## Goal

Make Flutter bottom sheets and drawers behave like the original Web drawer/sheet contract instead of only resembling the visual shape. This task establishes the reusable interaction foundation for auth, weight, todo, ingredient, and detail overlays.

## Required Audit Inputs

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Relevant audit sections: `Drawer And Sheet Contract`, `Component-Level Implications For Flutter`, `Sheets And Drawers`, Calendar todo sheet, Recipes ingredient sheet, Home weight/detail sheets, Login/Auth entry.

## Confirmed Facts

- Flutter already has `NutriSheet`, which wraps `showModalBottomSheet` and supports safe area, keyboard inset padding, drag handle, scroll containment, footer actions, and busy close blocking.
- Flutter auth currently uses a raw bottom sheet with `enableDrag: false`, which is less interactive than the Web auth drawer outside submitting states.
- Web drawers include backdrop, drag/swipe, Android back handling, safe-area footer, scrollable long-form content, and sticky footer behavior.
- Several consumers are simplified: weight sheet, todo form sheet, ingredient form sheet, and some detail overlays.

## Requirements

- Keep Flutter SDK modal sheet primitives as the default foundation.
- Add `DraggableScrollableSheet` or equivalent SDK-backed behavior for long or near-fullscreen sheets where Web height is `min(90dvh, 760px)` or `min(92vh, 820px)`.
- Enable drag/backdrop/back dismissal except while a form is actively submitting or saving.
- Preserve keyboard-safe padding, safe-area footer spacing, scrollable content, and sticky footer actions.
- Match Web rounded-top sheet shape, handle presence, border/elevation feel, and internal spacing closely enough for visual review.
- Convert auth drawer behavior to the shared contract where possible; only lock dismissal during active submit.
- Upgrade sheet consumers called out by the audit enough that later page tasks can reuse them:
  - Weight record sheet: pet subtitle, scale/wheel-style input, date picker, notes, validation, cancel/save footer.
  - Todo sheet: pet association, all-day switch, optional time, priority group, category icon grid, validation.
  - Ingredient sheet foundation: long scroll, sticky footer, grouped/collapsible sections support; full field parity may finish in the recipes task.
- Add widget tests for dismissal, drag/back, busy-close blocking, keyboard inset behavior, sticky footer visibility, and validation paths.

## Component/Library Policy

- Use existing project wrappers first: `NutriSheet`, `NutriButton`, `NutriTextField`, `NutriSelect`, `NutriToastHost`.
- Use Flutter SDK `showModalBottomSheet`, `DraggableScrollableSheet`, `PopScope`, `SafeArea`, and built-in pickers where sufficient.
- Do not add `wolt_modal_sheet` or `modal_bottom_sheet` unless the SDK approach cannot satisfy nested scroll, multi-page sheet, or snap behavior after a concrete spike.
- Do not hand-roll a fake bottom-aligned container for any modal sheet.

## Acceptance Criteria

- [ ] Shared sheet/drawer behavior matches the audited Web contract for drag, backdrop, Android back, close blocking, safe area, keyboard, scrolling, handle, rounded top shape, and footer.
- [ ] Auth drawer is interactive when idle and dismissal-locked only while submitting.
- [ ] Weight record sheet includes audited Web fields and validation behavior.
- [ ] Todo sheet includes audited Web scheduling, pet, priority, category, and validation behavior.
- [ ] Ingredient sheet infrastructure supports the audited long-form layout and sticky footer.
- [ ] Widget tests cover close/back/busy/keyboard/validation behavior for at least shared sheet, auth, weight, and todo flows.

## Out Of Scope

- Full Recipes page grouping/filter parity.
- Full Calendar month grid parity.
- Full Home page structure parity.
- Replacing AG-UI detailed planning WebView.

## Notes

- This should be the first implementation task because other page reworks depend on the shared sheet contract.
