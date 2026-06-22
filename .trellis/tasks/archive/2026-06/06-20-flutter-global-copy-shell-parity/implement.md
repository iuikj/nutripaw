# Implementation Plan

## Pre-Implementation

- [x] Load `trellis-before-dev` for `mobile-app` before editing production code.
- [x] Re-check current dirty files before editing; do not revert unrelated Flutter parity WIP.
- [x] Search before changing shared labels/constants, especially route labels and repeated auth copy.

## Ordered Checklist

1. Font contract
   - [x] Add CJK font assets and source/license notes.
   - [x] Declare the font family in the relevant `pubspec.yaml`.
   - [x] Apply the font family through app/theme code.
   - [x] Add or update a focused test for the font-family contract.

2. Bottom-nav shell
   - [x] Replace English tab metadata with Chinese route identities.
   - [x] Preserve central plan status routing and protected-tab auth prompting.
   - [x] Align `NutriBottomNav` visual behavior with the Web icon-forward contract where feasible in this task.
   - [x] Update `apps/mobile/test/nutri_shell_test.dart`.
   - [x] Update app shell route tests in `apps/mobile/test/app_test.dart`.

3. Route guard and auth entry copy
   - [x] Localize route titles/context labels in `apps/mobile/lib/main.dart`.
   - [x] Localize `RestrictedPreview` title, body, CTA, and tooltip/copy in `auth_gate.dart`.
   - [x] Localize auth drawer title/subtitle usage in `auth_drawer_host.dart` if any English remains.
   - [x] Update protected tab and deep-link tests.

4. Auth panel
   - [x] Localize login/register/reset titles and descriptions.
   - [x] Localize field labels, helper text, validation errors, password visibility tooltips, reset/register code actions, primary/secondary buttons, and toasts.
   - [x] Keep mock controls understandable but clearly test/dev scoped.
   - [x] Update `/login` and auth back-stack tests.

5. Audit-named secondary chrome copy
   - [x] Localize static route headers and top-level actions for profile edit, pet edit, onboarding, weight trend, and daily dashboard.
   - [x] Avoid full layout/form-control parity work unless needed to keep tests coherent.
   - [x] Update focused app tests that currently assert English route/action labels.

6. Verification and cleanup
   - [x] Run `dart format` on touched Dart files.
   - [x] Run `flutter analyze`.
   - [x] Run `flutter test apps/mobile`.
   - [x] Run `flutter test packages/mobile_design_system` if theme or design-system package files changed.
   - [x] Run `cd apps/mobile; flutter build apk --debug`.
   - [x] Record any Android-device screenshot blocker if no emulator/device is available.

## Verification Results

- `flutter pub get` passed.
- `dart format --output=none --set-exit-if-changed apps/mobile/lib apps/mobile/test packages/mobile_design_system/lib packages/mobile_design_system/test .trellis/tasks/06-20-flutter-global-copy-shell-parity` passed with 0 changes.
- `flutter analyze` passed.
- `flutter test apps/mobile` passed.
- `flutter test packages/mobile_design_system` passed.
- `flutter test packages/mobile_core` passed.
- `flutter test packages/mobile_api` passed.
- `cd packages/mobile_api; dart run build_runner build` passed and wrote 0 outputs.
- `cd apps/mobile; flutter build apk --debug` passed and produced `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`.
- Android device/emulator screenshot capture was not run in this pass; validation used widget/app tests plus debug APK build.

## Risky Files / Rollback Points

- `apps/mobile/lib/main.dart`: route titles and tab metadata affect many tests and user flows.
- `apps/mobile/lib/shared/nutri_shell.dart`: layout changes affect all tab pages.
- `apps/mobile/lib/auth/auth_panel.dart`: broad copy updates can break test finders and validation flow.
- `apps/mobile/pubspec.yaml`: font asset declarations can fail `flutter pub get` or APK builds if paths are wrong.
- `packages/mobile_design_system/lib/src/nutripaw_theme.dart`: theme changes affect all design-system consumers.

Rollback each group separately if needed: font contract, bottom nav, route guard, auth panel, secondary chrome.

## Validation Commands

Run from the monorepo root unless noted:

```powershell
flutter pub get
dart format apps/mobile/lib apps/mobile/test packages/mobile_design_system/lib packages/mobile_design_system/test
flutter analyze
flutter test apps/mobile
flutter test packages/mobile_design_system
cd apps/mobile
flutter build apk --debug
cd ../..
```

If `packages/mobile_design_system` is not touched, its test target can be treated as optional but should still run if time allows because the app shell consumes its theme and primitives.
