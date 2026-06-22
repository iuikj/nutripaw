# Design: Flutter global copy and shell parity

## Boundaries

This task is an app-shell and shared-copy pass for `mobile-app`.

- App route composition and tab metadata stay in `apps/mobile/lib/main.dart`.
- Bottom navigation behavior and layout stay in `apps/mobile/lib/shared/nutri_shell.dart`.
- Auth drawer orchestration stays in `apps/mobile/lib/auth/auth_drawer_host.dart`.
- Auth form copy and validation stay in `apps/mobile/lib/auth/auth_panel.dart`.
- Protected/preview copy stays in `apps/mobile/lib/auth/auth_gate.dart` and route metadata.
- Theme/font configuration belongs in `packages/mobile_design_system` if the font is made part of the design-system theme; app font assets and license belong under `apps/mobile` unless implementation proves package-owned assets are cleaner.
- Existing Riverpod ViewModels, repositories, and API packages should not change for this task.

## Copy Strategy

Use the Web app as the source of intent, not literal English translations:

- Bottom nav route identities:
  - `/` -> `主页`
  - `/calendar` -> `日历`
  - `/plan/create` central action -> `规划`
  - `/recipes` -> `食谱`
  - `/profile` -> `我的`
- Auth panel:
  - Login title: `继续你的宠物营养规划`
  - Register title: `创建你的宠物档案空间`
  - Reset title: `找回访问权限`
  - Login primary action: `继续`
  - Register actions follow Web intent: `创建账号`, optional verified path `校验并注册`
  - Reset action: `重置密码`
- Route guard copy should describe the target in Chinese and keep the original auth behavior.
- Secondary-flow route chrome should be localized where it is static and globally visible. Full form-order and visual-density parity remains a later task.

## Bottom Navigation Contract

Flutter currently renders visible text labels under all five nav icons. Web renders an icon-forward bottom nav with a raised central FAB and Chinese route names as labels/ARIA.

Implementation should prefer this shape:

- Keep `NutriBottomNavItem.label` as the Chinese semantic label.
- Use Chinese text if the existing Flutter component still renders labels.
- If the component is adjusted to remove visible labels for closer Web parity, preserve semantics (`Semantics.label`) and tests against those labels.
- Preserve current behavior for:
  - exactly five slots
  - keyboard-hide behavior
  - selected tab detection, including plan active paths
  - central plan status routing
  - protected-tab auth drawer prompting

## Font Contract

The square-glyph issue is caused by missing glyph coverage in the active font, especially in widget tests and potentially on Android devices depending on system font availability.

Design target:

- Bundle an OFL-compatible CJK font family such as Noto Sans SC with regular, medium, and bold weights.
- Track source and license with the assets.
- Configure the app/theme so static Chinese text uses the bundled family.
- Keep `uses-material-design: true` so Material Icons remain available.
- Do not depend on runtime network font loading for first-release Android.

Recommended implementation path:

1. Add font assets under `apps/mobile/assets/fonts/noto_sans_sc/`.
2. Declare a `NutriPawCjk` font family in `apps/mobile/pubspec.yaml`.
3. Apply the family through a small theme adapter in `NutriPawMobileApp`, or add an optional `fontFamily` parameter to `NutriPawTheme` if that better fits the design-system tests.
4. Add a focused test asserting the app theme exposes the expected font family.

If implementation shows that package-owned fonts are needed for reusable design-system previews, move the assets to `packages/mobile_design_system/assets/fonts/` and use the package font contract instead.

## Compatibility Notes

- Existing tests assert English text heavily. Updating them is part of the task, not a regression.
- Some demo/business content remains English because it comes from mock plan/meal data. Do not relabel backend-like demo data in this task unless it is route chrome or static shell copy.
- Flutter widget tests may still need explicit font loading for pixel screenshots, but normal widget tests should not rely on square-glyph screenshots for assertions.
- Android device visual proof remains preferred; if unavailable, pass analyzer/widget tests and record that device screenshot verification is pending.

## Rollback Considerations

- Copy changes are low-risk but broad. Keep them grouped by file and backed by tests so a problematic copy pass can be reverted without touching API/data logic.
- Font changes can increase APK size. If the chosen font family is too large, rollback by removing the asset declaration and theme font override, then choose a subset/source in a follow-up.
- Bottom-nav visual changes affect every main route. Preserve existing route behavior tests before altering layout.
