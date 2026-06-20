# Flutter plan summary detail parity rework

## Goal

Restore Flutter Plan Summary and meal detail behavior so generated plans, week selection, nutrition sections, expandable guidance, meal timeline, save/apply flow, and detail overlays match the original Web route.

## Required Audit Inputs

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Relevant audit sections: Plan Summary `/plan/summary`, Plan Details, Create Plan `/plan/create`, Detailed AG-UI Planning `/planning/detailed`, and `Plan Summary` under Major Parity Gaps.

## Confirmed Facts

- Current Flutter plan summary exists but is simplified compared with Web.
- The Web route includes no-result handling, week selector, nutrition summaries, expandable principles/suggestions, meal rows, meal detail overlay, confirm/save/apply fallback behavior, retry/create navigation, and pending-save semantics.
- Detailed generation remains a WebView island candidate and should not be rewritten here.

## Dependencies

- Depends on `06-19-flutter-sheet-drawer-parity-rework` for meal detail overlay/sheet behavior.

## Requirements

- Restore Chinese copy and audited visual hierarchy for Plan Summary.
- Support plan loading from route state or equivalent selected-plan context used by Recipes View action.
- Implement no-result, loading, error, and pending-save states described in the Web audit.
- Rebuild week tabs/selector and meal timeline/list structure.
- Restore nutrition sections and expandable principles/suggestions.
- Rebuild meal row tap to open a Web-like `PlanDetails` overlay with header, close behavior, ingredient icons, macro cards, micronutrients, and bounded scroll.
- Implement save/apply CTA behavior, including `plansApi.confirmPlan`, active-plan updates, local fallback on confirm failure, and correct toast semantics.
- Implement retry/create actions that reset generation and route to plan create.
- Verify Create Plan payload compatibility for preview/detailed branches if needed to make Summary state correct.
- Add widget tests for week switching, expandable sections, meal detail opening, save/apply success/fallback, and retry/create routing.

## Component/Library Policy

- Reuse project cards, buttons, chips, markdown, toasts, and shared sheet primitives.
- Keep `webview_flutter` for detailed AG-UI planning; do not switch to `flutter_inappwebview` unless a concrete bridge limitation is found.
- Avoid new chart/table dependencies unless required by audited Summary content.

## Acceptance Criteria

- [ ] Plan Summary page states and Chinese copy match audited Web behavior.
- [ ] Week selector, nutrition sections, principles/suggestions, and meal timeline are present and interactive.
- [ ] Meal detail overlay matches audited structure and uses the shared sheet/overlay contract.
- [ ] Save/apply and retry/create actions match Web API, fallback, toast, and navigation behavior.
- [ ] Recipes View route can open the intended summary context.
- [ ] Widget tests cover main interactions and fallback paths.

## Out Of Scope

- Native replacement for detailed AG-UI planning.
- Recipes saved-plan grouping implementation, except route compatibility.
- Calendar and Home page parity.
