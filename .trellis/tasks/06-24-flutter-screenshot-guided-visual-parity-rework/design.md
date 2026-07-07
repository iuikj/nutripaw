# Flutter screenshot-guided visual parity rework design

## Boundary

This task owns Flutter/mobile visual parity work for the surfaces represented by the task-owned comparison screenshots:

- Home
- Calendar
- Recipes
- Auth drawer
- Profile edit
- Weight trend
- Plan summary

The expected implementation target is `apps/mobile` and any local mobile design-system packages it already uses. Web code is reference material, not the implementation target, except for reading source behavior or stable mock/fixture data.

## Evidence-first workflow

For each surface:

1. Open the relevant `evidence/comparisons/*-side-by-side.png`.
2. Classify the screenshot as `state-aligned`, `state-mismatched`, or `blocked`.
3. If `state-mismatched`, choose the first comparable state before editing UI.
4. Map visible differences to shared components first, then page-specific widgets.
5. Add or update validation at a phone-width surface comparable to `390x844`.
6. Capture or generate fresh visual evidence after the fix.

This avoids treating fixture/data differences as UI defects.

## Screenshot gap map

| Surface | State alignment | Shared component likely involved | Page-specific focus |
| --- | --- | --- | --- |
| Home | Mostly aligned | shell/bottom nav, pet header/avatar primitives, nutrition/progress card, meal card | Web-like softer card treatment, Chinese meal copy, selected week card density, raised central plan action |
| Calendar | Mostly aligned | app header, bottom nav, action buttons, calendar card tokens | Chinese weekday/month copy, selected date treatment, plan/todo group density |
| Recipes | Mismatched tab/state | segmented tabs, bottom nav, recipe/ingredient cards, filter chips | Decide recipe-list vs ingredient-library first; then align grouping and sticky controls |
| Auth drawer | Aligned enough for form/sheet | modal sheet/drawer frame, form field, CTA button, backdrop/safe-area | Header badge/copy, close button, link placement, sheet height |
| Profile edit | Aligned enough for form/page | secondary page header, avatar editor, form field, fixed footer CTA | Web form ordering/copy, avatar editor treatment, footer placement |
| Weight trend | State-mismatched | secondary page header, segmented control, chart/history card, FAB/CTA | Empty/skeleton state vs populated history state decision |
| Plan summary | State-mismatched | empty state, plan summary cards, bottom nav | Empty-state parity and populated-state parity should be judged separately |

## Shared-component strategy

Prefer existing Flutter primitives before page-level overrides:

- Bottom navigation and central plan action should be fixed once in the shell.
- Drawer/sheet frame behavior should be fixed in the shared sheet/drawer component, including backdrop, drag handle, safe-area coverage, and footer ownership.
- Form fields should share radius, density, icon treatment, shadow/elevation, error spacing, and phone-width constraints.
- CTA buttons and fixed footer CTAs should use one shared pattern for secondary pages.
- Card styling should be token-driven where the design system already has page/card primitives.

Page widgets should only override behavior that is actually surface-specific.

## State and fixture approach

The plan must separate two kinds of work:

- Visual parity work: when Web and Flutter screenshots show the same user state.
- Fixture/state alignment work: when screenshots show different data or selected tabs.

The user accepted the recommended default on 2026-07-04: first reproduce the Web baseline state for mismatched screenshots, then judge or extend richer populated-state parity.

First-pass state targets:

- Recipes: Web recipe-list/tab state first; ingredient-library parity second.
- Weight trend: Web empty/no-record state first; populated history parity second.
- Plan Summary: Web empty state first; populated plan parity second.

Review should not claim screenshot parity for state-mismatched surfaces until the comparable Web baseline state is represented in Flutter or the remaining mismatch is explicitly documented as blocked.

## Validation design

Validation should include:

- Flutter analyzer and relevant widget tests for changed mobile packages.
- Phone-width widget/screenshot tests for high-risk sheets/forms.
- Fresh screenshots for changed surfaces when the local toolchain can produce them.
- Manual visual review against `evidence/comparisons/` when screenshot automation is limited.

Overflow/overlap checks are required for sheet and form surfaces because previous audit evidence already found 390-wide overflow and bottom-nav/sheet layering risk.

When widget-test screenshots are used because no Android device/emulator is available, label them as fallback evidence, set the surface size to `390x844`, load real CJK and Material icon fonts, and record any `RenderFlex overflowed` output as audit evidence.

## Rollback considerations

Shared shell, sheet, and form changes can affect many routes. Keep edits small and reviewable:

- land shared-component changes before page-specific polish
- validate at least one representative page per changed shared primitive
- avoid broad token churn unless the screenshot evidence requires it
- do not revert unrelated uncommitted work
