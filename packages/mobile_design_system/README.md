# NutriPaw Mobile Design System

Shared Flutter design-system package for the NutriPaw Android client. It owns
product tokens, Material 3 theme setup, and project-owned wrappers for mobile
interaction primitives.

## Primitives

- `NutriSheet` / `showNutriSheet`: safe-area, keyboard-aware bottom sheets.
- `NutriToastHost` / `NutriToast`: top stacked semantic toast service.
- `NutriConfirmDialog`: alert/confirm dialog with destructive and pending states.
- `NutriDisclosure`: collapsible content sections.
- `NutriField`, `NutriTextField`, `NutriTextarea`, `NutriSelect`, `NutriOtpField`:
  full-width field composition with labels, helper/error text, icons, and loading state.
- `NutriActionMenuButton` / `NutriActionList`: mobile action-sheet menu behavior.
- `showNutriDatePicker`, `showNutriNumberPicker`, `showNutriWeightPicker`: project-owned picker wrappers.
- `NutriSkeleton`, `NutriSkeletonText`, `NutriAvatarRowSkeleton`, `NutriLoadingSpinner`: loading surfaces.
- `NutriMetricCard`, `NutriProgressBar`, `NutriProgressRing`, `NutriListRow`,
  `NutriInlineAlert`, `NutriStepIndicator`, `NutriTagSelect`, `NutriChipInput`:
  repeated page-building blocks.
- `NutriPetAvatar`, `NutriPetCard`, `showNutriPetSelectorSheet`,
  `NutriMealCard`, `NutriIngredientCard`, `NutriIngredientFilterBar`,
  `showNutriWeightRecordSheet`, `showNutriPlanMealDetailSheet`: product-level
  shared page components.

Source behavior and intentional Flutter deviations are recorded in
`NutriPrimitiveCatalog` and `NutriSharedComponentCatalog`. Shared component
entries also mark `implemented` versus `deferred` work with a reason, so page
parity tasks can reuse ready surfaces without rediscovering known gaps.

## Widget Previews

Pure design-system widgets can be previewed with Flutter Widget Previewer.

```powershell
cd packages/mobile_design_system
flutter widget-preview start
```

Preview targets should use `NutriPreviewApp` through the public
`nutriPreviewWrapper` and `nutriPreviewTheme` callbacks so they get the
NutriPaw Material theme and stable mobile-width constraints.

## Usage

```dart
MaterialApp(
  theme: NutriPawTheme.light(),
  darkTheme: NutriPawTheme.dark(),
  builder: (context, child) {
    return NutriToastHost(child: child ?? const SizedBox.shrink());
  },
  home: Builder(
    builder: (context) {
      return NutriButton(
        onPressed: () {
          NutriToast.show(
            context,
            'Saved successfully',
            variant: NutriToastVariant.success,
          );
        },
        child: const Text('Save'),
      );
    },
  ),
);
```
