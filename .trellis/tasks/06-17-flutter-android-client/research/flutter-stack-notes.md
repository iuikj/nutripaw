# Flutter Stack Notes

## Local Repo Facts

- Current web frontend is `apps/web`: React 19, Vite 7, React Router 7, Tailwind CSS 4, Capacitor 8.
- Backend API lives in `services/api`.
- REST base path is `/api/v1`; AG-UI is `/langgraph` at host root.
- Web auth tokens are stored in localStorage keys `access_token` and `refresh_token`.
- AG-UI detailed plan generation reads `sessionStorage.pending_agui_plan_payload`.

## External References Consulted

- Flutter app architecture: `https://docs.flutter.dev/app-architecture`
- Flutter simple state management: `https://docs.flutter.dev/data-and-backend/state-mgmt/simple`
- Dart pub workspaces: `https://dart.dev/tools/pub/workspaces`
- Flutter package path dependencies: `https://docs.flutter.dev/packages-and-plugins/using-packages`
- Flutter Material widgets: `https://docs.flutter.dev/ui/widgets/material`
- FlexColorScheme package: `https://pub.dev/packages/flex_color_scheme`
- webview_flutter package: `https://pub.dev/packages/webview_flutter`

## Chosen Direction

- `apps/mobile` is the standalone Android Flutter app.
- `packages/mobile_api`, `packages/mobile_core`, and `packages/mobile_design_system` are top-level shared Dart packages.
- Use Riverpod + MVVM + feature-first organization.
- Use go_router + ShellRoute.
- Use Dio + retrofit.dart + freezed/json_serializable for API client code generation, while preserving handwritten auth/error/repository boundaries.
- Use Material 3 + FlexColorScheme + NutriPaw wrapper widgets for the UI foundation.
- Use WebView only for the AG-UI detailed generation island at first.
