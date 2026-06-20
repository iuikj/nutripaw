# Flutter home parity rework design

## Scope

This task rebuilds the Flutter Home tab around the 2026-06-19 Web parity audit. It owns:

- `apps/mobile/lib/features/home/home_page.dart`
- `apps/mobile/lib/features/home/home_state.dart`
- `apps/mobile/lib/features/home/home_view_model.dart`
- Focused Home widget tests in `apps/mobile/test/`

It may add small shared view widgets only when Home and Daily Dashboard or Plan Summary can reuse them immediately. It does not own the full Calendar tab, full secondary-flow API migration, or backend endpoint changes.

## Evidence

Source-of-truth audit files:

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Relevant audited behavior:

- Home header is a pet selector, not a generic app header.
- Header copy uses `计划用于` / `欢迎使用`, selected pet avatar/name/status dot, and selector affordance.
- Calendar preview is a compact seven-day strip with an expandable month preview and `今` action.
- No-pet and no-plan states are large visual CTA cards with Chinese copy.
- Active plan includes nutrition progress, meal cards, meal detail overlay, weight trend action, and weight record sheet.
- Unauthenticated protected actions open the auth entry flow according to PreviewableRoute behavior.

## Design

### State And Data

`HomeState` remains the Home feature boundary and gains UI state needed for audited interactions:

- `isCalendarExpanded`
- `isSelectedDateFuture`
- selected-date meal loading/error helpers
- no-pet/no-plan predicates
- optional active-plan metadata for CTA/card copy

`HomeViewModel` continues to load through `apiClientProvider`. It should keep preview behavior for unauthenticated or mock mode, but production API failures must be visible as warning/error state rather than silently claiming parity. Pet selection should reload calendar, meals, and latest weight for the selected pet instead of only changing `selectedPetId`.

### Header

Home should use `NutriHeader.left` or an equivalent custom header slot so the pet selector is the first visual signal:

- selected pet avatar/fallback add avatar
- online/status dot
- eyebrow text `计划用于` or `欢迎使用`
- pet name or add-pet prompt
- selector chevron/icon

Tap behavior:

- unauthenticated -> open auth drawer targeting `/profile`
- authenticated with no pets -> route `/onboarding/step1?from=/`
- authenticated with pets -> `showNutriPetSelectorSheet`

### Body Structure

The body stays inside `MainTabContent` and uses compact mobile spacing:

1. warning/error alert if present
2. calendar preview card
3. no-pet CTA, no-plan CTA, or active-plan sections
4. nutrition progress
5. meal list and detail overlay actions
6. weight trend/action cards

All user-facing copy touched by this task should be Chinese. The existing English labels (`Home`, `Record weight`, `Nutrition progress`, etc.) are explicitly non-parity.

### Calendar Preview

Do not reimplement the full Calendar tab. Home owns a preview component that can reuse `table_calendar` if already available from the Calendar rework:

- collapsed mode: seven-day strip inside a rounded card
- expanded mode: month preview card with selected day, today styling, markers where available, and `今` action
- `日历` row toggles expanded state and animates chevron
- tapping a day calls `selectDate`
- selecting today clears selected-date override semantics where the API supports it

### Meal And Weight Actions

Meal detail uses the shared `showNutriPlanMealDetailSheet` / `NutriPlanMealDetail` contract from the sheet/drawer rework. If the existing detail model cannot represent ingredient icons, macro cards, and micronutrients, extend the design-system detail model rather than creating a Home-only sheet.

Weight actions:

- trend card routes to `/pet/:id/weight` when a selected pet exists
- missing auth/pet prompts follow the header action rules
- record action opens `showNutriWeightRecordSheet` with pet subtitle, notes, date, and busy close behavior

### Compatibility

- Keep route-critical identity in URLs, not required `extra`.
- Keep AG-UI detailed planning untouched.
- Coordinate with Plan Summary only through the shared meal detail model.
- Coordinate with Secondary flows only through `/pet/:id/weight` and weight record APIs.

## Rollback

Home changes are page-local unless the meal detail model is extended. If a shared detail extension regresses other pages, rollback that extension first and keep Home's route/state changes isolated.

