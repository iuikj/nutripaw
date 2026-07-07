# Visual review

Date: 2026-07-04

## Fresh Flutter evidence

Fresh widget-test fallback screenshots were generated at `390x844` with real CJK and Material icon fonts by:

```powershell
flutter test .trellis/tasks/06-24-flutter-screenshot-guided-visual-parity-rework/tools/flutter_visual_capture_test.dart --update-goldens --reporter compact
flutter test .trellis/tasks/06-24-flutter-screenshot-guided-visual-parity-rework/tools/flutter_visual_capture_test.dart --reporter compact
```

The capture run emitted no `RenderFlex overflowed` evidence.

| Surface | Baseline evidence | Fresh Flutter evidence | Review result |
| --- | --- | --- | --- |
| Home | `evidence/comparisons/home-initial-side-by-side.png` | `screenshots/flutter/home-initial.png` | Chinese pet/meal copy, soft card treatment, checkbox meal rows, and raised center Plan nav are visible at phone width. |
| Calendar | `evidence/comparisons/calendar-initial-side-by-side.png` | `screenshots/flutter/calendar-initial.png` | Chinese month/week labels, selected-day treatment, legend, selected date panel, and footer nav remain readable without overlap. |
| Recipes | `evidence/comparisons/recipes-ingredients-side-by-side.png` | `screenshots/flutter/recipes-plans.png` | Flutter now captures the comparable recipe-list tab first. Ingredient-library parity remains separate from this first-pass state alignment. |
| Auth drawer | `evidence/comparisons/auth-drawer-side-by-side.png` | `screenshots/flutter/auth-drawer.png` | The sheet covers the shell, has a close affordance, Web-like input/CTA density, and no bottom-nav bleed-through. |
| Profile edit | `evidence/comparisons/profile-edit-side-by-side.png` | `screenshots/flutter/profile-edit.png` | Avatar editor, field order, pill fields, disabled email state, and fixed footer save CTA match the intended Web baseline shape. |
| Weight trend | `evidence/comparisons/weight-trend-side-by-side.png` | `screenshots/flutter/weight-trend.png`, `screenshots/flutter/weight-record-sheet.png` | The Web empty/no-record baseline is represented with a 90-day selector, empty chart block, history skeleton, and FAB add action. Populated history parity is not claimed. |
| Plan summary | `evidence/comparisons/plan-summary-side-by-side.png` | `screenshots/flutter/plan-summary-empty.png` | No-plan empty state is now the first comparable baseline. Populated plan parity is not claimed by this screenshot pass. |

## Validation

Commands run serially on Windows:

```powershell
flutter analyze
flutter test apps/mobile/test/app_test.dart --reporter compact
flutter test apps/mobile/test/nutri_shell_test.dart --reporter compact
flutter test packages/mobile_design_system/test/nutripaw_primitives_test.dart --reporter compact
flutter test apps/mobile --reporter compact
flutter test packages/mobile_design_system --reporter compact
flutter test packages/mobile_api --reporter compact
flutter test packages/mobile_core --reporter compact
flutter test .trellis/tasks/06-24-flutter-screenshot-guided-visual-parity-rework/tools/flutter_visual_capture_test.dart --reporter compact
cd apps/mobile
flutter build apk --debug
cd ../..
```

All commands passed. The APK build produced `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk` and printed only the existing future Kotlin Gradle Plugin migration warning.
