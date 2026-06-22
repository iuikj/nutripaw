# Flutter global copy and shell parity

## Goal

Align Flutter global navigation, auth shell, shared route copy, and CJK font behavior with the Web baseline identified by the 2026-06-20 visual parity audit.

## User Value

Users should see a Chinese-first NutriPaw mobile interface instead of mixed English route chrome, and Chinese text/icons should render as real glyphs on Flutter surfaces rather than square boxes.

## Source Evidence

- Visual audit: `.trellis/tasks/archive/2026-06/06-20-flutter-visual-parity-audit/visual-audit.md`
- Web bottom nav baseline: `apps/web/src/components/layout/BottomNav.jsx`
- Web auth drawer/panel baseline: `apps/web/src/components/auth/AuthDrawer.jsx`, `apps/web/src/components/auth/AuthPanel.jsx`
- Flutter shell and route guards: `apps/mobile/lib/main.dart`, `apps/mobile/lib/shared/nutri_shell.dart`, `apps/mobile/lib/auth/auth_gate.dart`
- Flutter auth panel: `apps/mobile/lib/auth/auth_panel.dart`, `apps/mobile/lib/auth/auth_drawer_host.dart`
- Flutter tests with current English assertions: `apps/mobile/test/app_test.dart`, `apps/mobile/test/nutri_shell_test.dart`
- Flutter theme/font state: `packages/mobile_design_system/lib/src/nutripaw_theme.dart`, `apps/mobile/pubspec.yaml`

## Confirmed Facts

- The completed visual audit marked global copy/navigation divergence as P1.
- Web bottom navigation is icon-forward, hides while the keyboard is visible, uses a raised central plan action, and uses Chinese route labels/ARIA names: `主页`, `日历`, `规划`, `食谱`, `我的`.
- Flutter bottom navigation currently defines English labels in `apps/mobile/lib/main.dart`: `Home`, `Calendar`, `Plan`, `Recipes`, `Profile`.
- Flutter protected/preview route titles and context labels in `apps/mobile/lib/main.dart` and `apps/mobile/lib/auth/auth_gate.dart` are still English.
- Flutter auth drawer title is Chinese (`登录`), but the auth panel body, form labels, errors, toasts, reset/register labels, and mock-auth text are mostly English.
- Flutter secondary-flow chrome still includes English route titles and actions named in the audit, including `Edit profile`, `Save profile`, `Delete pet`, `Weight trend`, `Daily dashboard`, and onboarding `Next` / `Finish onboarding`.
- The app currently has no committed CJK font asset and no explicit app font family in `apps/mobile/pubspec.yaml` or `NutriPawTheme`.
- The audit screenshot harness had to load a Windows CJK font and Material Icons manually because default widget-test fonts can render CJK/icons as square glyphs. If Android devices show boxes, production needs a bundled CJK font.

## Requirements

- R1: Align Flutter bottom navigation with the Web shell contract:
  - Use the same five route identities: `主页`, `日历`, `规划`, `食谱`, `我的`.
  - Preserve the central plan action behavior: idle -> `/plan/create`, generating -> `/planning`, completed -> `/plan/summary`.
  - Preserve protected-tab auth prompting and keyboard-hide behavior.
  - Remove visible English nav text from the shell; use Chinese labels for semantics, tests, and any visible text that remains.
- R2: Localize shared route guard and auth-entry copy:
  - Preview/protected route titles and context labels should be Chinese-first.
  - Auth drawer/panel login, register, reset, field labels, helper text, errors, toasts, and primary/secondary actions should match Web intent in Chinese.
  - Keep technical/product names such as `NutriPaw`, `Mock`, route IDs, and demo email placeholders unchanged where appropriate.
- R3: Localize route chrome and shared action copy explicitly identified by the audit:
  - Profile edit, pet edit, onboarding, weight trend, and daily dashboard route titles and top-level actions should no longer present English-only copy.
  - This is a copy/shell pass, not a full secondary-flow form-layout parity pass.
- R4: Add a production CJK font contract:
  - Bundle an OFL-compatible CJK font family with regular/medium/bold weights, or use an equivalent repeatable asset source.
  - Configure Flutter app/theme font use so Chinese copy has a stable glyph source in normal app rendering.
  - Keep Material Icons enabled and do not replace the Flutter Material icon set in this task.
  - Include the font license/source in the repository.
- R5: Update tests for the new contract:
  - Bottom navigation widget/app tests should assert Chinese semantics/copy and existing route behavior.
  - Auth drawer tests should assert Chinese login/register/reset copy and back behavior.
  - Route guard/protected-route tests should assert Chinese prompt copy.
  - At least one test or focused assertion should cover the app/theme font-family contract.

## Acceptance Criteria

- [ ] Main Flutter bottom-nav labels and tested shell copy no longer use `Home`, `Calendar`, `Plan`, `Recipes`, or `Profile` as user-facing labels.
- [ ] Protected tab, protected deep link, and `/login` auth flows still work after localization.
- [ ] Auth login/register/reset panel copy, validation messages, and success/info toasts are Chinese-first.
- [ ] Route titles/actions named in the audit (`Edit profile`, `Save profile`, `Delete pet`, `Weight trend`, `Daily dashboard`, onboarding CTAs) are localized or intentionally excluded with a note.
- [ ] A bundled CJK font is declared and applied to the app/theme, with license/source tracked.
- [ ] `flutter analyze` passes.
- [ ] `flutter test apps/mobile` passes.
- [ ] `flutter test packages/mobile_design_system` passes if the theme/design-system package changes.
- [ ] `cd apps/mobile; flutter build apk --debug` succeeds or any environment blocker is recorded.

## Out of Scope

- Home card/nutrition visual redesign.
- Ingredient sheet overflow and drawer/sheet layering fixes.
- Calendar, recipes, plan summary, or secondary-flow form-density parity beyond shared copy/chrome.
- API contract changes.
- Replacing demo data meal names or backend-provided English content unless it is shell/static copy.
- Android device screenshot capture if no emulator/device is available in the environment.

## Open Question

- No product question blocks planning. Recommended implementation is to match the Web icon-forward bottom nav visually while keeping Chinese labels available for semantics/tests and any visible text that remains.
