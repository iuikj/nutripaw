# Android APK Build Guide

This guide documents the current monorepo APK flow.

## Overview

APK builds are handled by `.github/workflows/build-android.yml`.

Trigger:

```bash
git push origin vX.Y.Z
```

Manual trigger is also available from GitHub Actions with a version input.

Output:

- Debug APK artifact for testing.
- Release APK artifact when signing secrets are configured.
- GitHub Release assets on tag builds.

## Repository Shape

The old split-repository release flow is gone. The workflow checks out this repository once and builds from:

- frontend: `apps/web`
- Android project: `apps/web/android`
- version helper: `services/api/scripts/sync-version.sh`

Do not reintroduce cross-repository frontend checkout or `FRONTEND_REPOSITORY_TOKEN`.

## Required GitHub Environment

The APK job uses the `nutripaw-production` GitHub environment.

Optional signing secrets:

- `ANDROID_KEYSTORE_FILE`: base64-encoded keystore.
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

Vite build variables should be configured as environment variables:

- `VITE_API_BASE_URL`
- `VITE_ENABLE_SSE`
- `VITE_RECONNECT_DELAY`
- `VITE_AGUI_BASE_URL`
- `VITE_AGUI_AGENT_NAME`

## Signing

Create a keystore locally:

```bash
keytool -genkey -v -keystore release.keystore \
  -alias nutripaw \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000
```

Convert to base64:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("release.keystore")) > release.keystore.base64
```

Keep the keystore and passwords outside Git. Losing the release keystore means future updates to the same Android app cannot be signed with the same key.

## Local Debug Build

From the monorepo root:

```powershell
npm ci
npm --workspace apps/web run mobile:build:local
cd apps/web/android
.\gradlew.bat assembleDebug
```

Production-like local path:

```powershell
npm --workspace apps/web run mobile:build
cd apps/web/android
.\gradlew.bat assembleRelease
```

## Known CI Failure Modes

- AAR not found: npm workspaces hoisted `@capacitor/background-runner` to root `node_modules`; workflow must check both local and hoisted paths.
- Invalid Java home: project `gradle.properties` contains a local `org.gradle.java.home`; remove it and let `actions/setup-java` provide `JAVA_HOME`.
- Wrong API host in APK: Vite variables were changed after build or pointed to `localhost`.
- Gradle wrapper permission denied: workflow must `chmod +x android/gradlew`.
- Platform already exists: workflow must not unconditionally run `npx cap add android` when `apps/web/android` is committed.

## Verification

For a release tag, confirm:

- `Build Android APK` succeeds.
- Debug artifact exists.
- Release APK exists when signing secrets are configured.
- GitHub Release contains `app-debug.apk` and `app-release.apk` or their workflow-generated equivalents.
