# Flutter Parity And Component Library Audit

Date: 2026-06-19

## Bottom Line

The Flutter work established a real app shell and many useful primitives, but the archived "parity complete" status is too optimistic. The current Flutter app is closer to a functional native preview than a faithful reproduction of the Web page structure, Chinese copy, visual density, and detailed interaction logic.

The bottom drawer concern is partly right and partly nuanced:

- Flutter does use real `showModalBottomSheet` in `NutriSheet`, so it is not merely a painted static container.
- However, several sheet usages are simplified and do not match the Web drawer contract. Auth disables drag entirely, weight/todo/ingredient sheets omit important Web fields/controls, and no sheet currently uses `DraggableScrollableSheet` or snap-style behavior for complex long content.

## Current Trellis Task Reliability

| Artifact | Status | Reliability note |
| --- | --- | --- |
| `06-17-design-and-page-inventory/page-inventory.md` | Keep | Good route/API/state inventory, not enough for pixel/interaction parity. |
| `06-17-design-and-page-inventory/component-design-token-inventory.md` | Keep | Good token and primitive map, but not page-level verification. |
| `06-17-design-and-page-inventory/research/flutter-package-candidates.md` | Keep/update | Package choices remain mostly valid; versions should be refreshed when implementation resumes. |
| `06-18-flutter-coss-interaction-primitives/prd.md` | Needs audit note | Primitives exist, but "examples cover constrained states" does not prove every page uses them correctly. |
| `06-18-flutter-shared-page-components-parity/prd.md` | Needs audit note | Shared widgets exist, but several domain widgets are simplified compared with Web. |
| `06-18-flutter-main-tab-pages-parity/prd.md` | Needs correction | Acceptance checkboxes claim full parity, but source review shows simplified copy/forms/layout and missing interactions. |
| `06-18-flutter-main-tab-pages-parity/parity-checklist.md` | Superseded | It is a high-level checklist, not a sufficient parity proof. |
| `06-18-flutter-secondary-flow-pages-parity` | Needs correction | Routes exist, but `secondary_flow_view_model.dart` starts from demo state and many operations are local-only. |

No historical artifact should be deleted right now because the useful old inventories are referenced by active and archived task manifests. The correct fix is to mark the over-broad parity claims as superseded by this audit.

## What Flutter Already Has

- Route graph uses `go_router` with `StatefulShellRoute.indexedStack` for five bottom tabs.
- Main tab routes exist: Home, Calendar, Plan create/summary, Recipes, Profile.
- Protected secondary routes exist: onboarding, profile edit, pet edit, weight trend, daily dashboard, planning, detailed WebView planning.
- Design-system primitives exist for buttons, cards, fields, sheets, dialogs, menus, pickers, skeletons, toast, markdown, and product widgets.
- App state uses Riverpod ViewModels and repositories/API wrappers.
- Auth drawer is hosted globally and opens from guarded/preview routes.
- AG-UI detailed planning is preserved as a WebView island with `webview_flutter`.
- Existing dependencies already cover routing, state, HTTP, secure storage, image picking, WebView, notifications, theme, and Markdown.

## Major Parity Gaps

### Global Shell

- Web copy is Chinese; Flutter main pages are mostly English (`Home`, `Calendar`, `Recipes`, `No pets yet`, `Record weight`). This alone makes the current app not a faithful UI replication.
- Web Home header is a pet-centric selector with avatar/name/status dot. Flutter Home header is a generic `NutriPaw` header with a right action icon.
- Web `BottomNav` central Plan FAB changes icon/color for idle/generating/completed and is visually raised above the bar. Flutter has a prominent center item but uses different labels/icons/copy and does not yet mirror all Web state styling.
- Web tab pages reserve fixed bottom nav spacing through page padding. Flutter uses Scaffold bottomNavigationBar, which is correct structurally, but page content density and headers differ.

### Sheets And Drawers

- `NutriSheet` wraps `showModalBottomSheet`, supports drag by default, safe-area, keyboard inset padding, busy `PopScope`, drag handle, scroll containment, and footer actions.
- `AuthDrawerHost` uses raw `showModalBottomSheet` with `enableDrag: false`, so the auth drawer is less interactive than the Web auth drawer unless submitting is the only intended locked state.
- Web Base UI Drawer supports position, swipe direction, backdrop progress, nested drawer scaling, scroll area, handle, safe-area footer, and Android back handlers. Flutter `NutriSheet` covers basic modal sheet behavior but not snap points, nested drawer scaling, or side drawers.
- Weight sheet in Flutter uses a text field plus date picker, while Web uses `WeightScale`, date picker, notes, inline validation, cancel/save footer, and pet subtitle. Flutter should use the existing wheel/weight picker or a closer scale component.
- Todo sheet in Flutter omits Web fields: pet association chips, all-day switch, optional time field, priority radio visual group, category icon grid, and inline validation text.
- Ingredient sheet in Flutter is drastically simplified to name/category/note. Web requires icon picker, category/subcategory selects with stale validation, macro nutrient grid, collapsible mineral/vitamin/fatty/other nutrient groups, and validation toasts.

### Home

Web target:
- Pet selector is in the header.
- Calendar preview is collapsible week strip plus expanded month calendar.
- No-pet/no-plan cards are large visual CTA cards.
- Active plan shows nutrition progress, meal cards, meal detail overlay, weight trend card, and weight record sheet.

Flutter current:
- Header is generic and not the pet selector.
- Calendar preview is a horizontal generated 7-day strip without the Web expanded month calendar behavior.
- No-pet/no-plan states are generic `EmptyStateCard` patterns.
- Meal detail uses simplified `NutriPlanMealDetailSheet`, not the Web modal layout with ingredient icons, macro cards, and micronutrients.
- ViewModel falls back to demo data when unauthenticated/mock/API unavailable.

### Calendar

Web target:
- `react-calendar` style month grid with meal/todo dot markers, legend, today button, first-load shimmer.
- Selected date panel includes diet-plan groups by pet with collapse/progress and todo section.
- Todo form has full scheduling and category semantics.
- Calendar export/import path preserves native calendar or `.ics` fallback.

Flutter current:
- Calendar uses custom month header/grid code instead of `table_calendar` or another mature calendar widget.
- Export button shows a deferred toast instead of performing native/manual export.
- Daily dashboard button routes without preserving selected `date` query in the visible code path.
- Todo form is simplified and misses Web fields.
- Calendar state uses single selected pet and demo preview fallback rather than the Web all-pet plan grouping behavior.

### Recipes

Web target:
- Header has custom icon/title and pill segmented tabs.
- Saved plans are grouped by pet with collapsible sections.
- Ingredient library filter bar is sticky with search clear, scope segmented control, and horizontal category chips.
- Ingredient CRUD sheet is a large detailed nutrition form.

Flutter current:
- Uses Material `TabBar`/`TabBarView`, not the Web pill segmented header.
- Plans are a flat list, not grouped/collapsible by pet.
- Ingredient form is a minimal three-field form.
- Ingredient cards open edit on tap but do not expose the Web-like edit/delete action surface in the observed page code.

### Create Plan

Web target:
- Two-step visual structure with numbered section markers.
- Horizontal pet cards with selected scale/border/grayscale inactive state and add-pet dashed card.
- Requirements textarea plus Chinese recommended tag chips.
- Preview/detailed mode segmented control writes different sessionStorage payloads and routes `/planning` or `/planning/detailed`.

Flutter current:
- Route and detailed/legacy branching exist, but layout/copy are simplified and mostly English.
- Need verify generated AG-UI payload fields match Web `pending_agui_plan_payload` exactly.
- Need restore Chinese labels and visual selection behaviors from Web.

### Plan Summary

Web target:
- Route plan loading, no-result state, week selector, nutrition sections, expandable principles/suggestions, meal timeline, detailed meal overlay, confirm/save/apply fallback behavior.

Flutter current:
- Plan summary exists, but observed page code is much smaller and simplified.
- It lacks clear equivalents for Web week tabs, collapsible principles/suggestions, pending-save auto-confirm, and full `PlanDetails` overlay fidelity.

### Profile And Secondary Flows

- Profile route exists, but user-facing copy and page structure differ from Web.
- Account deletion is explicitly disabled in native preview.
- Secondary flow ViewModel builds from `SecondaryFlowState.demo()`, so onboarding/profile edit/pet edit/weight/daily dashboard are not true backend/state parity yet.
- Image picker exists via `image_picker`, which is good, but upload and persistence behavior needs API parity verification route by route.
- Weight trend is not backed by `fl_chart`; chart/list helper was previously deferred and remains a gap.

## Component And Package Recommendations

| Surface | Preferred source | Recommendation |
| --- | --- | --- |
| Bottom sheets/drawers | Flutter SDK first | Keep `showModalBottomSheet` wrapper, but add `DraggableScrollableSheet` for long/near-fullscreen sheets and enable drag unless submitting. Use `Scaffold.drawer`/`NavigationDrawer` only if a side drawer is needed. |
| Complex multi-page sheets | Third-party optional | Consider `wolt_modal_sheet` for multi-page responsive sheets; consider `modal_bottom_sheet` if nested scroll/Cupertino-style behavior becomes hard with SDK primitives. Do not add unless a concrete sheet requires it. |
| Calendar month grid | Third-party | Add `table_calendar` for Web-like month/week calendar, custom markers, selected day, locale, and events. Use Syncfusion Calendar only if scheduling/appointment views become product requirements. |
| Weight and nutrition charts | Third-party | Add `fl_chart` for weight trend line chart and future macro charts. Syncfusion Charts is heavier and should be reserved for advanced charting needs. |
| Cached/auth images | Third-party | Add `cached_network_image` or a wrapper using `CachedNetworkImageProvider` once auth-header/cache-key policy is defined. |
| System calendar export | Third-party | Add `add_2_calendar` for user-confirmed native calendar insertion. Use a direct-write plugin only if silent auto-sync remains required. |
| Slidable list actions | Third-party optional | `flutter_slidable` can help if Web-like row actions become swipe gestures, but current Web uses visible buttons/menus, so it is not required now. |
| Segmented controls | Flutter SDK/project wrapper | Use `SegmentedButton` or project-owned pill segmented control. Recipes should not use default Material `TabBar` if strict visual parity is required. |
| Dialogs | Flutter SDK wrapper | Existing `showDialog`/`AlertDialog` wrapper is appropriate. Ensure mobile bottom-stick behavior only if required by Web small-width dialog behavior. |
| Toasts | Existing project wrapper | Keep `NutriToastHost`; do not use raw `SnackBar` for parity. Verify stacked/collapsed/repeated message behavior against Web. |
| Pickers | Flutter SDK/project wrapper | `showDatePicker`, `ListWheelScrollView`, and `CupertinoPicker` cover most needs. Weight entry should use a real wheel/scale interaction, not only numeric text. |
| Forms/fields/selects | Existing project wrappers | Keep `NutriTextField`, `NutriTextarea`, `NutriSelect`; expand form semantics instead of adding a form library first. |
| AG-UI detailed planning | Existing `webview_flutter` | Keep current WebView island. Consider `flutter_inappwebview` only if cookie/request interception or JS bridge needs exceed `webview_flutter`. |

## Pub.dev Snapshot

Checked 2026-06-19:

| Package | Latest observed | Current repo state |
| --- | --- | --- |
| `go_router` | 17.3.0 | Installed older `^14.8.1`; usable now, upgrade later with tests. |
| `flutter_riverpod` | 3.3.2 | Installed older `^2.6.1`; current architecture uses it. |
| `dio` | 5.9.2 | Installed `^5.9.0`; fine. |
| `image_picker` | 1.2.2 | Installed older `^1.1.2`; used in secondary flows. |
| `webview_flutter` | 4.14.0 | Installed older `^4.10.0`; used for AG-UI island. |
| `flutter_local_notifications` | 22.0.1 | Installed older `^17.2.4`; legacy generation uses notifications. |
| `flex_color_scheme` | 8.4.0 | Installed in design system. |
| `flutter_markdown` | 0.7.7+1 | Installed in design system. |
| `table_calendar` | 3.2.0 | Not installed; recommended for calendar parity. |
| `fl_chart` | 1.2.0 | Not installed; recommended for weight trend parity. |
| `cached_network_image` | 3.4.1 | Not installed; recommended after auth image policy. |
| `add_2_calendar` | 3.1.1 | Not installed; recommended for manual calendar export. |
| `wolt_modal_sheet` | 0.11.0 | Not installed; optional for complex multi-page sheets. |
| `modal_bottom_sheet` | 3.0.0 | Not installed; optional for advanced sheet behavior. |

## Recommended Follow-Up Work

1. Treat `web-user-interaction-audit.md` and `web-user-interaction-audit.json` as the new source of truth for Flutter parity work.
2. Add errata notes to the completed parity PRDs so future sessions do not trust the old checked boxes as proof.
3. Create child implementation tasks by surface, not by huge page batches:
   - Sheet/drawer parity: make `NutriSheet`/auth/weight/todo/ingredient sheets match the Web contract.
   - Calendar parity: adopt `table_calendar`, restore selected-date panel behavior, todos, and export.
   - Recipes/ingredient parity: restore grouped plans and full ingredient form.
   - Home parity: restore pet-centric header, expandable calendar, no-pet/no-plan cards, and detail overlays.
   - Weight/secondary-flow parity: replace demo/local-only state with API-backed behavior and `fl_chart`.
4. Use widget tests first for sheet close/back/busy/keyboard behavior, todo form validation, ingredient form validation, tab switching, and plan FAB routing.
