# Flutter Quality Guidelines

## Required Checks

Run from the monorepo root after mobile changes:

```powershell
flutter pub get
cd packages/mobile_api
dart run build_runner build --delete-conflicting-outputs
cd ../..
flutter analyze
flutter test apps/mobile
flutter test packages/mobile_api
flutter test packages/mobile_core
flutter test packages/mobile_design_system
```

For Android or CI changes, also run:

```powershell
flutter build apk --debug
```

## Testing Boundaries

- New design-system component -> widget test for rendering and primary
  interaction/state.
- New ViewModel business branch -> unit test loading/success/error and command
  transitions.
- New route/auth behavior -> app widget test.
- New business page -> cover loading skeleton, empty state, error state, and
  normal data.
- Integration tests are deferred until shell/auth, tab routing, and core flows
  stabilize; use them for end-to-end login, tab switching, weight record, and
  plan creation flows.

## Preview Workflow

- `/design-system` remains the runtime gallery and fallback component review
  surface.
- Upgrade Flutter and enable Widget Previewer in a dedicated pre-main-tabs
  task.
- After that upgrade, pure reusable widgets should add `@Preview` targets with
  a project-owned preview wrapper. Previews do not replace widget tests.
- Do not put native plugin, WebView, secure storage, or live-network dependent
  widgets directly into Widget Previewer targets.

## Generated Code

- Commit generated Dart files when source DTOs or retrofit clients change.
- Do not hand-edit generated `*.g.dart` or `*.freezed.dart` files.
- If code generation changes dependency versions, review `pubspec.lock` for unexpected major jumps.

## CI

- Flutter APK CI should upload `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`.
- Hosted release values must come from GitHub variables/secrets or workflow inputs, not committed local `.env` files.
- Old Capacitor Android and production CD tag triggers may remain disabled while Flutter APK testing is active; re-enable them only in a release-focused task.

## Scenario: Android Plugin Build Requirements

### 1. Scope / Trigger
- Trigger: adding Flutter plugins with Android native code, especially `flutter_local_notifications`, `webview_flutter_android`, `shared_preferences_android`, `image_picker_android`, or `flutter_secure_storage`.

### 2. Signatures
- App Gradle file: `apps/mobile/android/app/build.gradle.kts`
- Required Android block:
  ```kotlin
  android {
      ndkVersion = "27.0.12077973"
      compileOptions {
          isCoreLibraryDesugaringEnabled = true
      }
  }
  dependencies {
      coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
  }
  ```

### 3. Contracts
- Native Flutter plugins can require a higher Android NDK than Flutter's default `flutter.ndkVersion`.
- `flutter_local_notifications` requires core library desugaring for debug APK builds.
- These settings are app-level build contracts, not runtime feature flags.

### 4. Validation & Error Matrix
- Missing NDK override -> `requires Android NDK 27.0.12077973`.
- Missing desugaring -> `requires core library desugaring to be enabled for :app`.
- Multiple timed-out Gradle builds -> stale parallel `gradlew assembleDebug` processes may compete for the same `apps/mobile/build` outputs.

### 5. Good/Base/Bad Cases
- Good: `flutter build apk --debug` produces `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`.
- Base: first local build may take several minutes while Gradle downloads and compiles plugin artifacts.
- Bad: retrying builds while prior Gradle wrapper processes are still running.

### 6. Tests Required
- `flutter analyze` must pass.
- `flutter test apps/mobile` and each `packages/mobile_*` test target must pass.
- `flutter build apk --debug` must complete and produce a non-empty APK artifact.

### 7. Wrong vs Correct

#### Wrong
```kotlin
ndkVersion = flutter.ndkVersion
compileOptions {
    sourceCompatibility = JavaVersion.VERSION_17
}
```

#### Correct
```kotlin
ndkVersion = "27.0.12077973"
compileOptions {
    isCoreLibraryDesugaringEnabled = true
    sourceCompatibility = JavaVersion.VERSION_17
}
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
```
