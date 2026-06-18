# Add Flutter Markdown wrapper

## Goal

Add a project-owned Flutter Markdown wrapper so Agent and plan-result UI can render Markdown through the mobile design system instead of depending on raw `flutter_markdown` in feature pages.

## Requirements

- Add `flutter_markdown` to the appropriate Flutter package dependency.
- Expose a `NutriMarkdown` wrapper from `mobile_design_system`.
- Style Markdown using the active Material 3/NutriPaw theme for body text, headings, links, lists, blockquotes, code, and horizontal rules.
- Provide a safe default behavior for links and unsupported content.
- Add the component to the design-system demo surface.
- Add widget test coverage for core Markdown rendering.

## Acceptance Criteria

- [ ] `NutriMarkdown` renders headings, bold text, lists, links, and inline code.
- [ ] The wrapper is exported from `mobile_design_system.dart`.
- [ ] `DesignSystemDemoPage` includes a Markdown demo section.
- [ ] Feature pages do not import `flutter_markdown` directly for this task.
- [ ] Relevant Flutter tests pass.

## Definition of Done

- `flutter analyze` passes.
- `flutter test packages/mobile_design_system` passes.
- No unrelated dirty files are staged or committed.

## Technical Approach

- Keep Markdown rendering in `packages/mobile_design_system` as a design-system adapter.
- Use `flutter_markdown` internally, wrapped by a project-owned `NutriMarkdown` widget.
- Do not implement Agent streaming, syntax highlighting packages, remote image policy, or deep link routing in this task.

## Decision (ADR-lite)

**Context**: Agent and plan-result screens will likely need Markdown, but pages should consume project-owned UI primitives rather than third-party widgets directly.

**Decision**: Introduce `NutriMarkdown` in `mobile_design_system`, backed by `flutter_markdown`.

**Consequences**: The dependency is available early and themed consistently, while advanced Agent-specific behavior remains deferred to future page tasks.

## Out of Scope

- Streaming Agent response rendering.
- Code syntax highlighting beyond basic inline/code-block styling.
- Custom remote image loading, caching, or upload behavior.
- Full Flutter Widget Previewer setup.

## Technical Notes

- Relevant spec: `.trellis/spec/mobile-app/frontend/design-system-primitives.md`
- Relevant spec: `.trellis/spec/mobile-app/frontend/quality-guidelines.md`
- Existing design-system exports live in `packages/mobile_design_system/lib/mobile_design_system.dart`.
