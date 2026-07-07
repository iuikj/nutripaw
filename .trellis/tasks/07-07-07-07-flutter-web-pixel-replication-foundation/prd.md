# Flutter Web pixel replication foundation

## Goal

Establish the foundation for pixel-level Flutter replication of the existing Web mobile UI by making Web and Flutter screenshots state-comparable, introducing reusable WebParity visual variants, and validating four high-value foundation surfaces.

This task is a child of `06-18-flutter-native-base-page-parity`. It follows the completed screenshot-guided visual parity pass and prepares the app for stricter page-by-page Web pixel replication.

## User Value

The user wants Flutter Android screens to visually reproduce the Web mobile UI with concrete, repeatable evidence. The first slice must remove noisy differences caused by mismatched dates, fixture data, bottom-nav chrome, modal layering, and shared primitive styling before broader page polishing starts.

## Source Of Truth

- Prior plan: `.trellis/workspace/lyz/visual-check-2026-06-24/flutter-web-pixel-replication-plan.md`
- Prior task: `.trellis/tasks/archive/2026-07/06-24-flutter-screenshot-guided-visual-parity-rework/`
- Prior visual audit: `.trellis/tasks/archive/2026-06/06-20-flutter-visual-parity-audit/visual-audit.md`
- Mobile frontend specs: `.trellis/spec/mobile-app/frontend/`
- Web source pages and components under `apps/web/src/`
- Flutter native app under `apps/mobile/` and shared primitives under `packages/mobile_design_system/`

## Confirmed Decisions

- Create a new Trellis child task for this slice.
- Use a dedicated Parity Fixture rather than changing production demo data.
- Re-run Web baselines from the same seeded state instead of relying on old mismatched screenshots.
- Add WebParity variants/modes instead of changing every NutriPaw default globally.
- Validate with geometric tolerance and documented visual review, not raw pixel equality.
- First slice covers only:
  - Home initial
  - Calendar initial
  - Recipes ingredient sheet
  - Auth drawer
- Android device screenshots are not required for this slice. Widget-test Flutter screenshots are acceptable fallback evidence when clearly labeled.
- Add a root `CONTEXT.md` for shared terms; do not create an ADR unless a later irreversible trade-off requires one.

## Requirements

- Add a root `CONTEXT.md` defining Web Pixel Replication, Parity Fixture, Fallback Evidence, Web Baseline, and Current Flutter Evidence.
- Add task-owned planning and evidence artifacts under this task directory.
- Add a screenshot-only fixture/clock path that fixes:
  - viewport: `390x844`
  - logical date: `2026-06-20`
  - selected pet: `小鸡毛`
  - representative avatar, meal, plan, and auth context
- Web and Flutter screenshot captures must render comparable states for the four foundation surfaces.
- Add or extend reusable Flutter WebParity variants for the foundation layer:
  - scaffold/header/bottom nav
  - card/button/input/segmented controls
  - sheet/drawer frame
  - compact field mode for ingredient form grids
- Keep default production/demo behavior compatible unless a route explicitly opts into the parity variant or screenshot fixture.
- Generate task-owned evidence:
  - `screenshots/web/*.png`
  - `screenshots/flutter/*.png`
  - `screenshots/comparisons/*-side-by-side.png`
  - `visual-review.md`
- Visual review must record:
  - primary block edge drift target: `3-6px`
  - radius drift target: `2px`
  - font size drift target: `1px`
  - exact Web token usage where known
  - no `RenderFlex overflowed`
  - no bottom nav visible under sheet footers

## Acceptance Criteria

- [ ] Root `CONTEXT.md` exists and records the agreed terminology without implementation-heavy detail.
- [ ] Task has `prd.md`, `design.md`, and `implement.md`.
- [ ] Task status is moved to `in_progress` only after planning artifacts exist.
- [ ] Web and Flutter captures use a shared parity state for Home initial, Calendar initial, Recipes ingredient sheet, and Auth drawer.
- [ ] Flutter screenshot harness sets `390x844`, loads real CJK and Material icon fonts, and writes PNGs under this task directory.
- [ ] Web capture writes PNGs under this task directory.
- [ ] Comparison images are generated for all four foundation surfaces.
- [ ] Visual review documents geometric tolerance results and any remaining non-blocking differences.
- [ ] The ingredient sheet emits no overflow evidence at `390x844`.
- [ ] Modal sheets/drawers fully cover the shell bottom nav where Web does.
- [ ] Validation commands pass or exact blockers are recorded.

## Out Of Scope

- Full page-by-page pixel replication beyond the four foundation surfaces.
- Raw pixel-diff equality between browser and Flutter renderers.
- Release-grade Android device visual proof.
- Replacing established Flutter routing, state management, chart, or calendar packages solely for Web internals.
- Creating ADRs unless a later decision becomes hard to reverse and surprising without context.
