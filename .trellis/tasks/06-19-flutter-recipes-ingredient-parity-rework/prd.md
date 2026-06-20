# Flutter recipes ingredient parity rework

## Goal

Rebuild the Flutter Recipes tab so saved plans, ingredient library filters, ingredient cards, and custom ingredient editing follow the original Web behavior instead of the current simplified native preview.

## Required Audit Inputs

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Relevant audit sections: Recipes `/recipes`, Ingredient sheet, Drawer And Sheet Contract, and `Recipes` under Major Parity Gaps.

## Confirmed Facts

- Current Flutter Recipes uses a Material tab pattern and flat saved-plan list.
- Web target uses a custom icon/title header, pill segmented tabs, collapsible saved-plan groups by pet, sticky ingredient filter block, visible card actions, confirm dialogs, and a large ingredient form sheet.
- Ingredient sheet parity depends on shared sheet/drawer behavior.
- Current `packages/mobile_api` ingredient support includes list/create/update/delete endpoints, but the public `Ingredient` and `IngredientDraft` models only expose a subset of Web nutrition fields and return categories as strings instead of `{category, sub_category, count}` items.
- Current Flutter Recipes ViewModel fetches a single ingredient page (`limit: 80`) and filters keyword/category locally; Web parity requires API-backed keyword/category/subcategory/scope filters, total count, and load-more pagination.

## Dependencies

- Depends on `06-19-flutter-sheet-drawer-parity-rework` for long-form sheet structure, drag/back behavior, and sticky footer.

## Requirements

- Replace the default Material tab look with the audited Web pill segmented header behavior.
- Group saved plans by pet with collapsible section headers, avatar/count/chevron, active badges, 4-week markers, and applied date markers.
- Implement Apply/View/Delete actions with disabled/loading states, success/error toast behavior, optimistic delete rollback, and route to `/plan/summary` with selected plan context.
- Restore ingredient filter block: search with clear action, scope segmented control, horizontal category chips, count, add custom action, skeletons, empty/no-search states, and load-more behavior.
- Expose ingredient card edit/delete actions matching the Web interaction surface.
- Implement the full custom ingredient form sheet:
  - icon picker
  - category and subcategory selection
  - stale validation handling
  - macro nutrient grid
  - collapsible mineral/vitamin/fatty/other nutrient groups
  - validation toasts and sticky cancel/save footer
- Keep data flow API-backed and aligned with existing repositories/controllers.
- Add widget tests for tab switching, pet-group collapse, plan apply/delete/view, ingredient search/filter, ingredient add/edit/delete, and validation.

## Component/Library Policy

- Use project design-system controls for segmented controls, cards, chips, dialogs, toasts, fields, selects, and sheets.
- Use the shared sheet contract from the sheet/drawer task for the ingredient form.
- Avoid a new form framework unless the existing field/select wrappers cannot support the audited validation and grouped layout.
- Do not add swipe-action packages unless visible Web actions are intentionally changed into swipe gestures.

## Acceptance Criteria

- [ ] Recipes page layout and Chinese copy match the audited Web tab structure.
- [ ] Saved plans are grouped/collapsible by pet and actions match Web behavior.
- [ ] Ingredient library filter/search/category/load-more states match Web behavior.
- [ ] Ingredient add/edit sheet includes the audited full nutrition form and validation behavior.
- [ ] Destructive actions use confirm dialogs and rollback/error behavior where Web does.
- [ ] Widget tests cover main interactions and validation.
- [ ] API-layer models and generated retrofit code support ingredient scope, pagination metadata, category/subcategory aggregation, icon keys, and full nutrition create/update payloads.

## Out Of Scope

- Calendar page parity.
- Plan summary page parity, except View action routing context.
- Backend API contract changes unless a missing endpoint is discovered and scoped separately.
