# Flutter visual parity audit design

## Scope

This task produces a visual parity audit, not UI implementation fixes. The owned artifacts are:

- `.trellis/tasks/06-20-flutter-visual-parity-audit/visual-audit.md`
- `.trellis/tasks/06-20-flutter-visual-parity-audit/screenshots/`
- Optional helper scripts inside the task directory if repeatable capture is needed

Production code should only be changed if a tiny test seam or route fixture is required and the user approves expanding scope.

## Evidence Model

For each surface, collect:

- Web baseline expectation from the 2026-06-19 Web audit.
- Current Flutter rendering evidence from a fixed mobile-size viewport or Android device/emulator screenshot.
- A short human visual judgment that classifies the gap.

The report should not claim pixel-perfect parity. It should classify differences as:

- `blocking`: broken, unreadable, inaccessible, or key surface missing.
- `parity gap`: materially different structure/copy/interaction from Web.
- `native acceptable`: expected platform difference that preserves user value.
- `deferred`: technically blocked capture or needs real device/backend state.

## Capture Strategy

Use `390x844` as the primary mobile viewport for Web screenshots and the closest equivalent Flutter surface/device size available. If the Android device reports a different pixel ratio or physical screenshot size, record the actual device and logical size in `visual-audit.md`.

### Web

Use the Vite app and a mobile viewport in Playwright/in-app browser:

- Start `npm --workspace apps/web run dev`.
- Capture Web route screenshots at a fixed viewport such as `390x844`.
- Prefer demo/mock state when available.
- If the backend is unavailable, use Web mock mode and record whether it was auto-detected or manually enabled.

### Flutter

Use the most reliable available capture path in this order:

1. Android emulator/device screenshot from `flutter run` if a device is available.
2. Flutter widget/golden-style screenshots from test pumping at fixed sizes when emulator capture is unavailable.
3. Flutter web target only as a fallback and clearly label it as not Android-native evidence.

Existing Flutter widget tests can be used as route-navigation references, but they are not themselves visual evidence unless they are extended with task-owned screenshot capture helpers.

## Coverage Matrix

| Surface | Web baseline | Flutter target | Required evidence |
| --- | --- | --- | --- |
| Home | `/` | `/` | Initial page, expanded calendar, meal detail, weight record entry if reachable |
| Calendar | `/calendar` | `/calendar` | Month grid, selected date panel, todo sheet |
| Recipes | `/recipes` | `/recipes` | Plans tab, ingredient tab, ingredient sheet, destructive confirm |
| Create Plan | `/plan/create` | `/plan/create` | Pet selection, requirement chips/textarea, mode selector |
| Plan Summary | `/plan/summary` | `/plan/summary?planId=plan-momo-active` when mock data supports it | Week selector, nutrition sections, meal detail |
| Profile | `/profile` | `/profile` | User card, pet card actions, logout/delete confirm where reachable |
| Onboarding | `/onboarding/step1..3` | `/onboarding/step1..3` | Each step at stable draft state or blocked reason |
| Profile Edit | `/profile/edit` | `/profile/edit` | Form layout and avatar picker entry |
| Pet Edit | `/pet/edit/:id` | `/pet/edit/:id` | Form layout and delete confirm |
| Weight Trend | `/pet/:id/weight` | `/pet/:id/weight` | Chart/list/range controls and record sheet |
| Daily Dashboard | `/dashboard/daily?date=YYYY-MM-DD` | `/dashboard/daily?date=YYYY-MM-DD` | Date header, meals, weight card, meal detail |
| Auth | Protected route or `/login` | Protected route or `/login` | Auth drawer/panel, keyboard-safe layout where feasible |

### Overlay States

Some surfaces require interaction before capture:

- Auth drawer from a protected route or header action.
- Todo sheet from Calendar.
- Ingredient sheet from Recipes.
- Meal detail from Home or Plan Summary.
- Weight record sheet from Home, Daily Dashboard, or Weight Trend.
- Destructive confirm from pet delete, plan delete, ingredient delete, or weight record delete.

## Report Shape

`visual-audit.md` should include:

- Method and environment.
- Route coverage table.
- Findings grouped by surface.
- Screenshot index.
- Recommended fix order.
- Blocked captures and why.
- Follow-up task suggestions grouped by route/component so implementation work can be split after the audit.

Finding template:

```markdown
### P1 - Calendar selected-date panel density differs from Web

- Surface: `/calendar`
- Evidence: `screenshots/flutter/calendar.png`, `screenshots/web/calendar.png`
- Web expectation: ...
- Flutter observed: ...
- Recommendation: ...
```

## Risk And Compatibility

- Current working tree has many existing uncommitted changes. This task must not revert or normalize those files.
- Screenshot capture may depend on local emulator/browser availability. If capture is blocked, record the exact blocker and use code/audit inspection only for that route.
- Dynamic dates and generated data can create noisy diffs. The report should prefer structural comparison over raw pixel diff unless state is controlled.
