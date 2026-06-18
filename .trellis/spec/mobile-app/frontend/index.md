# Mobile App Frontend Guidelines

This layer covers the Flutter Android app in `apps/mobile` plus the shared Dart packages in `packages/mobile_*`.

## Package Facts

- Package path: `apps/mobile`
- Runtime: Flutter 3.32, Dart 3.8, Android only for the first release; upgrade for Widget Previewer is tracked as a separate pre-main-tabs task
- State/routing: Riverpod `ViewModel` naming, feature-first MVVM boundaries, `go_router`, and `StatefulShellRoute.indexedStack` for bottom tabs before main tab page parity
- Shared packages: `packages/mobile_api`, `packages/mobile_core`, `packages/mobile_design_system`
- API contract: FastAPI backend at `services/api`, REST base `/api/v1`, AG-UI host root `/langgraph`

## Source Map

- `apps/mobile/lib/`: Flutter application shell, routing, feature screens, and providers
- `packages/mobile_api/lib/`: Dio/retrofit API client, generated DTOs, API envelope parsing, repositories
- `packages/mobile_core/lib/`: app configuration, secure token storage, non-sensitive preferences, shared utility contracts
- `packages/mobile_design_system/lib/`: Material 3/FlexColorScheme theme, design tokens, and project-owned wrapper widgets

## Read Before Coding

| Guide | Use When |
| --- | --- |
| [Directory Structure](./directory-structure.md) | Adding app features, shared packages, generated code, or Android files |
| [Architecture Guidelines](./architecture-guidelines.md) | Adding feature pages, ViewModels, repositories, state, route guards, page states, formatting, image, or preview/tooling conventions |
| [Design-System Primitives](./design-system-primitives.md) | Adding Flutter-native pages, shared UI wrappers, overlays, fields, menus, pickers, or loading states |
| [Configuration](./configuration.md) | Adding env/dart-define values, token storage, local HTTP, or WebView host values |
| [Quality Guidelines](./quality-guidelines.md) | Before verification, CI changes, or commits |

## Quality Check

Run from the monorepo root:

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
