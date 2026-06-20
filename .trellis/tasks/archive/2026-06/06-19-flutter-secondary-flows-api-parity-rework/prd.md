# Flutter secondary flows API parity rework

## Goal

Replace demo/local-only secondary-flow behavior with API-backed Flutter parity for onboarding, profile edit, pet edit, weight trend, daily dashboard, image upload, and related protected-route flows.

## Required Audit Inputs

- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.md`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/web-user-interaction-audit.json`
- `.trellis/tasks/archive/2026-06/06-19-flutter-parity-audit-component-research/flutter-parity-component-audit.md`

Relevant audit sections: Profile `/profile`, Login And Auth Entry, Onboarding `/onboarding/step1..3`, Profile Edit, Pet Edit, Weight Trend, Daily Dashboard, and `Profile And Secondary Flows` under Major Parity Gaps.

## Confirmed Facts

- Current Flutter secondary flows route to native pages, but the ViewModel starts from `SecondaryFlowState.demo()`.
- Several operations are therefore local-preview behavior rather than true backend/state parity.
- Image picking exists through `image_picker`, but upload/persistence parity needs route-by-route verification.
- Weight trend charting was deferred and `fl_chart` is recommended by the audit.

## Dependencies

- Depends on `06-19-flutter-sheet-drawer-parity-rework` for weight record sheet behavior.
- May depend on `06-19-flutter-home-parity-rework` for shared pet selector/header decisions if profile/home selection state overlaps.

## Requirements

- Remove demo-only state as the default for production secondary flows.
- Wire onboarding step 1/2/3 to the same persisted draft/referrer/API behavior described in the Web audit.
- Wire profile edit to real user profile load/update, inline errors, and successful route back to profile.
- Wire pet edit to real pet load/update/delete, avatar upload when present, destructive confirm, and correct profile navigation.
- Implement image picker/upload persistence behavior equivalent to Web/native expectations.
- Rebuild weight trend with API-backed data, record sheet integration, latest/mini trend states, and `fl_chart` for chart rendering unless a better existing chart primitive is found.
- Rebuild daily dashboard with audited cards/actions, selected-date behavior, and weight record integration.
- Restore protected-route and auth prompt behavior for unauthenticated access.
- Keep account deletion disabled only if product policy still requires it; otherwise document the API/product decision before implementation.
- Add integration or widget tests for onboarding draft continuation, profile edit, pet edit/delete, image upload state, weight record/chart, and daily dashboard navigation.

## Component/Library Policy

- Use existing API repositories/controllers where available; add repository methods only where the Web API contract requires them.
- Use `fl_chart` for weight trends unless implementation research finds an existing project chart primitive.
- Use `cached_network_image` only after auth header/cache-key behavior is defined.
- Reuse `image_picker`; update package version only with regression testing.

## Acceptance Criteria

- [x] Secondary flows no longer default to demo/local-only data in production paths.
- [x] Onboarding, profile edit, pet edit, weight trend, and daily dashboard match audited Web state transitions and route behavior.
- [x] Image pick/upload/persistence is verified for user and pet flows.
- [x] Weight trend uses a real chart and API-backed data.
- [x] Auth/protected-route prompts match Web behavior.
- [x] Tests cover main API-backed flows and destructive/validation paths.

## Out Of Scope

- Full Recipes, Calendar, Home, or Plan Summary page reworks.
- Backend endpoint redesign unless parity cannot be achieved with the existing API.
