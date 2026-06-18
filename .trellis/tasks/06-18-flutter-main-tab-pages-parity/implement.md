# Flutter main tab pages parity implementation plan

## Ordered checklist

- [x] Confirm prerequisite evidence: Widget Previewer/toolchain task is archived, current route shell is placeholder-based, and shared page components are available.
- [x] Upgrade `apps/mobile` routing from `ShellRoute` to `StatefulShellRoute.indexedStack`, preserving five bottom-nav slots and auth prompts.
- [x] Add main-tab feature folders using `<feature>_page.dart`, `<feature>_state.dart`, and `<feature>_view_model.dart`.
- [x] Add `packages/mobile_api` domain models and API/repository methods needed by pets, meals, calendar/todos, plans, ingredients, weights, and profile.
- [x] Implement Home, Calendar, Recipes, Create Plan, Plan Summary, and Profile pages with NutriPaw shared components, overlays, dialogs, toasts, skeletons, empty/error/data states, and route/query handoff where applicable.
- [x] Keep a page parity checklist mapping web sources/hooks/API/interactions/layout states to Flutter implementations.
- [x] Add or update focused Flutter tests for bottom-tab routing and representative page states/interactions.
- [x] Run required validation: `flutter pub get`, code generation if REST annotations change, `flutter analyze`, and relevant `flutter test` targets. Run debug APK build if time/tooling allows.

## Validation commands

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

Optional Android build gate:

```powershell
cd apps/mobile
flutter build apk --debug
cd ../..
```

## Risk notes

- `StatefulShellRoute.indexedStack` has app-wide navigation impact; test tab switching and protected tab auth prompt behavior.
- API endpoint names may differ from inferred web API helpers; keep response parsing defensive and page states graceful.
- Full backend-backed parity may be blocked by unavailable endpoint coverage. In that case, keep repository boundaries in place and clearly mark fallback/demo data as temporary.
- Avoid editing unrelated Trellis skill changes already present in the working tree.
