# Flutter scaffold and debug APK CI

## Goal

Create the first Flutter Android app scaffold and shared Dart package workspace for NutriPaw, with a GitHub Action that produces a downloadable debug APK.

## Requirements

- Add `apps/mobile` as the Flutter Android app.
- Add top-level shared packages:
  - `packages/mobile_api`
  - `packages/mobile_core`
  - `packages/mobile_design_system`
- Configure Dart pub workspaces and local path dependencies.
- Use Riverpod, go_router, Dio, retrofit.dart, freezed/json_serializable, build_runner, flutter_secure_storage, shared_preferences, FlexColorScheme, and webview_flutter where relevant to the scaffold.
- Configure Android release id `com.nutripaw.mobile` and debug id `com.nutripaw.mobile.dev`.
- Add local development `.env.example` / `.env.local` handling while ensuring release/CI values are injected separately.
- Add CI that runs dependency install, code generation, `flutter analyze`, `flutter test`, and `flutter build apk --debug`.
- Upload the debug APK as a workflow artifact, and optionally attach it to a GitHub Release when triggered by a tag.
- Temporarily restrict old automatic triggers in `.github/workflows/build-android.yml` and `.github/workflows/cd-production.yml` during Flutter APK testing.
- Add or update Trellis package metadata/spec entries for the new `mobile-app` package.

## Acceptance Criteria

- [ ] `apps/mobile` exists and builds a debug Android APK.
- [ ] Shared Dart packages exist at the top level and are consumed via path dependencies.
- [ ] `flutter analyze` and `flutter test` pass for the scaffold.
- [ ] GitHub Action can upload a debug APK artifact.
- [ ] Existing old workflows do not auto-run on Flutter test tags unless intentionally re-enabled.
- [ ] Trellis package discovery recognizes the new `mobile-app` package.

## Out of Scope

- Full page parity.
- Release signing.
- Native AG-UI rewrite.
- iOS support.

## Technical Notes

- Parent task: `06-17-flutter-android-client`.
- Current Trellis package list only includes `web-app` and `api`; this task must add `mobile-app`.
