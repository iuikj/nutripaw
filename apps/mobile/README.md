# NutriPaw Mobile

Android-only Flutter client scaffold for NutriPaw.

## Local Configuration

Copy `.env.local.example` to `.env.local` for local development, or pass the same values with Flutter's `--dart-define` / `--dart-define-from-file` flags:

```powershell
flutter run --dart-define-from-file=.env.local
```

CI and release builds should use explicit `--dart-define` values rather than committed local `.env` files.

## Checks

Run from the repository root:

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
flutter build apk --debug
```
