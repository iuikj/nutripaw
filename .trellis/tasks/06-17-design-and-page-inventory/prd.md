# Design and page inventory for Flutter migration

## Goal

Extract the current web frontend's pages, components, interactions, logic chains, and design language into a migration inventory for Flutter.

## Requirements

- Inventory route-level pages from `apps/web/src/App.jsx`.
- For each page, identify:
  - route path
  - authentication/preview behavior
  - providers/hooks/API calls
  - important components
  - navigation entry/exit points
  - loading/error/empty states
  - native capability dependencies
- Inventory shared components from `apps/web/src/components` and UI primitives from `apps/web/src/components/ui`.
- Extract design tokens from `apps/web/src/index.css`:
  - colors
  - typography
  - radius
  - shadows
  - spacing/safe-area behavior
  - animations/motion
  - dark mode behavior
- Identify mature Flutter component/library candidates for page implementation where they fit the design rules.
- Produce a migration document that separates:
  - direct Flutter-native candidates
  - WebView island candidates
  - deferred/high-risk pages

## Acceptance Criteria

- [x] A page inventory document exists under this task.
- [x] A component/design token inventory document exists under this task.
- [x] API and state dependencies are mapped per page.
- [x] AG-UI detailed generation is explicitly marked as WebView-first.
- [x] Design rules are precise enough to implement `mobile_design_system`.

## Out of Scope

- Implementing Flutter pages.
- Changing existing web UI.

## Technical Notes

- Existing web source root: `apps/web/src`.
- Existing design token source: `apps/web/src/index.css`.
