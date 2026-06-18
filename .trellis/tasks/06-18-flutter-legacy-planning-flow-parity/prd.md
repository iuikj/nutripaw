# Flutter legacy planning flow parity

## Goal

Replicate the existing non-AG-UI `/planning` generation/loading flow in native Flutter. This is separate from the `/planning/detailed` AG-UI WebView island because it owns the legacy SSE progress lifecycle, cancellation, notifications, resume behavior, and summary handoff.

## Requirements

- Preserve `/planning` as a protected full-screen route outside the bottom tab shell.
- Match the current `Loading.jsx` page structure, progress cards, logs, week status grid, cancel confirmation, route transition, and empty/error handling.
- Implement the native equivalent of `PlanGenerationProvider` for this legacy preview flow:
  - start generation from pending special requirements
  - consume `/plans/stream` SSE events
  - handle task-created, node/progress, completed, and error events
  - persist/resume pending task state where the web flow does
  - use polling fallback where the web flow does
  - transform the backend result to the app plan summary model
  - update selected pet plan state after success
- Preserve Android back behavior:
  - in-progress generation blocks accidental route pop
  - cancel requires confirmation
  - completed/error states navigate according to the current web flow
- Preserve local notification behavior for long-running generation completion and notification-tap deep links.
- Use design-system primitives for progress, toast, confirm dialog, skeleton/spinner, and page chrome.
- Keep `/planning/detailed` and `/agui-test` WebView-first; do not mix AG-UI event rendering into this task.

## Acceptance Criteria

- [ ] `/planning` route exists as a protected full-screen Flutter route.
- [ ] Generation lifecycle matches the web state machine and user-facing copy closely enough for parity review.
- [ ] Cancel/back behavior matches the web route and confirm-dialog expectations.
- [ ] Completion hands off to `/plan/summary` with equivalent plan data.
- [ ] Error and retry states preserve user-facing messaging and toast behavior.
- [ ] Local notification completion and tap deep-link behavior are implemented or explicitly gated behind a follow-up if platform testing blocks it.
- [ ] `flutter analyze`, relevant tests, and `flutter build apk --debug` pass.

## Out of Scope

- Native AG-UI detailed generation timeline/fanout widgets.
- Background keep-alive/foreground-service redesign beyond current first-release notification behavior.
- System calendar write integration.

## Technical Notes

- This task depends on API repositories in `packages/mobile_api` and state controllers in `apps/mobile`.
- This task should be implemented after the shell/auth and shared interaction primitives are stable.
- Treat the legacy flow as product-visible until a later task retires it in favor of AG-UI detailed generation.

## References

- `apps/web/src/pages/Loading.jsx`
- `apps/web/src/context/PlanGenerationProvider.jsx`
- `apps/web/src/hooks/usePlanGeneration.js`
- `apps/web/src/pages/CreatePlan.jsx`
- `apps/web/src/pages/PlanSummary.jsx`
- `E:/pet-food-monorepo/.trellis/tasks/archive/2026-06/06-17-design-and-page-inventory/page-inventory.md`
- `E:/pet-food-monorepo/.trellis/tasks/archive/2026-06/06-17-design-and-page-inventory/component-design-token-inventory.md`
