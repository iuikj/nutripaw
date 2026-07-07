# Flutter Web pixel replication foundation implementation plan

## Preconditions

- Current task: `.trellis/tasks/07-07-07-07-flutter-web-pixel-replication-foundation`
- Parent: `.trellis/tasks/06-18-flutter-native-base-page-parity`
- Work inline; do not dispatch subagents.
- Read mobile and Web frontend specs before code edits.
- Run Flutter commands serially on Windows.

## Execution checklist

1. Planning and terminology
   - [ ] Add root `CONTEXT.md` with agreed terminology.
   - [ ] Confirm task metadata and artifacts are valid.
   - [ ] Start the Trellis task after artifacts are complete.

2. Baseline inspection
   - [ ] Inspect current Web mock/capture patterns and available scripts.
   - [ ] Inspect current Flutter capture harness from `06-24`.
   - [ ] Inspect current providers/date/demo data seams in mobile app.
   - [ ] Map each of the four target surfaces to Web source and Flutter source.

3. Parity fixture and clock
   - [ ] Add screenshot-only fixed fixture state.
   - [ ] Add injectable date/clock seam for date-sensitive UI.
   - [ ] Keep production/demo defaults unchanged unless explicitly overridden.

4. WebParity variants
   - [ ] Add/extend WebParity card/button/input/segmented variants.
   - [ ] Add/extend WebParity shell/header/bottom-nav mode.
   - [ ] Add/extend WebParity sheet/drawer frame and compact field mode.
   - [ ] Add focused widget tests for changed shared primitives.

5. Four foundation surfaces
   - [ ] Home initial uses parity fixture and WebParity shell/card/nav.
   - [ ] Calendar initial uses fixed date and Web-like month/selected panel.
   - [ ] Recipes ingredient sheet uses compact fields and a sheet covering bottom nav.
   - [ ] Auth drawer uses WebParity drawer frame/input/CTA density.

6. Evidence generation
   - [ ] Add task-owned Web capture command/script.
   - [ ] Add task-owned Flutter capture harness.
   - [ ] Generate `screenshots/web/*.png`.
   - [ ] Generate `screenshots/flutter/*.png`.
   - [ ] Generate `screenshots/comparisons/*-side-by-side.png`.
   - [ ] Write `visual-review.md`.

7. Validation
   - [ ] `flutter analyze`
   - [ ] `flutter test apps/mobile`
   - [ ] `flutter test packages/mobile_design_system`
   - [ ] `flutter test packages/mobile_api`
   - [ ] `flutter test packages/mobile_core`
   - [ ] task-owned Flutter screenshot capture test
   - [ ] Web screenshot capture command
   - [ ] `cd apps/mobile; flutter build apk --debug`

## Validation notes

- Android screenshots are not required for this slice. Record fallback status in `visual-review.md`.
- If Web capture cannot run because of local dev-server or mock limitations, record the exact blocker and keep task incomplete until resolved.
- If a capture emits `RenderFlex overflowed`, treat it as a failure unless it is explicitly deferred in `visual-review.md` with a follow-up reason.

## Rollback points

- Shared primitive variants should be additive; rollback should remove parity opt-ins before removing shared variant support.
- Keep fixture overrides isolated so they can be removed without changing production behavior.
