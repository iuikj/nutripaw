# Flutter recipes ingredient parity rework design

## Architecture And Boundaries

- Keep the feature under `apps/mobile/lib/features/recipes/` with feature-first MVVM: widgets render `RecipesState`, commands stay on `RecipesViewModel`, and API access remains behind `apiClientProvider` until a dedicated repository extraction is scoped.
- Extend `packages/mobile_api` before rebuilding UI. The Recipes page needs ingredient pagination metadata, scope-aware list queries, category/subcategory aggregation, icon keys, and full nutrition fields in `Ingredient` / `IngredientDraft`.
- Keep reusable controls in `packages/mobile_design_system` only when the control is genuinely shared. Page-local composition is acceptable for Recipes-only plan groups, filter rows, ingredient cards, and form sections.
- Use the shared sheet contract from `NutriSheet`: draggable bottom sheet, scroll-contained body, sticky footer actions, safe-area handling, and busy-state back dismissal blocking. Do not introduce a parallel sheet implementation.

## Data Flow

### Initial Load

`RecipesViewModel.build()` loads pets, saved plans, first ingredient page, and ingredient categories. Authenticated mode uses the backend; unauthenticated/mock/API failure keeps the existing demo fallback but must preserve the same state shape as the API-backed path.

### Saved Plans

- Plans are grouped in `RecipesState` by `petId`, with an `_unknown` group for unlinked plans.
- Collapse state stays local to the Recipes feature state so it survives widget rebuilds and can be covered in ViewModel/widget tests.
- `applyPlan(planId)` tracks an applying plan id, disables other apply actions while active, calls `/plans/{planId}/apply`, refreshes plans and pets on success when available, and shows a toast with linked pet name plus created-day count from `ApplyPlanResult`.
- `deletePlan(planId)` performs optimistic removal after dialog confirmation, calls `/plans/{planId}`, and restores the removed item on API failure.
- `View` routes to `/plan/summary?planId=<id>` because mobile routes should restore required identity from URL/query parameters rather than required `extra`.

### Ingredient Library

- State tracks `keyword`, `scope` (`all/system/custom`), `category`, `subCategory`, `items`, `total`, `limit`, `offset`, `loading`, `loadingMore`, and stale/error fields.
- Search, scope, category, and subcategory changes reload from offset `0` through `getIngredients(keyword, category, subCategory, scope, limit, offset)`.
- Load-more appends the next page while guarding against duplicate concurrent requests and only displays when `items.length < total`.
- Category chips use category aggregation from backend category items; subcategory validation uses the category item list in the form sheet.

### Ingredient Cards And Form

- Ingredient cards show icon/fallback, name, category/subcategory/note, system/custom badge, macro cells for calories/protein/fat/carbohydrates, and visible edit/delete actions for custom ingredients only.
- Ingredient delete opens a destructive confirm dialog and removes via `/ingredients/{id}`. System ingredients cannot be edited/deleted.
- The ingredient sheet mirrors Web semantics:
  - Add/edit title and subtitle: `添加自定义食材` / `编辑自定义食材`, `所有营养数值按每 100 g 可食部分填写`.
  - Icon picker supports existing `icon_key` values and name/category fallback display.
  - Required fields: name, category, subcategory.
  - Category/subcategory selects preserve stale current values as `（已不可用）` but reject submission until reselected.
  - Nutrient groups: macro default expanded; mineral, vitamin, fatty acid, and other groups collapsible.
  - Numeric fields convert empty input to null and reject non-finite or negative values with validation toasts plus inline feedback.
  - Save button is busy/disabled while submitting; cancel/back/drag are blocked while submitting.

## Compatibility And Migration

- Generated retrofit code must be regenerated after `rest_client.dart` or model contract changes.
- Existing demo ingredients should be expanded enough to exercise scope, custom actions, category/subcategory, and nutrition rendering offline.
- Chinese copy is the parity target for this page. Replace the current English Recipes tab labels and empty/error copy within this task.
- Existing `/plan/summary?planId=` support must be verified before relying on it; if missing, add it in the plan-summary feature as a narrowly scoped compatibility fix.

## Tradeoffs

- This task keeps Recipes API calls inside the current mobile API client instead of introducing a new repository layer. That matches the present code and keeps the parity rework focused, though a future repository pass should normalize error mapping.
- The ingredient icon picker can start with Material icons plus emoji/fallback labels implemented in Flutter. A perfect copy of Web's icon utility table is not required if stored `icon_key` values round-trip and common keys render predictably.
- Built-in Flutter motion is enough for collapse/expand. Avoid adding animation packages unless the final UI cannot meet parity with native widgets.

## Rollback Shape

- API model changes are additive except for category return shape. Keep a derived category-name list if older page code still needs strings during migration.
- UI can be rolled back by reverting `apps/mobile/lib/features/recipes/**` while leaving additive mobile API fields in place.
