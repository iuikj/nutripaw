# Flutter recipes ingredient parity rework implementation plan

## Ordered Checklist

1. API contract support
   - Extend `Ingredient` with full Web nutrition fields, `iconKey`, `imageUrl`, `isSystem`, and `hasNutritionData`.
   - Extend `IngredientDraft` with icon key, subcategory, and all nullable nutrient fields.
   - Add an `IngredientCategoryItem` model and an ingredient page/list result carrying `items`, `total`, `limit`, and `offset`.
   - Keep a derived category-name list for simple consumers while Recipes migrates to category items.
   - Regenerate retrofit/build_runner output after endpoint/model edits.

2. Recipes state and ViewModel
   - Replace local-only ingredient filtering with API-backed search/scope/category/subcategory state.
   - Add pagination/loading-more state, active tab state, collapsed pet groups, applying/deleting/saving ids, and typed user-facing messages.
   - Implement apply/delete plan flows with disabled/loading states, success/error toasts, refresh/rollback behavior, and pet-name/days-created success copy.
   - Implement create/update/delete ingredient commands with reload/update behavior and validation-friendly result objects.

3. Recipes page shell and saved plans
   - Replace `DefaultTabController` / `TabBar` with the Web-like header title slot and pill segmented buttons.
   - Render `食谱` and `食材库` tabs in Chinese inside the header bottom slot.
   - Group plans by pet with avatar/fallback initial, count, collapse chevron, and animated open/close.
   - Render plan cards with pet icon, metadata, `使用中` badge, `4 周计划`, applied date, and visible `应用` / `查看` / `删除` actions.
   - Route View to `/plan/summary?planId=<id>` and confirm that Plan Summary reloads by query parameter.

4. Ingredient library UI
   - Build sticky filter block below the page header: search field with clear action, scope segmented control, horizontal category chips, and count/add custom row.
   - Render skeletons for first load, no-search/no-data empty states, ingredient cards, and load-more button with busy state.
   - Expose edit/delete actions on custom ingredient cards and confirm delete before mutating.

5. Custom ingredient sheet
   - Build the large form sheet on `showNutriSheet` with sticky cancel/save footer and busy close blocking.
   - Implement icon picker, basic fields, category/subcategory selects with stale validation, note field, macro grid, and collapsible mineral/vitamin/fatty/other groups.
   - Convert form text to `IngredientDraft`, mapping blanks to null and rejecting invalid numeric values.
   - Show validation toasts and inline errors using design-system primitives.

6. Tests
   - Add mobile API model/client tests for ingredient list parsing, category item parsing, draft serialization, and full nutrition field round-tripping.
   - Add Recipes ViewModel tests for initial load, filter reload, load-more append, plan apply, optimistic delete rollback, ingredient save, and ingredient delete.
   - Add widget tests for tab switching, pet group collapse, plan actions, ingredient search/scope/category, add/edit sheet validation, and custom ingredient delete confirm.

## Validation Commands

Run serially from the monorepo root on Windows:

```powershell
flutter pub get
cd packages/mobile_api
dart run build_runner build
cd ..\..
flutter analyze
flutter test apps/mobile
flutter test packages/mobile_api
flutter test packages/mobile_core
flutter test packages/mobile_design_system
cd apps/mobile
flutter build apk --debug
cd ..\..
```

Focused commands during development:

```powershell
flutter test apps/mobile --plain-name Recipes
flutter test packages/mobile_api
flutter analyze
```

## Risky Files And Rollback Points

- `packages/mobile_api/lib/src/main_tab_models.dart`: additive model fields can be rolled back independently if parsing fails.
- `packages/mobile_api/lib/src/rest_client.dart` and generated `rest_client.g.dart`: regenerate, do not hand-edit generated output.
- `apps/mobile/lib/features/recipes/recipes_state.dart`: state shape changes are the main ViewModel contract; keep changes staged with tests.
- `apps/mobile/lib/features/recipes/recipes_view_model.dart`: command rollback logic should be reviewed after each mutating flow lands.
- `apps/mobile/lib/features/recipes/recipes_page.dart`: split into `widgets/` once form/card/filter code grows beyond a readable page file.

## Review Gates Before Start

- PRD, design, and implementation plan exist and are internally consistent.
- Required audit inputs resolve to archived paths.
- The implementation remains inside `mobile-app` plus additive `mobile_api` support.
- No backend contract change is planned unless an endpoint mismatch is discovered during implementation.
