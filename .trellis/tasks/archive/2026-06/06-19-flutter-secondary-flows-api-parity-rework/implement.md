# Flutter secondary flows API parity rework implementation plan

## Ordered Checklist

1. Inventory backend/mobile API support:
   - user profile load/update
   - pet create/update/delete
   - user/pet avatar upload
   - weight history/latest/record/delete
   - dated meals and meal completion
2. Add missing mobile API contracts:
   - request drafts/payloads
   - client methods
   - generated retrofit output when `rest_client.dart` changes
   - parser/serialization tests
3. Add `fl_chart` to `apps/mobile` if absent and run `flutter pub get`.
4. Refactor `SecondaryFlowState`:
   - loading/preview/saving state
   - API-backed user/pets/drafts
   - selected pet/date/range state
   - weight records and daily dashboard data
   - explicit error/avatar status fields
5. Refactor `SecondaryFlowViewModel`:
   - build from auth state and API, not unconditional `demo()`
   - authenticated load/refresh
   - onboarding draft update and create-pet submit
   - profile save and optional avatar upload
   - pet save/delete and optional avatar upload
   - weight range load, record, and delete
   - daily date load and meal completion
6. Rebuild page copy and interactions:
   - Chinese onboarding/profile/pet edit labels
   - fixed footer CTA behavior where the Web audit requires it
   - inline validation/errors
   - destructive confirm dialogs
   - protected-route/auth prompt surfaces
7. Rebuild Weight Trend:
   - range selector
   - `fl_chart` line chart
   - empty/loading/error states
   - record sheet integration
   - history delete
8. Rebuild Daily Dashboard:
   - query date hydration
   - calendar/home back target behavior
   - meals, completion, meal detail, weight mini trend/action
   - future date read-only state
9. Add tests:
   - onboarding draft continuation and create success/failure
   - profile save/avatar status
   - pet save/delete/avatar status
   - weight range load/chart empty/data, record, delete
   - daily dashboard date query and future read-only behavior
   - unauthenticated protected route prompt
10. Run serial quality checks.

## Validation Commands

Run from the monorepo root:

```powershell
flutter pub get
cd packages/mobile_api
dart run build_runner build
cd ../..
flutter analyze
flutter test apps/mobile --plain-name Secondary
flutter test apps/mobile --plain-name Weight
flutter test apps/mobile
flutter test packages/mobile_api
flutter test packages/mobile_core
flutter test packages/mobile_design_system
cd apps/mobile
flutter build apk --debug
cd ../..
```

## Risky Files

- `apps/mobile/pubspec.yaml` and lockfile if `fl_chart` is added
- `apps/mobile/lib/features/secondary_flows/secondary_flow_state.dart`
- `apps/mobile/lib/features/secondary_flows/secondary_flow_view_model.dart`
- `apps/mobile/lib/features/secondary_flows/secondary_flow_pages.dart`
- `packages/mobile_api/lib/src/nutripaw_api_client.dart`
- `packages/mobile_api/lib/src/rest_client.dart`
- `packages/mobile_api/lib/src/rest_client.g.dart`
- `packages/mobile_api/lib/src/main_tab_models.dart`
- `packages/mobile_core/lib/` if draft storage is added

## Review Gates Before Start

- Required audit inputs resolve to archived paths.
- Production authenticated paths do not start from `SecondaryFlowState.demo()`.
- New API methods are additive and tested.
- Widget tests avoid real native plugin channels by using test seams/fakes.
- Account deletion remains disabled only if a product/API decision is documented.

