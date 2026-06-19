# Flutter parity audit and component research

## Goal

Audit the Flutter mobile parity work against the original Web app with enough evidence to decide what should be rebuilt, what should use existing Flutter packages, and which prior Trellis parity artifacts are inaccurate or too shallow.

## Requirements

- Inspect existing Trellis Flutter/Web parity tasks and previous parity artifacts before creating new conclusions.
- Produce a readable Markdown audit of the original Web user-facing behavior: page layout, visual structure, radius/elevation patterns, visible states, click/tap behavior, bottom sheet/drawer behavior, route transitions, and navigation chains.
- Produce a machine-readable JSON audit that captures the same Web behavior in detailed structured form.
- Correct or remove obsolete/incorrect previous parity artifacts where the audit shows they are wrong.
- Compare the current Flutter implementation against the audited Web behavior and identify missing, shallow, or non-interactive pieces.
- Research available Flutter component libraries or first-party Flutter widgets for each major UI/interaction piece, with special attention to bottom sheets, drawers/sheets, segmented controls, tabs, cards, forms, calendars, pickers, charts, and navigation.
- Prefer established Flutter packages or Material/Cupertino primitives over project-owned custom widgets unless custom implementation is justified by app-specific behavior.
- Keep production code changes out of scope unless the user explicitly approves an implementation phase after the audit.

## Acceptance Criteria

- [x] Existing related Trellis tasks and artifacts are inventoried with file paths and reliability notes.
- [x] Markdown audit explains the original Web UI/UX in a human-readable way, including layout, visual details, interaction flows, and navigation chains.
- [x] JSON audit stores the detailed page/component/interaction facts in a structured format suitable for future implementation work.
- [x] Incorrect or superseded parity artifacts are either corrected, clearly superseded, or removed after checking references.
- [x] Flutter implementation gaps are documented with references to current source files.
- [x] Component/library recommendations identify whether to use Flutter SDK, existing repo design-system code, or third-party packages, including trade-offs.
- [x] The final report is honest about uncertainty and calls out any areas that could not be verified from code or docs.

## Notes

- User concern: the current Flutter work does not faithfully reproduce the original Web page structure/appearance, and the bottom drawer appears to be a non-interactive imitation rather than a real sheet/drawer.
- This task is currently an audit/research task. Code implementation should be split into follow-up child tasks after the audit is reviewed.
- Outputs:
  - `web-user-interaction-audit.md`
  - `web-user-interaction-audit.json`
  - `flutter-parity-component-audit.md`
