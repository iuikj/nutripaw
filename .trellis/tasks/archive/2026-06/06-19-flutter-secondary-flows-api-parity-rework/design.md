# Flutter secondary flows API parity rework design

## Scope

This task replaces demo/local-only secondary-flow behavior with API-backed Flutter parity. It owns:

- `apps/mobile/lib/features/secondary_flows/secondary_flow_state.dart`
- `apps/mobile/lib/features/secondary_flows/secondary_flow_view_model.dart`
- `apps/mobile/lib/features/secondary_flows/secondary_flow_pages.dart`
- required additive methods/models in `packages/mobile_api`
- focused widget/ViewModel/API tests

It does not rebuild Home, Calendar, Recipes, or Plan Summary except for route compatibility and shared weight record behavior needed by these secondary flows.

## Evidence

Source-of-truth audit files:

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Relevant audited behavior:

- Secondary flow ViewModel currently builds from `SecondaryFlowState.demo()`, so onboarding/profile edit/pet edit/weight/daily dashboard are not API parity.
- Onboarding stores draft/referrer across steps, creates pet, optionally uploads avatar, clears draft keys, and returns to referrer.
- Profile edit loads real user data, updates profile, uploads avatar, and routes back to profile.
- Pet edit loads real pet data, updates/deletes pet, uploads avatar, and routes back to profile.
- Weight trend is API-backed, has range filters, chart, history delete, and record sheet.
- Daily dashboard hydrates selected date from query, shows meal/weight cards, and toggles completion except future dates.

## Design

### State Shape

Replace the always-on `SecondaryFlowState.demo()` default with an authenticated API state:

- `isLoading`
- `isSaving`
- `isPreview`
- `user`
- `pets`
- `selectedPetId`
- onboarding/profile/pet drafts
- `weightRecordsByPet`
- selected weight range days
- daily dashboard date/meals/todos/latest weight
- user-facing error/avatar status

Unauthenticated and mock mode may use preview/demo data, but production authenticated paths must load through `apiClientProvider`.

### API Boundaries

Use existing mobile API methods first:

- `listPets`, `getPet`, `deletePet`
- `getMealsByDate`, `completeMeal`, `uncompleteMeal`
- `recordWeight`, `getWeightHistory`, `getLatestWeight`

Add mobile API methods only when an existing backend endpoint is already present but missing from the client:

- create/update pet payloads for onboarding and edit
- update user profile payload
- avatar upload methods for user and pet if supported by backend
- delete weight record if supported by backend

DTOs stop at `packages/mobile_api`; page state consumes app/domain models and drafts.

### Onboarding

Persist draft/referrer through a small non-sensitive draft storage boundary if available, otherwise add one under `packages/mobile_core`. The flow:

1. Step 1 stores referrer, photo token/path, and name.
2. Step 2 stores species, gender, breed, age, and weight.
3. Step 3 stores allergens, health issues, notes, creates pet through API, uploads avatar if selected, clears draft, refreshes pet list, and routes to referrer.

### Profile And Pet Edit

Profile edit:

- load current user into draft
- save validates display name/profile fields
- call update profile endpoint
- upload avatar after profile update if selected
- inline errors stay in-page

Pet edit:

- load by route pet id, redirect/profile fallback if missing
- validate name and positive weight
- update pet through API
- upload avatar after pet update if selected
- destructive delete confirm calls API and refreshes state

### Weight Trend

Add `fl_chart` to `apps/mobile` unless already present. Render:

- header with pet name and latest summary
- day range selector
- line chart with empty/loading/error states
- history list with destructive delete where API supports it
- bottom/floating record action using the shared weight sheet

### Daily Dashboard

Hydrate `initialDate` from `/dashboard/daily?date=YYYY-MM-DD`, set back target to `/calendar` when date query is present, and use API-backed meals/latest weight for selected pet/date. Future dates are read-only for meal completion. Weight record saves through API and refreshes dashboard/latest state.

### Protected Routes

Secondary pages are protected business routes. Unauthenticated access should show the same auth prompt/preview behavior defined by the app route access layer, not local blank/demo pages unless mock mode is explicitly active.

## Rollback

API client additions should be additive and generated. If a backend method is unavailable, keep the ViewModel branch explicit with a visible unsupported/error state rather than restoring silent local mutation. `fl_chart` can be rolled back independently if chart rendering causes build issues.

