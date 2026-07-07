# Visual Review - Flutter Web Pixel Replication Foundation

## Fixture

- Viewport: `390x844`
- Logical date: `2026-06-20`
- Selected pet: `小鸡毛`
- Web baseline: captured from local Vite at `http://127.0.0.1:5173`
- Current Flutter evidence: widget-test fallback screenshots, not Android-native release proof
- Flutter capture harness loads real CJK fonts and the Flutter Material Icons font before writing PNGs.

## Web Tokens Referenced

Known Web tokens from `apps/web/src/index.css`:

- Primary: `#A3D9A5`
- Secondary: `#FFE898`
- Accent blue: `#B2EBF2`
- Background light: `#FAFAF9`
- Surface light: `#FFFFFF`
- Text main light: `#2D3748`
- Text muted light: `#718096`
- Radius: `--radius-xl: 1.5rem`, `--radius-2xl: 2rem`, `--radius-3xl: 2rem`
- Shadows: `--shadow-soft: 0 4px 20px -2px rgb(0 0 0 / 0.05)`, `--shadow-medium: 0 8px 24px -4px rgb(0 0 0 / 0.1)`
- Calendar selected/today tokens: `#A3D9A5`, `#f3f4f6`, `#1f2937`, `0 2px 8px rgba(0, 0, 0, 0.1)`

## Gate

- Primary block edge drift target: `3-6px`
- Radius drift target: `2px`
- Font size drift target: `1px`
- Capture result: no `RenderFlex overflowed` output after the compact ingredient grid and WebParity sheet layering fixes.
- Sheet/drawer layering: Recipes ingredient sheet and auth drawer both cover the shell bottom nav in the current Flutter evidence.

## Evidence

| Surface | Web baseline | Flutter fallback | Comparison | Review |
| --- | --- | --- | --- | --- |
| Home initial | `screenshots/web/home-initial.png` | `screenshots/flutter/home-initial.png` | `screenshots/comparisons/home-initial-side-by-side.png` | Foundation pass for shared fixture state, Chinese pet/date copy, bottom nav shape, card radius, and primary color token. Remaining non-blocking drift: Flutter content density and meal-card structure still differ from Web by more than the `3-6px` page-polish target. |
| Calendar initial | `screenshots/web/calendar-initial.png` | `screenshots/flutter/calendar-initial.png` | `screenshots/comparisons/calendar-initial-side-by-side.png` | Foundation pass for fixed month/date state, selected-day treatment, calendar card radius, and bottom nav coverage. Remaining non-blocking drift: Flutter calendar/details panel hierarchy is denser and uses different action grouping. |
| Recipes ingredient sheet | `screenshots/web/recipes-ingredient-sheet.png` | `screenshots/flutter/recipes-ingredient-sheet.png` | `screenshots/comparisons/recipes-ingredient-sheet-side-by-side.png` | Foundation pass for modal layer, sticky footer, compact field grid, no bottom-nav bleed-through, and no overflow at `390x844`. Remaining non-blocking drift: icon picker tabs/glyph rendering and internal form spacing differ from the Web sheet. |
| Auth drawer | `screenshots/web/auth-drawer.png` | `screenshots/flutter/auth-drawer.png` | `screenshots/comparisons/auth-drawer-side-by-side.png` | Foundation pass for drawer/sheet layer, backdrop, rounded top frame, close affordance, input density, CTA color, and bottom nav coverage. Remaining non-blocking drift: header badge/copy spacing is close but not final pixel replication. |

## Commands Used For Evidence

- `node .trellis/tasks/07-07-07-07-flutter-web-pixel-replication-foundation/tools/capture_web_baselines.mjs`
- `flutter test .trellis/tasks/07-07-07-07-flutter-web-pixel-replication-foundation/tools/flutter_pixel_replication_capture_test.dart --update-goldens --reporter compact`
- `powershell -ExecutionPolicy Bypass -File .trellis/tasks/07-07-07-07-flutter-web-pixel-replication-foundation/tools/create_comparisons.ps1`

## Validation Summary

- Pass: `flutter pub get`
- Pass: `cd packages/mobile_api; dart run build_runner build` wrote 0 outputs
- Pass: `flutter analyze`
- Pass: `flutter test apps/mobile --reporter compact`
- Pass: `flutter test packages/mobile_design_system --reporter compact`
- Pass: `flutter test packages/mobile_api --reporter compact`
- Pass: `flutter test packages/mobile_core --reporter compact`
- Pass: `flutter test .trellis/tasks/07-07-07-07-flutter-web-pixel-replication-foundation/tools/flutter_pixel_replication_capture_test.dart --reporter compact`
- Pass: `node .trellis/tasks/07-07-07-07-flutter-web-pixel-replication-foundation/tools/capture_web_baselines.mjs`
- Pass: `cd apps/mobile; flutter build apk --debug`
- Pass: `npm run web:build`
- Known baseline failure: `npm run web:lint` still fails on existing Web lint debt listed in `.trellis/spec/web-app/frontend/quality-guidelines.md` (`public/runners/planGeneration.js`, unused `motion` imports, React hooks compiler rules, `react-refresh/only-export-components`, and related existing files). This run did not report errors in this task's changed Web files: `apps/web/src/api/index.ts`, `apps/web/src/mock/index.ts`, `apps/web/src/mock/data/ingredients.ts`, or `apps/web/src/mock/handlers/ingredients.ts`.
