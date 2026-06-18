# 新增 Flutter Android 客户端

## Goal

Add a standalone Flutter Android client for `宠膳师 / NutriPaw` while keeping the existing React/Vite/Capacitor web client and the FastAPI backend maintained in parallel.

## Requirements

- Create a new independent client under `apps/mobile`; do not replace or migrate `apps/web` in this task.
- Target Android only for the first release.
- Keep the backend at `services/api` as the shared long-term API contract.
- Use Flutter with `Riverpod + MVVM + feature-first` for app code.
- Use `go_router + ShellRoute` for routing, with bottom-tab shell routes separated from auth/onboarding/detail flows.
- Use an app package plus shared Dart packages:
  - `apps/mobile`
  - `packages/mobile_api`
  - `packages/mobile_core`
  - `packages/mobile_design_system`
- Prefer Dart official pub workspaces and local path dependencies; do not introduce Melos unless later package orchestration requires it.
- Implement `packages/mobile_api` with Dio, retrofit.dart, freezed/json_serializable, and build_runner.
- Keep auth refresh, API envelope parsing, multipart upload, dynamic plan payloads, and repositories as explicit handwritten boundaries around generated DTO/endpoints.
- Use local `.env` for development convenience, but use CI/dart-define injection for release or hosted build values.
- Store access/refresh tokens in `flutter_secure_storage`; use `shared_preferences` for non-sensitive preferences; defer structured offline database/cache.
- Use Material 3 + FlexColorScheme + project-owned wrapper widgets as the UI base.
- Prefer mature Flutter component libraries where they solve page-level UI needs cleanly, while keeping NutriPaw design tokens and wrapper conventions authoritative.
- Define Flutter Android ids independently from the existing Capacitor app:
  - release: `com.nutripaw.mobile`
  - debug: `com.nutripaw.mobile.dev`
- First native capabilities:
  - image picker/camera for user and pet avatars
  - Android back behavior
  - local notifications for long-running plan generation/completion
  - network security config for local HTTP debugging and production HTTPS
- Defer system calendar write integration and Android background keep-alive to later tasks.
- Treat the AG-UI detailed generation UI as a WebView island first, not a full native rewrite.
- Add a Flutter Android GitHub Action that builds and uploads a debug APK.
- During Flutter APK testing, disable or restrict old automatic triggers for the existing Capacitor Android and production CD workflows so tag pushes do not run the old release paths accidentally.

## Acceptance Criteria

- [ ] A scaffold task exists for `apps/mobile`, `packages/mobile_*`, workspace wiring, and debug APK CI.
- [ ] A WebView bridge task exists for AG-UI detailed generation.
- [ ] A design and page inventory task exists for extracting existing pages, components, interactions, logic chains, and design rules from `apps/web`.
- [ ] A native page migration plan task exists for prioritizing Flutter-native page work.
- [ ] A COSS-equivalent interaction primitive task exists for drawers/sheets, toasts, dialogs, collapsibles, fields, menus, pickers, skeletons, Android back, and keyboard-safe behavior.
- [ ] A native base-page parity task exists and includes shared page components, shell/auth, main tab pages, secondary flows, and the legacy `/planning` generation flow.
- [ ] The parent task records the agreed architecture, technology stack, and staged migration boundaries.
- [ ] Later implementation can proceed without re-asking the same stack and structure questions.

## Definition of Done

- Requirements are persisted in Trellis task files.
- Child tasks are linked to this parent task.
- Technical decisions that affect future maintainability are captured as ADR-lite notes or task requirements.
- No product code implementation is required by this planning task.

## Technical Approach

The Flutter client will be a long-lived peer client, not a wrapper replacement for `apps/web`. The first Android implementation should establish the app shell, shared packages, API client, design system, storage, and CI. Complex AG-UI plan generation should be bridged through a trusted WebView page while native Flutter pages are planned and migrated incrementally.

## Decision (ADR-lite)

**Context**: The existing frontend is a Vite + React + Capacitor mobile-shaped app with substantial AG-UI streaming UI, token refresh behavior, mock mode, design tokens, Android packaging, and native plugin usage. A full immediate native Flutter rewrite would risk getting stuck on the most complex streaming page before the Android client shell exists.

**Decision**: Build a standalone Android Flutter client under `apps/mobile`, backed by shared Dart packages. Use native Flutter for the app shell and ordinary product pages, but embed the existing AG-UI detailed generation page as a WebView island first. Use debug APK CI for early distribution.

**Consequences**: The project gets a real Flutter foundation without losing the working AG-UI UI. Login/session bridging and trusted-origin rules become explicit bridge responsibilities. A later task must migrate AG-UI widgets natively if full Flutter parity is required.

## Subtasks

- `06-17-flutter-scaffold`: scaffold `apps/mobile`, shared packages, core dependencies, config, and debug APK CI.
- `06-17-webview-agui-bridge`: implement AG-UI WebView island, token/payload injection, and JS channel callbacks.
- `06-17-design-and-page-inventory`: extract existing web pages, components, interaction logic, API flow, and design language.
- `06-17-native-page-migration-plan`: prioritize native Flutter page migration and define parity criteria.
- `06-18-flutter-coss-interaction-primitives`: build Flutter equivalents for the COSS/Base UI interaction layer used by pages.
- `06-18-flutter-native-base-page-parity`: implement native Flutter parity for base pages, split into shell/auth, shared page components, main tabs, secondary flows, and the legacy planning flow.

## Out of Scope

- Replacing or deleting `apps/web`.
- iOS support in the first release.
- Flutter Web/Desktop support.
- Full native AG-UI timeline/fanout/widget rewrite in the scaffold phase.
- System calendar write integration in the first native capability set.
- Loose redesign of existing base pages; native pages should reproduce current structure, positions, and interaction logic unless a later product decision changes the design.
- Release signing and production Play distribution in the first APK workflow.

## Technical Notes

- Existing frontend package: `apps/web` (`web-app`) using React 19, Vite 7, Tailwind CSS 4, React Router 7, Capacitor 8.
- Existing backend package: `services/api` (`api`) with REST prefix `/api/v1/*` and AG-UI endpoint `/langgraph`.
- Existing Web auth storage keys: `localStorage.access_token`, `localStorage.refresh_token`.
- Existing AG-UI handoff key: `sessionStorage.pending_agui_plan_payload`.
- Existing Capacitor Android ids: release `com.nutripaw.app`, debug `com.nutripaw.app.dev`; Flutter must use independent ids for coexistence.
- Existing workflows: `.github/workflows/build-android.yml` and `.github/workflows/cd-production.yml`.
- `task.py create --package mobile-app` failed because Trellis does not yet know a `mobile-app` package; adding the mobile package to Trellis config/specs belongs in the scaffold task.

## Research References

- [`research/flutter-stack-notes.md`](research/flutter-stack-notes.md) - short references for Flutter architecture, pub workspaces, WebView, routing, and UI foundation choices.
