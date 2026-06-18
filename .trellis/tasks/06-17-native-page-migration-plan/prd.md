# Native Flutter page migration plan

## Goal

Plan the sequence for migrating NutriPaw pages to native Flutter after the scaffold and inventory work are complete.

## Requirements

- Use the inventory task output as source material.
- Prioritize native Flutter pages by user value, risk, and dependency readiness.
- Treat page parity as an implementation track, not only a plan. The execution track is now split into:
  - `06-18-flutter-coss-interaction-primitives`
  - `06-18-flutter-native-base-page-parity`
- Treat the base-page parity track as component-first work:
  - COSS-equivalent interaction primitives
  - shared product page components
  - shell/auth parity
  - main tab pages
  - secondary protected flows
  - legacy `/planning` generation flow
- For each page, define:
  - route
  - ViewModel/providers
  - repositories/API endpoints
  - design-system components
  - form validation rules
  - loading/error/empty states
  - parity acceptance criteria
  - test approach
- Keep AG-UI detailed generation as WebView-first until a dedicated native migration task is approved.
- Identify slices that can be implemented in small PRs.
- Page migration plans must explicitly call out COSS-equivalent primitives needed for drawers/sheets, toast, dialog, collapsible, menu, form fields, pickers, and skeletons.
- Page migration tasks must include a per-page parity checklist covering component inventory, state/API flow, interaction chain, visual tokens, loading/error/empty states, and Android back/keyboard behavior.

## Acceptance Criteria

- [ ] A page migration order exists.
- [ ] Each first-wave page has clear API/state/design dependencies.
- [ ] Visual and interaction parity criteria are defined.
- [ ] WebView versus native boundaries are documented.

## Out of Scope

- Writing page implementation code.
- Replacing the AG-UI WebView bridge.

## Technical Notes

- Depends on `06-17-design-and-page-inventory`.
- Existing placeholder Flutter pages in `apps/mobile/lib/main.dart` are scaffold-only and should not be treated as page parity.
