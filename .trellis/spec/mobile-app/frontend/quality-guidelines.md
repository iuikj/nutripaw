# Flutter Quality Guidelines

## Required Checks

Run from the monorepo root after mobile changes:

```powershell
flutter pub get
cd packages/mobile_api
dart run build_runner build
cd ../..
flutter analyze
flutter test apps/mobile
flutter test packages/mobile_api
flutter test packages/mobile_core
flutter test packages/mobile_design_system
```

For Android or CI changes, also run:

```powershell
cd apps/mobile
flutter build apk --debug
cd ../..
```

Run Flutter quality commands serially on Windows. Flutter 3.44 native assets can
race when multiple `flutter test` / `flutter analyze` processes share the
workspace `build/unit_test_assets/NativeAssetsManifest.json`, causing a
`PathExistsException` even though the app code is valid.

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
- Widget Previewer requires Flutter 3.44.2 stable / Dart 3.12.2 or newer stable
  releases in this workspace.
- Start CLI previews from the pure package that owns the targets:
  `cd packages/mobile_design_system; flutter widget-preview start`.
- VS Code with the Flutter and Dart extensions is the preferred day-to-day
  preview environment; Android Studio remains useful for SDK/emulator work.
- Pure reusable widgets should add `@Preview` targets with
  `nutriPreviewWrapper` and `nutriPreviewTheme`. Previews do not replace widget
  tests.
- Do not put native plugin, WebView, secure storage, or live-network dependent
  widgets directly into Widget Previewer targets.

## Generated Code

- Commit generated Dart files when source DTOs or retrofit clients change.
- Do not hand-edit generated `*.g.dart` or `*.freezed.dart` files.
- If code generation changes dependency versions, review `pubspec.lock` for unexpected major jumps.
- With build_runner 2.15+, use `dart run build_runner build`; the old
  `--delete-conflicting-outputs` flag has been removed and is ignored.

## CI

- Flutter APK CI should upload `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`.
- Hosted release values must come from GitHub variables/secrets or workflow inputs, not committed local `.env` files.
- Old Capacitor Android and production CD tag triggers may remain disabled while Flutter APK testing is active; re-enable them only in a release-focused task.

## Scenario: Android Plugin Build Requirements

### 1. Scope / Trigger
- Trigger: adding Flutter plugins with Android native code, especially `flutter_local_notifications`, `webview_flutter_android`, `shared_preferences_android`, `image_picker_android`, or `flutter_secure_storage`.

### 2. Signatures
- App Gradle file: `apps/mobile/android/app/build.gradle.kts`
- Android plugin versions:
  - Gradle wrapper: `8.14.3`
  - Android Gradle Plugin: `8.11.1`
  - Kotlin Gradle Plugin: `2.2.20`
- Required `apps/mobile/android/gradle.properties` Kotlin settings on Windows:
  - `kotlin.incremental=false`
  - `kotlin.compiler.execution.strategy=in-process`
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
- Flutter 3.44 warns about future Built-in Kotlin requirements while the app
  and some plugins still apply KGP; this is a warning until Flutter enforces
  the migration.
- Kotlin incremental compilation is disabled because Windows builds can emit
  daemon cache path errors when Pub Cache and the Android project live on
  different drive roots.
- Parallel Flutter quality commands on Windows can collide while copying native
  asset manifests; rerun the failed command serially before treating it as a
  test or analyzer failure.
- These settings are app-level build contracts, not runtime feature flags.

### 4. Validation & Error Matrix
- Missing NDK override -> `requires Android NDK 27.0.12077973`.
- Missing desugaring -> `requires core library desugaring to be enabled for :app`.
- Multiple timed-out Gradle builds -> stale parallel `gradlew assembleDebug` processes may compete for the same `apps/mobile/build` outputs.
- `this and base files have different roots` from Kotlin daemon caches -> keep
  `kotlin.incremental=false` and `kotlin.compiler.execution.strategy=in-process`
  in `apps/mobile/android/gradle.properties`.

### 5. Good/Base/Bad Cases
- Good: `cd apps/mobile; flutter build apk --debug` produces
  `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`.
- Base: first local build may take several minutes while Gradle downloads and compiles plugin artifacts.
- Bad: retrying builds while prior Gradle wrapper processes are still running.

### 6. Tests Required
- `flutter analyze` must pass.
- `flutter test apps/mobile` and each `packages/mobile_*` test target must pass.
- `flutter build apk --debug` from `apps/mobile` must complete and produce a
  non-empty APK artifact.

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

## Scenario: Widget Tests Around Native Plugin Services

### 1. Scope / Trigger
- Trigger: adding Flutter pages or ViewModels that call native-plugin services
  such as `flutter_local_notifications`, WebView, secure storage, image
  picker, or platform calendar APIs.

### 2. Signatures
- Plugin service should expose a test seam, for example:
  ```dart
  static void debugSetEnabledForTests(bool value) {
    _enabled = value;
  }
  ```
- Widget tests disable the service in `setUpAll()` before pumping app routes.

### 3. Contracts
- Page and ViewModel tests may verify route, state, dialog, and handoff
  behavior without invoking a real platform channel.
- Production code still initializes and calls the plugin service normally.
- The disabled test path must be a no-op, not a fake success payload that hides
  route or state bugs.

### 4. Validation & Error Matrix
- Plugin call in widget test hangs or throws `MissingPluginException` -> add a
  test seam or inject a fake service.
- Test leaves timers or streams pending -> cancel the ViewModel command or
  choose the destructive dialog action before the test ends.
- Plugin notification tap route is changed -> keep at least one app/widget test
  for the native route target and cover device behavior in APK smoke testing.

### 5. Good/Base/Bad Cases
- Good: `PlanGenerationNotifications.debugSetEnabledForTests(false)` lets the
  `/planning` widget test assert the cancel dialog without opening notification
  platform channels.
- Base: a ViewModel unit test injects a fake service and asserts the command was
  requested.
- Bad: a widget test pumps a page that calls `FlutterLocalNotificationsPlugin`
  directly and then relies on `pumpAndSettle()` to finish.

### 6. Tests Required
- Page route tests assert visible route chrome and back/cancel behavior.
- ViewModel tests assert task state transitions and pending timer cleanup when
  generation loops are added or changed.
- Android plugin behavior still requires `flutter build apk --debug`; device
  smoke testing is required for permission prompts and notification tap
  deep-links.

### 7. Wrong vs Correct
#### Wrong
```dart
await FlutterLocalNotificationsPlugin().show(...);
```

#### Correct
```dart
await PlanGenerationNotifications.showCompletion(planId: planId);
```
