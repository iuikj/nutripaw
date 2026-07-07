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

## Scenario: Production CJK Font Contract

### 1. Scope / Trigger
- Trigger: adding or expanding Chinese-first Flutter UI copy, route chrome, or
  screenshot evidence where CJK glyph coverage must be reliable on Android.

### 2. Signatures
- App font asset directory:
  `apps/mobile/assets/fonts/<font-family>/`
- App `pubspec.yaml` declaration:
  `flutter.fonts[].family`
- App/theme wiring:
  `NutriPawTheme.light(fontFamily: '<family>')` and
  `NutriPawTheme.dark(fontFamily: '<family>')`

### 3. Contracts
- Do not rely on emulator/device system fonts for first-release Chinese text.
- Bundle an OFL-compatible CJK font or another explicitly approved licensed
  asset with source and license notes stored beside the font file.
- Keep `uses-material-design: true` so Flutter Material Icons continue to load
  through Flutter's Material icon asset path.
- Keep the design-system theme default font optional; app-level code supplies
  the app font family so package previews/tests can still run without app
  assets.

### 4. Validation & Error Matrix
- Chinese text renders as square glyphs in app or widget screenshots -> add or
  fix the bundled app font family before claiming visual parity.
- `pubspec.yaml` declares a missing font path -> `flutter pub get` or APK build
  fails; fix the path instead of falling back to system fonts.
- Material icons render as boxes after font changes -> verify
  `uses-material-design: true` remains enabled and Material icon fonts were not
  replaced.

### 5. Good/Base/Bad Cases
- Good: app declares `NutriPawCjk`, applies it through `NutriPawTheme`, tracks
  `OFL.txt`, and tests the theme text family.
- Base: a task-owned screenshot harness loads a real local CJK font while the
  production app font contract is not yet in scope.
- Bad: screenshots depend on a Windows font path while Android production
  rendering still has no bundled CJK font.

### 6. Tests Required
- App/widget test asserts the app theme exposes the expected CJK font family.
- `flutter pub get`, `flutter analyze`, relevant widget tests, and
  `cd apps/mobile; flutter build apk --debug` must pass after changing font
  declarations or theme wiring.

### 7. Wrong vs Correct
#### Wrong
```dart
theme: NutriPawTheme.light(),
darkTheme: NutriPawTheme.dark(),
```

#### Correct
```dart
theme: NutriPawTheme.light(fontFamily: nutriPawCjkFontFamily),
darkTheme: NutriPawTheme.dark(fontFamily: nutriPawCjkFontFamily),
```

## Scenario: Visual Audit Screenshot Captures

### 1. Scope / Trigger
- Trigger: producing Flutter visual-parity evidence when no Android device or
  emulator is available and widget-test screenshots are used as fallback
  artifacts.
- Also applies to Web pixel-replication foundation tasks that compare Web
  baselines and Flutter WebParity fallback screenshots.

### 2. Signatures
- Task-owned capture harness:
  `.<task-dir>/tools/*_visual_capture_test.dart`
- Screenshot output:
  `.<task-dir>/screenshots/flutter/*.png`
- Pixel-replication fixture override:
  `parityFixtureProvider.overrideWithValue(ParityFixture.foundation)`
- WebParity wrapper:
  `NutriPawVisualVariantScope(variant: NutriPawVisualVariant.webParity, child: ...)`

### 3. Contracts
- Prefer Android device/emulator screenshots for final visual parity claims.
- If widget-test screenshots are used, label them as fallback evidence in the
  report.
- Pixel-replication foundation captures must pin the fixture state before
  comparing pages: viewport `390x844`, logical date, selected pet, and the same
  representative plan/meal/auth context on both Web and Flutter.
- Flutter fallback captures for Web replication should wrap the app in
  `NutriPawVisualVariantScope.webParity` and inject `ParityFixture.foundation`
  explicitly. Do not alter production demo defaults just to make screenshots
  match.
- Load a real text font and the Flutter Material Icons font in the capture
  harness; default test fonts can render CJK copy and icons as square glyphs,
  which makes visual evidence misleading.
- Keep capture helpers task-owned unless they become a reusable project tool.
- Treat `RenderFlex overflowed` output during capture as audit evidence. Record
  the surface, viewport, and widget/file path in the report instead of silently
  ignoring it.
- Compact two-column form grids in sheet captures should use
  `NutriFieldDensity.compact` plus a stable grid aspect ratio. A 390-wide
  ingredient-form overflow is a blocker, not a cosmetic difference.
- Sheets and drawers in WebParity captures must not reveal the shell bottom nav;
  verify layer ordering with screenshots and a focused widget test when the
  sheet is opened from a nested tab context.

### 4. Validation & Error Matrix
- CJK copy or icons render as square glyphs -> load real fonts before capturing.
- Android device unavailable -> mark screenshots as widget-test fallback, not
  Android-native proof.
- Capture emits `RenderFlex overflowed` -> include it as a visual finding and
  add a future widget test around the affected surface.
- Web baseline and Flutter screenshot use different dates or pets -> add an
  explicit parity fixture/clock seam before visual review.
- WebParity sheet footer shows app bottom nav underneath -> use the root
  navigator for the WebParity sheet path and add a nested shell/footer
  regression test.

### 5. Good/Base/Bad Cases
- Good: task-owned capture test sets `390x844`, loads fonts, saves PNGs under
  the task directory, and reports overflow as a finding.
- Good: Web and Flutter captures both use `2026-06-20`, pet `小鸡毛`, write
  `screenshots/web/*.png`, `screenshots/flutter/*.png`, and generate
  `screenshots/comparisons/*-side-by-side.png` before writing
  `visual-review.md`.
- Base: browser/Web screenshots prove the Web baseline while Flutter fallback
  screenshots prove native layout structure only.
- Bad: report claims Android parity from widget-test screenshots or leaves
  unreadable square-glyph screenshots as the only evidence.
- Bad: a page changes production demo data or global component defaults only to
  satisfy a screenshot fixture.

### 6. Tests Required
- Re-run the capture harness after formatting or locator changes.
- Verify every screenshot path referenced by the report exists.
- Run the task-owned Web capture command, Flutter capture command, comparison
  generator, `flutter analyze`, relevant Flutter test targets, and
  `cd apps/mobile; flutter build apk --debug` before claiming the visual gate.

### 7. Wrong vs Correct

#### Wrong
```dart
await expectLater(find.byType(MyApp), matchesGoldenFile('route.png'));
```

#### Correct
```dart
await loadRealAuditFonts();
await tester.binding.setSurfaceSize(const Size(390, 844));
await expectLater(
  find.byKey(captureRootKey),
  matchesGoldenFile('screenshots/flutter/route.png'),
);
```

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
