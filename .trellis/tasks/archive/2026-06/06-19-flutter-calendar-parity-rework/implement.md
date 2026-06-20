# Flutter calendar parity rework implementation plan

## Checklist

1. Update task manifests to reference the real archived audit files and mobile frontend specs.
2. Add mobile dependencies:
   - `table_calendar`
   - `add_2_calendar`
3. Extend `CalendarState` with selected-date helpers and pet plan group view data.
4. Extend `CalendarViewModel` with today/month/date helpers needed by the page.
5. Replace the custom month header/grid with `TableCalendar`:
   - Chinese header/page copy.
   - Selected day and today styling.
   - Meal/todo markers.
   - Legend and `今` action.
   - First-load skeleton remains through existing `AsyncValue.loading`.
6. Rebuild the selected-date panel:
   - Date heading and future read-only chip.
   - Collapsible pet diet-plan group with progress and daily dashboard link.
   - Todo list/empty/error behavior.
   - Add/edit todo continues to use the reworked sheet.
7. Implement export action:
   - No todos -> info toast.
   - Todos -> `add_2_calendar` event export through a small service seam.
   - Unsupported/failure path -> user-visible toast.
8. Preserve daily dashboard date handoff:
   - Route to `/dashboard/daily?date=YYYY-MM-DD`.
   - Add/adjust widget assertion.
9. Add focused widget tests:
   - Calendar renders Chinese title, legend, and markers.
   - Today action returns selected date to today.
   - Date selection updates selected-date panel.
   - Todo add/edit sheet opens.
   - Export no-todo/info and export todo path are visible/testable.
   - Daily dashboard route includes date query.
10. Run serial quality checks.

## Validation Commands

Run from the monorepo root:

```powershell
flutter pub get
flutter analyze
flutter test apps/mobile
flutter test packages/mobile_api
flutter test packages/mobile_core
flutter test packages/mobile_design_system
```

Because this task adds a native plugin dependency, also run:

```powershell
cd apps/mobile
flutter build apk --debug
cd ../..
```

## Risky Files

- `apps/mobile/pubspec.yaml` / root lockfile: dependency changes.
- `apps/mobile/lib/features/calendar/calendar_page.dart`: route UI and user flows.
- `apps/mobile/lib/features/calendar/calendar_state.dart`: view-data helpers.
- `apps/mobile/lib/features/calendar/calendar_view_model.dart`: month/today state.
- `apps/mobile/test/app_test.dart`: route-level behavior assertions.

## Review Gates

- Do not reintroduce a custom month grid when `table_calendar` can satisfy the behavior.
- Do not regress the full todo sheet fields from the sheet/drawer task.
- Keep copy Chinese for Calendar parity surfaces touched in this task.
- Do not claim all-pet API grouping is complete unless real backend/mobile API data supports it.
