# Flutter sheet drawer parity rework design

## Scope

This child task upgrades the shared Flutter sheet contract and the first dependent consumers called out by the 2026-06-19 parity audit:

- Shared `NutriSheet` / `showNutriSheet` in `packages/mobile_design_system`.
- Auth drawer host in `apps/mobile/lib/auth`.
- Weight record sheet in `packages/mobile_design_system`.
- Calendar todo sheet in `apps/mobile/lib/features/calendar`.
- Recipes ingredient sheet foundation in `apps/mobile/lib/features/recipes`.

Full calendar grid parity, full recipes ingredient nutrition parity, and Home page structure remain in sibling tasks.

## Evidence

The active parent PRD references audit files before archiving. The real source files are:

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Relevant audit facts:

- Web bottom drawers are real modal drawers with backdrop, drag/swipe, Android back handling, safe-area footer, scrollable long-form content, sticky footer, and close blocking while saving.
- Auth drawers should close by drag/backdrop/back while idle and only lock while submitting.
- Todo drawer height is close to `min(90dvh, 760px)` and includes title, notes, pet association, date, all-day/time, priority, category, and inline validation.
- Weight record sheet includes pet context, scale/wheel-style weight selection, date picker, notes, validation, and cancel/save footer.
- Ingredient sheet can be finished later, but this task should establish long-scroll and sticky-footer grouped-section infrastructure.

## Design

### Shared Sheet Contract

`showNutriSheet` remains the only page-facing modal sheet API for parity surfaces. It will keep SDK `showModalBottomSheet` as the platform primitive and add parameters for:

- idle dismissal through barrier, drag, and back
- busy dismissal blocking
- optional `DraggableScrollableSheet` for long or near-fullscreen content
- fixed maximum height by viewport factor, preserving existing behavior for ordinary sheets

`NutriSheet` keeps header, handle, scroll containment, keyboard inset padding, safe area, rounded top shape, border, and sticky footer actions. Long sheets should use an internal `DraggableScrollableSheet` scroll controller so content scroll and sheet drag cooperate.

### Auth Drawer

`AuthDrawerHost` should call `showNutriSheet` instead of raw `showModalBottomSheet`. Drag/barrier/back dismissal is enabled while idle. Back behavior still steps from register/reset to login before closing, and submitting still blocks dismissal.

### Weight Record

`showNutriWeightRecordSheet` stays in the design-system package because multiple app surfaces call it. The API should accept optional `petName` / `petSubtitle` context without forcing page-specific models into the package. The form uses the existing `showNutriWeightPicker` for scale-like selection, preserves date picker and notes, shows inline validation, and renders cancel/save in the sticky sheet footer.

### Todo Sheet

The todo form remains page-owned because it depends on calendar state and API models. It will use a long draggable `showNutriSheet`, sticky footer actions, and local form state for:

- title and notes
- associated pet chips, including an unassigned option
- date picker
- all-day switch and optional time field
- priority segmented/radio group
- category icon grid
- inline validation for missing title/date

The existing `TodoDraft` already supports `petId`, `dueDate`, `dueTime`, `isAllDay`, `priority`, and `category`, so no API model change is needed.

### Ingredient Foundation

The ingredient form remains page-owned and should use a long draggable sheet with sticky footer actions. This task adds grouped/collapsible sections and validation scaffolding while preserving the current draft fields. Full macro/micro field persistence is deferred because `IngredientDraft` currently exposes only name/category/subCategory/note/hasNutritionData.

## Compatibility

- Existing callers of `showNutriSheet` and `showNutriWeightRecordSheet` keep working through optional parameters and default behavior.
- No backend or generated API contract changes are required.
- The parent PRD currently references pre-archive audit paths. This task records the real archived paths in its planning files and JSONL manifests rather than moving audit artifacts.

## Rollback

All changes are localized to mobile app and mobile design-system UI files. If a consumer regression appears, rollback can restore the caller to non-draggable `showNutriSheet` defaults while keeping the shared sheet API additions.
