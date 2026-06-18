# Flutter shell and auth parity

## Goal

Replicate the existing app shell, bottom navigation, auth guards, restricted previews, auth drawer/page flows, and Android back behavior in Flutter.

## Requirements

- Replace the current placeholder tab shell with the web-equivalent bottom navigation:
  - Home
  - Calendar
  - central Plan FAB/action slot
  - Recipes
  - Profile
- Preserve central plan FAB/bottom-nav behavior from `apps/web/src/components/layout/BottomNav.jsx`, including plan status routing:
  - idle -> `/plan/create`
  - generating -> `/planning`
  - completed -> `/plan/summary`
- Keep `/plan/summary` inside the tab shell route group and active under the Plan area, even though it is not a separate bottom-nav icon.
- Implement previewable tab routes for unauthenticated users, matching `PreviewableRoute` + `RestrictedPreview`.
- Implement strict protected behavior for onboarding/edit/detail routes, matching `ProtectedRoute`.
- Implement `/login` fallback page and auth drawer entry flow.
- Reuse shared auth composition for login/register/password reset; do not duplicate form logic between `/login` and the drawer.
- Preserve auth drawer rules from old COSS task:
  - near-fullscreen bottom drawer
  - contextual copy by trigger source
  - login/register/reset view transitions
  - Android back steps through auth views before closing
  - submitting state blocks interrupting back/close
  - keyboard-safe fields and submit action
  - mock-mode control only on `/login`, not in drawer
- Toast/dialog feedback must use mobile design-system services, not ad hoc widgets.
- The shell must use the shared page components produced by `06-18-flutter-shared-page-components-parity` rather than raw `NavigationBar` placeholders.

## Acceptance Criteria

- [ ] Opening `/` logged out shows Home without redirecting to `/login`.
- [ ] Tapping protected tab entries while logged out opens the auth drawer and preserves the intended target.
- [ ] Direct protected deep links show restricted handling and auth prompt.
- [ ] Login/register success closes auth and continues to the preserved route.
- [ ] Password reset returns to login state with expected prefilled identity behavior.
- [ ] Android back behavior matches the web app's route/drawer/back-stack expectations.
- [ ] Bottom nav has five visual action slots and plan status routing matches the web app.
- [ ] Keyboard focus hides or adjusts bottom navigation consistently with the existing mobile behavior.

## References

- `apps/web/src/App.jsx`
- `apps/web/src/components/layout/BottomNav.jsx`
- `apps/web/src/components/auth/AuthDrawer.jsx`
- `apps/web/src/components/auth/AuthPanel.jsx`
- `apps/web/src/context/AuthEntryProvider.jsx`
- `apps/web/src/pages/RestrictedPreview.jsx`
- `E:/Graduate/.trellis/tasks/archive/2026-05/05-13-auth-drawer-entry-flow/prd.md`
- `E:/Graduate/.trellis/tasks/archive/2026-05/05-14-optimize-auth-drawer-perf/prd.md`
