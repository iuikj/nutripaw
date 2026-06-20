# Flutter home parity rework

## Goal

Rebuild the Flutter Home tab to match the original Web Home page's pet-centric header, Chinese copy, calendar preview, no-pet/no-plan states, active-plan cards, weight actions, and meal detail overlays.

## Required Audit Inputs

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Relevant audit sections: Home `/`, Shared Visual Contract, Drawer And Sheet Contract, and `Home` under Major Parity Gaps.

## Confirmed Facts

- Current Flutter Home header is generic rather than the Web pet selector header.
- Current Flutter calendar preview is a generated seven-day strip and lacks the Web expanded month behavior.
- Current Home empty states and meal detail sheet are simplified.
- Weight sheet and meal/detail overlays depend on the shared sheet/drawer rework.

## Dependencies

- Depends on `06-19-flutter-sheet-drawer-parity-rework` for weight record and meal detail sheet behavior.
- Should reuse calendar components or decisions from `06-19-flutter-calendar-parity-rework` where possible, but does not need to wait for the full Calendar page if a shared preview component is planned explicitly.

## Requirements

- Restore the Web pet-centric sticky header with avatar/name/status dot and pet selector behavior.
- Replace English/native-preview copy with audited Chinese user-facing copy.
- Implement Web no-pet and no-plan visual CTA states, including correct auth/pet routing prompts.
- Rebuild calendar preview as collapsible week strip plus expanded month preview where the Web audit requires it.
- Restore active-plan nutrition progress, meal cards, meal status, and unlocked weight/action cards.
- Weight trend card routes to the selected pet's weight trend when available and prompts correctly when not.
- Record weight opens the reworked weight sheet.
- Meal card tap opens a parity meal detail overlay/sheet with ingredient icons, macro cards, micronutrients, close behavior, and scroll bounds.
- Keep unauthenticated preview behavior aligned with Web `PreviewableRoute` rules.
- Add widget tests for pet selector, no-pet/no-plan CTA routing, calendar expand/tap behavior, weight actions, and meal detail opening.

## Component/Library Policy

- Reuse existing product widgets when they can be made faithful instead of replacing them wholesale.
- Reuse `fl_chart` later for weight trend only if this task includes chart display; otherwise defer the chart to secondary-flow/weight parity.
- Reuse the shared sheet contract; do not create Home-specific modal containers.

## Acceptance Criteria

- [ ] Home header, copy, spacing, and primary states match audited Web behavior.
- [ ] No-pet/no-plan flows route or prompt exactly as the audit describes.
- [ ] Calendar preview supports audited collapsed/expanded behavior.
- [ ] Active-plan meal/nutrition/weight sections match the Web structure and actions.
- [ ] Meal detail and weight record actions use the shared sheet contract.
- [ ] Widget tests cover the main Home interactions.

## Out Of Scope

- Full Calendar tab implementation.
- Full weight trend page charting unless required for Home card parity.
- Replacing the AG-UI detailed planning WebView.
