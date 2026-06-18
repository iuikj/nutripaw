# Flutter Directory Structure

## Ownership Boundaries

- `apps/mobile` owns the Android app entry, navigation shell, feature pages, and app-level providers.
- `packages/mobile_api` owns HTTP concerns: Dio, retrofit endpoints, generated DTOs, API envelope parsing, auth refresh boundaries, multipart upload boundaries, and repositories.
- `packages/mobile_core` owns cross-feature infrastructure such as configuration, secure token storage, and non-sensitive preferences.
- `packages/mobile_design_system` owns Material 3 theme setup, NutriPaw tokens, and reusable wrapper widgets.

## Local Patterns

- Use Dart pub workspaces with local path dependencies; do not introduce Melos until package orchestration needs exceed pub workspace support.
- Keep generated files beside their source files (`*.g.dart`, `*.freezed.dart`) and regenerate them with `dart run build_runner build --delete-conflicting-outputs`.
- Route app shell tabs through `go_router`; finish the current shell/auth pass on
  `ShellRoute`, then upgrade to `StatefulShellRoute.indexedStack` before main
  tab page parity so tab stacks preserve state.
- New feature pages live under `apps/mobile/lib/features/<feature>/` with
  `<feature>_page.dart`, `<feature>_state.dart`, and
  `<feature>_view_model.dart` split by default.
- Use project-owned design-system wrappers for page surfaces and controls instead of scattering raw theme assumptions through pages.

## Avoid

- Do not import from `apps/web` or `services/api` directly; the mobile/backend contract crosses HTTP only.
- Do not store access or refresh tokens in `shared_preferences`; use `flutter_secure_storage`.
- Do not put WebView bridge code into ordinary native page folders; isolate AG-UI WebView behavior behind a bridge boundary.
- Do not use `Controller` naming for Riverpod page state holders; use
  `ViewModel` to avoid confusion with Flutter text/scroll controllers and
  backend controllers.
- Do not add iOS/web/desktop platform folders during the Android-first phase unless a new task explicitly expands platform scope.
