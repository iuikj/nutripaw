# PetLive Web Demo

Standalone PetLive investor Demo extracted from `apps/web`.

- No legacy account, Pet, Meal, Plan, AG-UI, CopilotKit, or REST providers are mounted.
- Product state is deterministic and persisted under standalone local-storage keys.
- The app owns its routes, fixtures, character assets, UI primitives, and build configuration.

Run from the repository root:

```powershell
npm run petlive-demo:dev
npm run petlive-demo:build
npm run petlive-demo:test
```

## Capacitor Android

This demo uses Capacitor only as a native Android shell. Its UI and state remain
standalone and deterministic; no legacy Web providers or native Capacitor APIs
are imported by the demo source.

From the repository root:

```powershell
npm install
npm run petlive-demo:mobile:build
Set-Location apps/web-petlive-demo/android
.\gradlew.bat assembleDebug
```

Capacitor 8 requires JDK 21. Gradle follows `JAVA_HOME`, so make sure it
points to a JDK 21 installation before running the wrapper:

```powershell
$env:JAVA_HOME = Split-Path (Split-Path (Get-Command java).Source)
java -version
```

The debug APK is written to
`apps/web-petlive-demo/android/app/build/outputs/apk/debug/app-debug.apk`.
Install it on a USB-connected Android phone with Android USB debugging enabled:

```powershell
$env:Path = "$env:ANDROID_HOME\platform-tools;$env:Path"
adb install -r .\app\build\outputs\apk\debug\app-debug.apk
```

For a connected device or emulator, `npm run petlive-demo:mobile:run` automatically
prefers a JDK 21 found on `PATH`, then builds, syncs, and asks Capacitor to install
the debug app. Use Android Studio with
`npm run petlive-demo:cap:android` when you need Logcat or device selection.

If multiple Android targets are connected, pass the target id to skip the
selection prompt:

```powershell
npm run petlive-demo:mobile:run -- --target d02448e0
```
