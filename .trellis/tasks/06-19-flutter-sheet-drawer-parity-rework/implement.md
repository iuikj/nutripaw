# Flutter sheet drawer parity rework implementation plan

## Checklist

1. Update task context manifests to reference the real archived audit files and relevant mobile frontend specs.
2. Extend `packages/mobile_design_system/lib/src/nutripaw_sheet.dart`:
   - Add long/draggable sheet support without breaking existing callers.
   - Keep busy close blocking for back, drag, and barrier.
   - Preserve keyboard inset padding, safe area, rounded shape, handle, scroll containment, and sticky footer actions.
3. Convert `apps/mobile/lib/auth/auth_drawer_host.dart` to the shared sheet contract:
   - Enable idle drag/backdrop/back dismissal.
   - Keep register/reset back-step behavior.
   - Keep close blocking while submitting.
4. Upgrade `showNutriWeightRecordSheet`:
   - Add optional pet context.
   - Use existing wheel weight picker instead of only free text input.
   - Keep date picker, notes, inline validation, and cancel/save sticky footer.
5. Upgrade calendar todo sheet:
   - Use long draggable `showNutriSheet`.
   - Add pet association chips, date picker, all-day switch, optional time, priority choice, category icon grid, inline validation, and sticky footer.
6. Upgrade recipes ingredient sheet foundation:
   - Use long draggable `showNutriSheet`.
   - Add grouped/collapsible sections, subcategory support, nutrition-data toggle, inline validation, and sticky footer.
7. Add or update focused widget tests:
   - Shared sheet dismissal/busy/keyboard/sticky footer/draggable behavior.
   - Auth drawer idle dismissal and busy lock.
   - Weight validation and picker-driven field path.
   - Todo validation and audited field rendering.
   - Ingredient long-form/sticky-footer scaffolding.
8. Run quality checks serially on Windows.

## Validation Commands

Run from the monorepo root unless noted:

```powershell
flutter analyze
flutter test packages/mobile_design_system
flutter test apps/mobile
```

If these changes affect Android runtime behavior beyond widgets, also run:

```powershell
cd apps/mobile
flutter build apk --debug
cd ../..
```

## Risky Files

- `packages/mobile_design_system/lib/src/nutripaw_sheet.dart`: shared overlay behavior used by multiple screens.
- `apps/mobile/lib/auth/auth_drawer_host.dart`: route guard and auth continuation behavior.
- `apps/mobile/lib/features/calendar/calendar_page.dart`: large page file with private todo form widgets.
- `apps/mobile/lib/features/recipes/recipes_page.dart`: ingredient form is private and coupled to recipes view model.

## Review Gates

- Existing public wrapper defaults must remain compatible.
- No raw modal sheet replacement should be introduced in parity surfaces.
- No generated API file edits are expected.
- User-facing sheet copy should be Chinese where this task touches parity-specific form text.
