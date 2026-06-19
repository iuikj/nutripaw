# Flutter secondary flow pages parity

## Post-Audit Note

2026-06-19 follow-up audit found that these routes exist, but the current Flutter secondary-flow implementation still starts from demo/local state and should not be treated as full Web parity until API-backed behavior, Chinese copy, visual structure, and sheet/form details are checked against `.trellis/tasks/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md` and `.trellis/tasks/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`.

## Goal

Replicate the protected secondary Flutter flows that sit outside the main bottom tab shell.

## Pages and Surfaces In Scope

- `/onboarding/step1`
- `/onboarding/step2`
- `/onboarding/step3`
- `/profile/edit`
- `/pet/edit/:id`
- `/pet/:id/weight`
- `/dashboard/daily`
- plan detail modal/sheet surfaces used from summary/recipes/meals

## Requirements

- Preserve fullscreen route placement outside the bottom tab shell.
- Preserve page headers, safe areas, fixed footers/actions, body scroll behavior, and Android back navigation.
- Preserve form state and validation:
  - onboarding draft pet name/photo/species/breed/age/weight/gender/health data
  - profile edit avatar/name/phone/email display behavior
  - pet edit breed/age/weight/gender/allergens/health issues
  - weight record entry and history deletion
- Implement native image picker/camera for avatar flows.
- Use Flutter equivalents for current web pickers:
  - wheel picker
  - weight scale
  - date picker
  - tag select/chip input
- Preserve loading/error/empty states and toast/dialog feedback.
- Consume shared plan detail, weight sheet, field, picker, tag select, and skeleton components from `06-18-flutter-shared-page-components-parity`.
- Plan details should preserve nutrition/ingredient presentation and icon fallback behavior.
- The legacy `/planning` generation/loading flow is tracked separately by `06-18-flutter-legacy-planning-flow-parity`; do not let that route disappear between WebView and secondary-flow work.

## Acceptance Criteria

- [x] Onboarding step flow preserves draft data across steps and returns to the original referrer after completion.
- [x] Profile edit preserves avatar selection/upload behavior and partial-save error messaging.
- [x] Pet edit preserves delete confirmation, avatar upload, and validation/error states.
- [x] Weight trend preserves chart/list states, record sheet, latest/history logic, and delete confirmation.
- [x] Daily dashboard preserves selected-date logic, meal completion, weight recording, and navigation back target.
- [x] Plan detail sheets preserve ingredient icons, macro/micro nutrition presentation, and close behavior.
- [x] No protected route is left as scaffold placeholder copy or a generic Material page.

## References

- `apps/web/src/pages/OnboardingName.jsx`
- `apps/web/src/pages/OnboardingBasic.jsx`
- `apps/web/src/pages/OnboardingHealth.jsx`
- `apps/web/src/pages/ProfileEdit.jsx`
- `apps/web/src/pages/PetEdit.jsx`
- `apps/web/src/pages/WeightTrend.jsx`
- `apps/web/src/pages/DashboardDaily.jsx`
- `apps/web/src/pages/PlanDetails.jsx`
- `apps/web/src/components/WeightRecordSheet.jsx`
- `apps/web/src/components/EnhancedTagSelect.jsx`
- `apps/web/src/components/NumberPicker.jsx`
- `apps/web/src/components/ui/WheelPicker.jsx`
- `apps/web/src/components/ui/WeightScale.jsx`
