# Flutter visual parity audit implementation plan

## Ordered Checklist

1. Confirm review gate before execution:
   - task remains audit-only
   - primary viewport is `390x844`
   - route list and representative overlay states match `design.md`
2. Prepare audit workspace:
   - create `screenshots/web/`
   - create `screenshots/flutter/`
   - create `visual-audit.md` skeleton
3. Start or inspect Web app:
   - `npm --workspace apps/web run dev`
   - capture mobile screenshots for key routes
   - enable or rely on mock mode when backend state would make screenshots unstable
4. Capture Flutter evidence:
   - prefer Android emulator/device screenshot
   - if unavailable, use fixed-size Flutter widget/golden capture
   - label any fallback evidence clearly
5. Compare route by route:
   - shell/header/nav
   - page hierarchy and density
   - Chinese copy
   - cards/buttons/forms
   - sheets/dialogs/menus
   - charts/calendars
   - overflow/overlap
6. Write findings:
   - severity
   - evidence path
   - Web/audit expectation
   - Flutter observation
   - recommended fix
7. Run a light sanity check:
   - confirm screenshot files referenced by the report exist
   - ensure report covers or explicitly blocks every required route
   - run `git status --short`

## Route Capture Checklist

- `/`: home initial, expanded calendar, meal detail, weight record entry
- `/calendar`: month grid, selected-date panel, todo sheet
- `/recipes`: plans tab, ingredient tab, ingredient sheet, destructive confirm
- `/plan/create`: pet cards, requirements card, preview/detailed segmented control
- `/plan/summary`: summary sections, week selector, meal detail
- `/profile`: profile card, pet cards, destructive/logout confirm where reachable
- `/onboarding/step1`, `/onboarding/step2`, `/onboarding/step3`
- `/profile/edit`
- `/pet/edit/:id`
- `/pet/:id/weight`: chart/list/range controls, weight record sheet
- `/dashboard/daily?date=YYYY-MM-DD`: date header, meals, weight card, meal detail
- Auth drawer or `/login` auth panel from a protected route

## Validation Commands

Use only the commands needed for audit evidence:

```powershell
npm --workspace apps/web run dev
flutter devices
cd apps/mobile
flutter run
cd ../..
```

If code changes are unexpectedly needed, return to the normal mobile quality gate:

```powershell
flutter analyze
flutter test apps/mobile
cd apps/mobile
flutter build apk --debug
cd ../..
```

## Output Files

- `.trellis/tasks/06-20-flutter-visual-parity-audit/visual-audit.md`
- `.trellis/tasks/06-20-flutter-visual-parity-audit/screenshots/web/*.png`
- `.trellis/tasks/06-20-flutter-visual-parity-audit/screenshots/flutter/*.png`

## Risks

- Android emulator may not be available in the current environment.
- Web and Flutter data sources may not match exactly; report should prioritize structural and interaction parity.
- The previous parity rework is still uncommitted; avoid mixing unrelated fixes into this audit.
