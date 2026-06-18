# Flutter toolchain and widget previewer setup

## Goal

Upgrade the Flutter development toolchain enough to use Flutter Widget Previewer, then add project preview conventions so reusable NutriPaw UI components can be reviewed outside full app flows before main tab page parity.

## Requirements

- Upgrade Flutter/Dart toolchain to the latest stable Widget Previewer-capable version.
- Update mobile frontend spec runtime notes after the upgrade.
- Validate workspace dependency compatibility after the toolchain change.
- Add a project-owned preview wrapper for pure UI components, e.g. `NutriPreviewApp`, that supplies theme, directionality, Material context, and stable mobile constraints.
- Add at least one `@Preview` target for a pure `mobile_design_system` widget.
- Keep `/design-system` as the runtime gallery and fallback surface.
- Document developer usage for VS Code + Flutter/Dart extensions and command-line preview startup.

## Acceptance Criteria

- [x] `flutter --version` reflects the upgraded version expected by the spec.
- [x] `flutter widget-preview start` can run from the relevant Flutter package root.
- [x] At least one NutriPaw component renders through Widget Previewer.
- [x] `/design-system` remains available as a normal app route.
- [x] No native plugin, secure storage, WebView, or live network dependency is required by preview targets.
- [x] Quality checks pass after the upgrade.

## Definition of Done

- `flutter pub get` passes.
- `dart run build_runner build` passes in `packages/mobile_api`.
- `flutter analyze` passes.
- `flutter test apps/mobile` passes.
- `flutter test packages/mobile_api` passes.
- `flutter test packages/mobile_core` passes.
- `flutter test packages/mobile_design_system` passes.
- `flutter build apk --debug` passes from `apps/mobile`.
- Mobile frontend specs are updated with the final toolchain version and preview workflow.

## Technical Approach

- Treat the toolchain upgrade as a dedicated pre-main-tabs task, not part of shell/auth parity.
- Prefer VS Code with Flutter and Dart extensions for day-to-day Flutter work; use Android Studio primarily for SDK and emulator management.
- Keep preview targets pure and mock-driven so they work in the Widget Previewer web environment.

## Out of Scope

- Migrating main tab pages.
- Replacing `/design-system` gallery.
- Adding previews for native plugin, WebView, secure storage, or live API flows.
- Upgrading unrelated frontend/backend dependencies unless required by the Flutter toolchain.

## Technical Notes

- Relevant skill: `flutter-add-widget-preview`.
- Relevant spec: `.trellis/spec/mobile-app/frontend/architecture-guidelines.md`.
- Relevant spec: `.trellis/spec/mobile-app/frontend/quality-guidelines.md`.
- Toolchain target selected during implementation: Flutter 3.44.2 stable with
  Dart 3.12.2.
- Android debug builds use Gradle 8.14.3, Android Gradle Plugin 8.11.1, and
  Kotlin Gradle Plugin 2.2.20.
- `apps/mobile/android/gradle.properties` disables Kotlin incremental
  compilation and uses in-process compiler execution to avoid Windows
  cross-drive Kotlin daemon cache path errors.
