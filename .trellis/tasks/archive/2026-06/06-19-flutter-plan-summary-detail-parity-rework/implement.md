# Flutter plan summary detail parity rework implementation plan

## Ordered Checklist

1. Verify route and source inputs:
   - `/plan/summary?planId=<id>` reaches `PlanSummaryPage(planId: id)`.
   - generated preview result still flows from `planGenerationViewModelProvider`.
   - `api.getPlan` and `api.confirmPlan` cover saved-plan loading and confirmation.
2. Extend `PlanSummaryState`:
   - active week index
   - expanded principles/suggestions
   - pending-save/confirm/local fallback flags
   - normalized view helpers for nutrition, meals, and pet subtitle
3. Extend `PlanSummaryViewModel`:
   - load by query plan id
   - no-result state instead of unconditional demo fallback for production paths
   - week selection and disclosure toggles
   - save/apply success and confirm-failure local fallback behavior
   - retry/create reset hook where existing generation state supports it
4. Rebuild `PlanSummaryPage`:
   - Chinese header and states
   - loading/empty/error/pending-save surfaces
   - week selector
   - nutrition/progress sections
   - expandable principles and suggestions
   - meal timeline/list
   - sticky/final action area
5. Extend or reuse meal detail overlay:
   - ingredient icons
   - macro cards
   - micronutrient chips
   - bounded scroll and close/backdrop behavior
6. Wire toast and shell status behavior:
   - success toast on confirm success
   - info toast on local fallback
   - create/retry routes to `/plan/create`
7. Add focused tests:
   - loading/empty state
   - week switching
   - expand/collapse principles and suggestions
   - meal detail opening
   - confirm success and fallback paths
   - retry/create routing
   - route by query `planId`
8. Run serial quality checks.

## Validation Commands

Run from the monorepo root:

```powershell
flutter analyze
flutter test apps/mobile --plain-name "Plan Summary"
flutter test apps/mobile
flutter test packages/mobile_api
flutter test packages/mobile_design_system
```

Before finishing the child task, run:

```powershell
flutter pub get
flutter analyze
flutter test apps/mobile
flutter test packages/mobile_api
flutter test packages/mobile_core
flutter test packages/mobile_design_system
cd apps/mobile
flutter build apk --debug
cd ../..
```

## Risky Files

- `apps/mobile/lib/features/plan_summary/plan_summary_page.dart`
- `apps/mobile/lib/features/plan_summary/plan_summary_state.dart`
- `apps/mobile/lib/features/plan_summary/plan_summary_view_model.dart`
- `apps/mobile/lib/app_router.dart` or equivalent route file if query parsing needs adjustment
- `packages/mobile_design_system/lib/src/components/plan_meal_detail.dart` or equivalent meal-detail primitive if extended

## Review Gates Before Start

- Required audit inputs resolve to archived paths.
- Summary can load by URL/query identity and does not require `extra`.
- Confirm failure fallback uses info semantics, not a hard failure.
- Detailed AG-UI planning remains out of scope.

