# Native Flutter page migration plan

## Goal

Plan the sequence for migrating NutriPaw pages to native Flutter after the scaffold and inventory work are complete.

## Requirements

- Use the inventory task output as source material.
- Prioritize native Flutter pages by user value, risk, and dependency readiness.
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
