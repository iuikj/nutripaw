# Flutter visual parity audit

## Goal

Visually compare the current Flutter Android client against the Web app's audited mobile UI and produce an evidence-backed parity report with screenshots, severity-ranked findings, and follow-up fix recommendations.

## User Value

The Flutter parity rework has code/test coverage, but the user also needs confidence that the pages look and feel close to the original Web app on a mobile viewport. This task adds that visual QA layer: layout, density, copy, hierarchy, sheets, drawers, chart rendering, and obvious overflow/overlap defects.

## Source Of Truth

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`
- Archived rework tasks under `.trellis/tasks/archive/2026-06/06-19-flutter-*-parity-rework/`
- Mobile frontend spec at `.trellis/spec/mobile-app/frontend/index.md`

## Confirmed Facts

- The Web app runs through Vite via `npm --workspace apps/web run dev`.
- The Web app has a mock/demo mode that auto-enables when the backend is unreachable and can be manually toggled from `/login`.
- The Flutter app is Android-first and uses `go_router` routes for Home, Calendar, Create Plan, Plan Summary, Recipes, Profile, Login, Onboarding, Profile Edit, Pet Edit, Weight Trend, Daily Dashboard, Planning, and Detailed Planning.
- Recent rework added `table_calendar`, `fl_chart`, and `add_2_calendar` to the Flutter app.
- Existing Flutter widget tests cover route smoke and interaction flows but do not store screenshot artifacts or prove visual fidelity.
- Previous automated checks passed, but they do not prove visual fidelity.
- The working tree already contains uncommitted code and Trellis archive moves from the previous parity rework; this task should avoid unrelated churn.

## Requirements

- Capture or otherwise generate comparable visual evidence for the major Web and Flutter user-facing routes:
  - `/`
  - `/calendar`
  - `/recipes`
  - `/plan/create`
  - `/plan/summary`
  - `/profile`
  - `/onboarding/step1..3`
  - `/profile/edit`
  - `/pet/edit/:id`
  - `/pet/:id/weight`
  - `/dashboard/daily`
  - representative sheets/dialogs: auth drawer, todo sheet, ingredient sheet, meal detail, weight record, destructive confirm
- Use stable mock/demo data where available so visual differences are about UI rather than changing backend state.
- Use fixed mobile viewport sizes for comparison, at minimum `390x844` for Web and an equivalent fixed Flutter surface when emulator capture is unavailable.
- Judge visual parity by page structure, Chinese copy, spacing/density, header/nav behavior, card/sheet/dialog shape, interaction states, overflow/overlap, chart/calendar rendering, and route-specific affordances.
- Record findings in a task artifact, with route, screenshot reference, observed Flutter behavior, Web/audit expectation, severity, and suggested follow-up.
- Keep this task audit-only: record fix recommendations, but do not implement UI fixes or normalize unrelated existing changes.

## Acceptance Criteria

- [ ] A visual audit report exists under this task directory.
- [ ] The report covers all major routes and representative overlays listed above, or explicitly marks any route as blocked with the reason.
- [ ] Each finding includes severity (`P0`/`P1`/`P2`/`P3`), route/surface, evidence, and a concrete recommended fix.
- [ ] Screenshot artifacts or generated visual evidence are stored under this task directory when technically feasible.
- [ ] The report distinguishes strict parity gaps from acceptable native Flutter differences.
- [ ] No unrelated existing code changes are reverted.

## Out Of Scope

- Implementing UI fixes discovered by the audit.
- Expanding this task into a parity rework batch for any specific route or component.
- Pixel-perfect equality between browser and Flutter rendering.
- Production design changes that intentionally diverge from the Web app.
- Backend/API changes.

## Planning Review Gate

- Before `task.py start`, review that this task is audit-only and that severe visual parity issues will be recorded as follow-up recommendations rather than fixed inline. This is the recommended scope because the task's value is an evidence-backed parity report and the previous parity rework is still uncommitted; mixing fixes into the audit would make review and rollback harder.
