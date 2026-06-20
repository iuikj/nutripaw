# Flutter calendar parity rework design

## Scope

This task rebuilds the Flutter Calendar tab around the 2026-06-19 Web parity audit. It owns:

- `apps/mobile/lib/features/calendar/` page, state, and ViewModel behavior.
- Calendar route date handoff to `/dashboard/daily?date=YYYY-MM-DD`.
- Calendar-related app widget tests.
- Mobile app dependencies needed for calendar UI/export.

It does not own full secondary-flow API parity, Recipes parity, Home preview parity, or silent background calendar sync.

## Evidence

Source-of-truth audit files:

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Relevant audited behavior:

- Header title is `饮食日历`; subtitle is pet-plan count or `点击日期管理待办`.
- Month card has day selection, today action, meal/todo markers, and legend.
- Selected-date panel contains a future read-only chip, diet-plan groups by pet, and todo card.
- Diet-plan groups are collapsible with avatar, meal completion count, progress, and detail link to `/dashboard/daily?date=YYYY-MM-DD`.
- Todo add/edit uses the shared bottom sheet and audited fields from the sheet/drawer task.
- Todo export uses native calendar export when available, with a user-visible fallback.

## Design

### Dependencies

Add `table_calendar` to `apps/mobile` for the month grid. Add `add_2_calendar` for explicit user-confirmed todo export.

The previous audit recommended these packages and the current app has neither installed. Using package primitives avoids continuing the hand-rolled calendar grid.

### Page Structure

`CalendarPage` keeps `NutriScaffold` and `NutriHeader`, but changes copy and composition:

- Header title: `饮食日历`.
- Header subtitle: active pet-plan count when known, otherwise `点击日期管理待办`.
- Header right action exports selected-day todos.
- Body order: warning alert, month card, selected-date panel.

`TableCalendar` renders the month card with custom marker builders for meal and todo indicators. The card footer includes a legend and `今` today action.

### State

`CalendarState` remains the page state boundary. It will gain helpers for:

- `selectedDateKey`.
- `CalendarDayEntry? selectedDayEntry`.
- `todosForDate(DateTime date)`.
- `hasTodoOnDate(DateTime date)`.
- `petPlanGroups`, synthesized from current pet/calendar state until API parity exposes all-pet plan groups.

`CalendarViewModel` keeps API-backed month/todo loading. It will add `goToday()` and preserve month refetch behavior. Route handoff is page-level because `go_router` owns navigation.

### Selected-Date Panel

The selected panel will show:

- Date heading and optional `仅查看` chip for future dates.
- Diet-plan group cards for pets, collapsible in UI.
- Todo section with add/edit/delete/complete actions.
- Empty states for no plan and no todos.

Because the mobile API currently exposes monthly calendar data for one selected pet, this task synthesizes the visible group from `state.selectedPet`, `CalendarDayEntry`, and todos. The API-backed all-pet grouping remains for the secondary/API parity child task.

### Calendar Export

Export action uses selected-day todos:

- If no selected-day todos exist, show an info toast.
- If todos exist, call `Add2Calendar.addEvent2Cal` for each todo with title, notes, date, optional time, and pet/category context.
- If the plugin call fails in tests or unsupported environments, show a fallback info/error toast rather than silently doing nothing.

Tests should not invoke platform channels directly; a small service seam will allow widget tests to disable the plugin path.

### Compatibility

- Existing todo add/edit sheet from the sheet/drawer task remains the form source.
- Existing API models already contain calendar day entries, todos, pets, and todo draft fields.
- Daily dashboard currently ignores `date` query in its own state; this task passes the query from Calendar. Full dashboard date hydration belongs to secondary/API parity unless cheap and safe.

## Rollback

Calendar changes are page-local plus app dependencies. If `table_calendar` causes integration issues, the rollback point is the page replacement and dependency removal. The todo sheet and shared sheet improvements remain valid from the previous task.
