# Flutter screenshot-guided visual parity rework implementation plan

## Preconditions

- The user accepted the recommended state-alignment default on 2026-07-04.
- This task is a child of `06-18-flutter-native-base-page-parity`; finish and review this screenshot-guided pass before closing that parent task, then return to `06-17-flutter-android-client` for the final top-level closeout.
- Next session should review `prd.md`, `design.md`, and this plan, then start the task only when ready to implement:
  ```powershell
  python ./.trellis/scripts/task.py start 06-24-flutter-screenshot-guided-visual-parity-rework
  ```
- Read mobile frontend guidelines before editing code:
  - `.trellis/spec/guides/index.md`
  - `.trellis/spec/mobile-app/frontend/index.md`
  - `.trellis/spec/mobile-app/frontend/design-system-primitives.md`
  - `.trellis/spec/mobile-app/frontend/quality-guidelines.md`
- Treat `evidence/comparisons/` as required review input.
- Inline Codex implementation should load `trellis-before-dev` before code edits.

## Execution checklist

1. Baseline inspection
   - [x] Inspect current Flutter shell, shared sheet/drawer, form field, CTA, card, and page header primitives.
   - [x] Search for existing tokens/helpers before changing values.
   - [x] Map each screenshot gap to shared component vs page-specific code.

2. State alignment decisions
   - [x] Recipes first-pass target: Web recipe-list/tab state.
   - [x] Weight trend first-pass target: Web empty/no-record state.
   - [x] Plan Summary first-pass target: Web empty state.
   - [x] Document any state that remains unavailable for fair visual comparison.

3. Shared shell and navigation pass
   - [x] Align bottom nav Chinese labels, icon weight, active states, and raised central plan action using `home-initial-side-by-side.png` and `calendar-initial-side-by-side.png`.
   - [x] Verify the shell change does not visually fight modal sheets.

4. Shared sheet/drawer and form pass
   - [x] Align auth drawer frame, backdrop, drag handle, close affordance, height, copy density, and CTA/link placement using `auth-drawer-side-by-side.png`.
   - [x] Align form fields and fixed footer CTA behavior using `profile-edit-side-by-side.png`.
   - [x] Add phone-width overflow/overlap coverage for high-risk sheets/forms.

5. Home page pass
   - [x] Align pet header/avatar, week card, nutrition card, meal card copy/density, and card treatment using `home-initial-side-by-side.png`.
   - [x] Keep data behavior unchanged unless fixture state blocks visual review.

6. Calendar page pass
   - [x] Align month card density, Chinese weekday/month copy, selected-day styling, legend, selected-date panel, and action buttons using `calendar-initial-side-by-side.png`.

7. Recipes page pass
   - [x] First align Flutter to the Web recipe-list/tab state shown in `recipes-ingredients-side-by-side.png`.
   - [x] Then document whether ingredient-library parity is ready for the same task or should be reviewed after fresh comparable evidence.
   - [x] Align tab control, grouping, card density, and primary recipe actions for the agreed first state.

8. Secondary-flow pass
   - [x] Align Profile edit using `profile-edit-side-by-side.png`.
   - [x] Align Weight trend empty/no-record state using `weight-trend-side-by-side.png`.
   - [x] After empty state is comparable, review whether populated history needs a second pass in this task.

9. Plan Summary pass
   - [x] Align Plan Summary empty state using `plan-summary-side-by-side.png`.
   - [x] Do not claim populated-state parity if Web populated-state evidence is unavailable.

10. Validation and review
   - [x] Run formatter/analyzer/tests for changed Flutter packages.
   - [x] Run focused widget tests or screenshot capture for changed surfaces where available.
   - [x] Confirm no new overflow/overlap appears at a phone viewport comparable to `390x844`.
   - [x] Store fresh visual evidence in the task or record why capture was blocked.
   - [x] Compare fresh evidence against `evidence/comparisons/` before final review.

## Validation commands

Run Flutter quality commands serially on Windows from the monorepo root:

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
cd apps/mobile
flutter build apk --debug
cd ../..
```

For narrow iterations, run focused widget tests first, but do not report the task complete until the required checks above have either passed or the exact blocker is recorded.

If fresh screenshot evidence is generated through widget tests instead of an Android device/emulator, the capture harness must:

- [x] live under this task directory, for example `tools/*_visual_capture_test.dart`
- [x] set the surface size to `390x844`
- [x] load real CJK and Material icon fonts
- [x] save PNGs under this task directory
- [x] record any overflow output as evidence

## Completion notes

- Fresh visual review: `visual-review.md`.
- Task-owned capture harness: `tools/flutter_visual_capture_test.dart`.
- Fresh Flutter fallback screenshots: `screenshots/flutter/*.png`.
- Recipes, Weight trend, and Plan Summary now use the agreed first comparable states. Ingredient-library parity, populated weight history parity, and populated Plan Summary parity are intentionally not claimed by this pass.

## Risky areas

- Shared bottom navigation changes can affect every tab.
- Shared sheet/form changes can affect auth, ingredient, todo, weight, profile, and pet flows.
- Fixture state changes can make screenshots look better without actually fixing UI parity.
- Existing unrelated uncommitted changes must be preserved.

## Review gate before implementation

Planning is ready for a next-session implementation start. Keep the task in `planning` until that session explicitly runs `task.py start`.
