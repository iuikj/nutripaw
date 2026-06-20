# Flutter plan summary detail parity rework design

## Scope

This task restores Flutter Plan Summary and meal detail behavior to match the Web route. It owns:

- `apps/mobile/lib/features/plan_summary/plan_summary_page.dart`
- `apps/mobile/lib/features/plan_summary/plan_summary_state.dart`
- `apps/mobile/lib/features/plan_summary/plan_summary_view_model.dart`
- narrowly scoped route compatibility for `/plan/summary?planId=...`
- shared meal detail model extensions when needed

It does not replace the detailed AG-UI planning WebView, rebuild Recipes grouping, or own Calendar/Home parity.

## Evidence

Source-of-truth audit files:

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Relevant audited behavior:

- Header title `专属计划`, subtitle `为 [pet] 定制`, back target Home.
- Loading, empty/no-result, error, and pending-save states are visible.
- Main summary has week tabs/cards, nutrition/progress sections, expandable principles/suggestions, meal timeline/list, and sticky/final action area.
- Meal row opens a Web-like detail overlay with header, close behavior, ingredient icons, macro cards, micronutrients, and bounded scroll.
- Save/apply calls `plansApi.confirmPlan`; confirm failure still locally applies and shows an info toast.
- Retry/create resets generation and routes `/plan/create`.

## Design

### State

`PlanSummaryState` should represent real page states rather than only a `DietPlanDetail`:

- `activeWeekIndex`
- `expandedPrinciples`
- `expandedSuggestions`
- `pendingSave`
- `isConfirming`
- `confirmed`
- `locallyApplied`
- optional `petName`
- user-facing `errorMessage`

If `DietPlanDetail` lacks normalized nutrition/principle fields, add view helpers in `PlanSummaryState` first. Add API model fields only when the backend response has stable keys that should be preserved.

### Loading Sources

Priority order:

1. explicit query `planId` -> load `api.getPlan(planId)` when authenticated
2. generated result from `planGenerationViewModelProvider`
3. pending handoff/pending-save state if an existing mobile storage helper exists
4. visible empty state with CTA to `/plan/create`

The page must not require a full plan object in `GoRouterState.extra`. Recipes `View` uses `/plan/summary?planId=<id>`.

### Page Composition

Use `NutriScaffold` and `NutriHeader`, but replace English copy and simplified cards:

- loading state keeps header and centered card/spinner
- empty state uses icon, `暂无计划结果`, and create CTA
- week selector renders as horizontal cards/tabs
- nutrition summary card shows calorie and macro progress
- principles and suggestions use animated expandable sections
- meal timeline/list groups meals for the active week/day with meal type, calories, summary, and tap affordance
- action area shows save/apply, retry/create, and confirmed state copy

### Meal Detail

Use the shared design-system meal detail sheet/overlay. Extend `NutriPlanMealDetail` if needed so Plan Summary and Home can share:

- ingredient display names and icon/fallback keys
- macro nutrition cards
- micronutrient chips
- summary/tips
- scroll containment and close/backdrop behavior from `NutriSheet`

### Confirm And Fallback

`confirmPlan()` calls `api.confirmPlan(planId)`. Success:

- set `confirmed`
- update central Plan shell status to completed/idle as appropriate
- show success toast

Failure:

- set `locallyApplied` and `confirmed`
- keep selected plan visible
- show info toast, not a destructive error, because Web locally applies on confirm failure

### Compatibility

- Detailed AG-UI route remains a WebView island.
- Create Plan payload compatibility is only touched if Summary cannot receive the expected generated result.
- Backend API changes are out of scope unless a missing mobile client method blocks an existing endpoint.

## Rollback

Plan Summary changes are page-local plus optional shared meal-detail model additions. If shared meal detail extensions regress Home/Recipes, roll back that primitive extension separately from Summary's state and route loading.

