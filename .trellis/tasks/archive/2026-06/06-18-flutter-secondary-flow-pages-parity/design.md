# Flutter Secondary Flow Pages Parity Design

## Boundary

Add fullscreen protected routes outside the bottom tab shell for onboarding, profile edit, pet edit, weight trend, and daily dashboard. Keep plan detail sheets inside existing plan summary/daily-dashboard surfaces. Data remains demo-backed through existing `mobile_api` app models until repository endpoints are wired in later.

## Structure

- `features/secondary_flows/secondary_flow_state.dart` owns immutable draft/edit/weight/dashboard state.
- `features/secondary_flows/secondary_flow_view_model.dart` owns form updates, validation, save/delete/complete commands, and demo-data mutation.
- `features/secondary_flows/secondary_flow_pages.dart` owns route widgets and sheet composition.
- `main.dart` registers protected fullscreen routes outside `StatefulShellRoute.indexedStack`.

## Interaction Contracts

- Onboarding uses `/onboarding/step1` -> `/onboarding/step2` -> `/onboarding/step3`, validates draft state, preserves the referrer through a query parameter, and returns there after completion.
- Profile edit preserves avatar action entry points, name/phone/email fields, validation, partial-save messaging, toast feedback, and Android back through `NutriHeader`.
- Pet edit loads by `:id`, preserves pet delete confirmation, avatar action entry points, pickers/tag chips, and validation/error states.
- Weight trend loads by pet id, shows latest/history/chart-like trend cards, records weight through `showNutriWeightRecordSheet`, and confirms deletion.
- Daily dashboard preserves selected-date logic, meal completion toggles, weight recording, plan detail sheets, and a stable back target.
- Plan detail sheets continue to use `showNutriPlanMealDetailSheet`.

## Validation

- Add app widget coverage for route rendering, onboarding draft progression, pet edit delete dialog, weight record sheet, and daily meal interaction.
- Run mobile quality checks after implementation.
