# Flutter screenshot-guided visual parity rework

## Goal

Rework the Flutter Android client visual parity using the 2026-06-24 side-by-side comparison screenshots as the primary planning evidence, so fixes are driven by visible Web-vs-Flutter gaps instead of broad parity claims.

## User Value

The user wants the Flutter app to look and feel intentionally aligned with the existing Web mobile UI. Keeping the comparison screenshots inside this Trellis task makes review concrete: every planned fix can point back to a visible difference and every acceptance check can compare against the same evidence.

## Source Of Truth

- Task-owned comparison screenshots copied from `.trellis/workspace/lyz/visual-check-2026-06-24/comparisons/` into `evidence/comparisons/`.
- Prior audit report: `.trellis/tasks/archive/2026-06/06-20-flutter-visual-parity-audit/visual-audit.md`.
- Prior Web interaction audit and component audit:
  - `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
  - `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
  - `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`
- Mobile frontend spec: `.trellis/spec/mobile-app/frontend/index.md`.
- Parent task: `.trellis/tasks/06-18-flutter-native-base-page-parity/`. This task is the visual-evidence follow-up needed before the parent task can close its "Screens are verified visually" acceptance.

## Visual Evidence Inputs

These screenshots are part of the task plan and must be used during implementation and review:

| Surface | Evidence | Planning notes |
| --- | --- | --- |
| Home | `evidence/comparisons/home-initial-side-by-side.png` | Align pet header/avatar, week card treatment, nutrition card visual style, Chinese meal copy, meal card density, and bottom navigation center action. |
| Calendar | `evidence/comparisons/calendar-initial-side-by-side.png` | Align month card density, weekday/month copy, selected-day treatment, plan/todo panel density, action buttons, and bottom navigation weight. |
| Recipes | `evidence/comparisons/recipes-ingredients-side-by-side.png` | First align captured state/tab because Web shows recipe plans while Flutter shows ingredient library; then compare tab control, grouping, filters, cards, and bottom navigation. |
| Auth drawer | `evidence/comparisons/auth-drawer-side-by-side.png` | Align sheet height, backdrop, drag handle, close affordance, header badge/copy, field shape/shadow, CTA treatment, and secondary account link placement. |
| Profile edit | `evidence/comparisons/profile-edit-side-by-side.png` | Align secondary-page header, avatar editor, form ordering/copy, input shape/shadow, fixed bottom CTA, and page density. |
| Weight trend | `evidence/comparisons/weight-trend-side-by-side.png` | First align fixture state because Web is empty/skeleton-like while Flutter has populated history; then compare title copy, summary card, segmented range control, chart card, history, and add action. |
| Plan summary | `evidence/comparisons/plan-summary-side-by-side.png` | First align fixture state because Web is empty while Flutter has a populated plan; then compare empty state and populated state separately. |

## Confirmed Facts

- A previous visual audit exists and recommends fixing global copy/shell, sheet layering, Home fidelity, secondary-flow forms, Calendar/Recipes density, and Plan Summary populated-state capture.
- The 2026-06-24 comparison screenshots cover seven high-value surfaces: Home, Calendar, Recipes, Auth drawer, Profile edit, Weight trend, and Plan Summary.
- Several screenshots are not directly comparable because Web and Flutter are in different app states:
  - Recipes: Web baseline is on the recipe-list state while Flutter is on ingredient-library state.
  - Weight trend: Web baseline appears empty/skeleton-like while Flutter has weight history.
  - Plan Summary: Web baseline is empty-state while Flutter has a populated plan.
- The task should not treat fixture/data differences as visual defects until state alignment is made explicit.
- Existing working tree has unrelated uncommitted changes; this task must not revert or normalize unrelated files.

## Product Decisions

- 2026-07-04: The user accepted the recommended state-alignment strategy. For state-mismatched surfaces, the first implementation target is to reproduce the Web baseline state exactly enough to make screenshot comparison fair before polishing richer Flutter populated states.
- Recipes first-pass target: align Flutter to the Web baseline's recipe-list/tab state before judging ingredient-library visual parity.
- Weight trend first-pass target: align Flutter to the Web baseline empty or no-record state before judging populated history visual parity.
- Plan Summary first-pass target: align Flutter to the Web baseline empty state before judging populated plan visual parity.
- Populated-state parity for Weight trend and Plan Summary remains in scope only after the Web baseline state is represented and reviewable.

## Requirements

- Use the task-owned side-by-side screenshots as mandatory planning evidence for each changed surface.
- Before changing each surface, identify whether the screenshot comparison is state-aligned. If not, either align fixture/mock state or document which state is being implemented first.
- Prioritize shared UI causes before page-specific polish:
  - bottom navigation and central plan action
  - Chinese copy and route subtitles
  - sheet/drawer frame, backdrop, safe-area, and CTA behavior
  - form field shape, density, and fixed footer CTA behavior
  - card radius, shadow/elevation, spacing, and icon/avatar treatment
- Rework only Flutter/mobile UI and tests needed for screenshot-guided parity; do not change backend behavior unless a test fixture or mock state explicitly requires it.
- Preserve acceptable native differences when they do not harm the Web parity contract, such as Flutter-native routing/scaffolding, chart/calendar libraries, and platform text rendering.
- Add or update focused validation so the critical surfaces can be checked at a phone viewport comparable to `390x844`.
- Record any surface that cannot be fairly compared because of unavailable fixture state, browser/emulator limits, or missing mock data.

## Acceptance Criteria

- [x] `evidence/comparisons/` contains the 2026-06-24 side-by-side screenshots used for the plan.
- [x] Each planned UI change references at least one task-owned comparison screenshot or explicitly explains why the screenshot state is not comparable.
- [x] Home, Calendar, Auth drawer, and Profile edit have screenshot-guided parity fixes or documented deferrals with reasons.
- [x] Recipes, Weight trend, and Plan Summary have explicit state-alignment decisions before visual differences are judged.
- [x] Shared shell/navigation, sheet/drawer, and form-field changes are implemented once through existing shared Flutter components where feasible.
- [x] Phone-width validation catches overflow/overlap for the changed sheets/forms.
- [x] Final review includes fresh visual evidence or screenshots for changed surfaces, compared against the task-owned inputs.
- [x] No unrelated user or generated changes are reverted.

## Out Of Scope

- Pixel-perfect equality between browser and Flutter rendering.
- Replacing established Flutter routing, chart, or calendar packages solely to mimic Web internals.
- Broad backend/API redesign.
- Reworking surfaces not represented in the 2026-06-24 comparisons unless they share a component directly changed by this task.
- Starting implementation before the planning artifacts are reviewed and the task is explicitly moved to `in_progress`.

## Planning Readiness

- No product/scope questions currently block implementation.
- The next session should briefly review `prd.md`, `design.md`, `implement.md`, then run `python ./.trellis/scripts/task.py start 06-24-flutter-screenshot-guided-visual-parity-rework` only when ready to enter implementation.
- Inline Codex implementation should load `trellis-before-dev` before editing code.
- After this task passes review, return to `06-18-flutter-native-base-page-parity` for parent-task acceptance, then to `06-17-flutter-android-client` for top-level Flutter Android client closeout.
