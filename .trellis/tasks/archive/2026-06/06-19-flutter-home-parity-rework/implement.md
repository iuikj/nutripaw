# Flutter home parity rework implementation plan

## Ordered Checklist

1. Confirm dependency state:
   - Verify `table_calendar` is available from the Calendar rework before using it in Home.
   - Verify the shared meal detail and weight sheet APIs include ingredient/nutrition and notes/date fields.
2. Extend `HomeState`:
   - calendar expanded/collapsed state
   - future selected-date helper
   - no-pet/no-plan helpers
   - selected-day loading/error fields if needed
3. Extend `HomeViewModel`:
   - reload meals/calendar/latest weight when pet changes
   - toggle calendar expanded state
   - select today/date with API-backed meal refresh
   - keep preview mode explicit and warnings visible
4. Rebuild Home header:
   - custom pet selector left slot
   - Chinese eyebrow/name/status copy
   - auth/no-pet/pet selector tap routing
5. Rebuild main Home states:
   - no-pet CTA card routing to onboarding/auth
   - no-plan CTA card routing to `/plan/create`
   - active-plan nutrition, meal, and weight/action sections
6. Rebuild calendar preview:
   - collapsed seven-day strip
   - expanded month preview with `今` action
   - date selection, selected/today styling, chevron animation
7. Rebuild meal and weight interactions:
   - meal cards open shared meal detail sheet
   - future selected dates are read-only for meal completion
   - weight trend routes to `/pet/:id/weight`
   - record weight uses shared weight sheet and API-backed save path
8. Add focused tests:
   - pet selector/header behavior for auth/no-pet/with-pets states
   - no-pet and no-plan CTA routing
   - calendar expand and date tap
   - meal detail sheet opening
   - record weight and trend route actions
9. Run serial quality checks.

## Validation Commands

Run from the monorepo root:

```powershell
flutter analyze
flutter test apps/mobile --plain-name Home
flutter test apps/mobile
flutter test packages/mobile_design_system
```

Before finishing the child task, run the wider mobile gate:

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

- `apps/mobile/lib/features/home/home_page.dart`
- `apps/mobile/lib/features/home/home_state.dart`
- `apps/mobile/lib/features/home/home_view_model.dart`
- `packages/mobile_design_system/lib/src/components/plan_meal_detail.dart` or equivalent meal-detail primitive if extended
- `apps/mobile/test/app_test.dart` or focused Home test file

## Review Gates Before Start

- Required audit inputs resolve to archived paths.
- No Home-only sheet implementation is introduced.
- All touched Home copy is Chinese unless it is backend data.
- Pet/date identity can be restored from state/API and does not depend on required `GoRouterState.extra`.

