# Flutter visual parity audit

Date: 2026-06-20

## Method and environment

- Web baseline: Vite dev server at `http://127.0.0.1:5173`, captured with Playwright using installed Chrome, `390x844` viewport, Web mock mode forced through localStorage.
- Flutter evidence: Android device/emulator was unavailable. Captures use a task-owned Flutter widget-test screenshot harness at `tools/flutter_visual_capture_test.dart`, fixed `390x844` surface, authenticated demo state, and real Windows text/icon fonts loaded for readable images.
- Baseline interpretation: Web screenshots are primary visual references where captured. For Web overlays that automated capture could not open, the baseline is the archived Web interaction audit and source files named in `prd.md`.
- Scope: audit-only. No production UI fixes were made.

## Route coverage

| Surface | Web evidence | Flutter evidence | Status |
| --- | --- | --- | --- |
| Home `/` | `screenshots/web/home-initial.png`, `home-expanded-calendar.png`, `home-weight-record-sheet.png` | `screenshots/flutter/home-initial.png`, `home-expanded-calendar.png`, `home-meal-detail.png`, `home-weight-record-sheet.png` | Covered; Web meal-detail click blocked, source audit used |
| Calendar `/calendar` | `screenshots/web/calendar-initial.png` | `screenshots/flutter/calendar-initial.png`, `calendar-todo-sheet.png` | Covered; Web todo sheet click blocked, source audit used |
| Recipes `/recipes` | `screenshots/web/recipes-plans.png`, `recipes-ingredients.png`, `recipes-delete-confirm.png` | `screenshots/flutter/recipes-plans.png`, `recipes-ingredients.png`, `recipes-ingredient-sheet.png` | Covered; Web ingredient sheet click blocked, source audit used |
| Create Plan `/plan/create` | `screenshots/web/plan-create.png` | `screenshots/flutter/plan-create.png` | Covered |
| Plan Summary `/plan/summary` | `screenshots/web/plan-summary.png` | `screenshots/flutter/plan-summary.png`, `plan-summary-meal-detail.png` | Covered; Web meal-detail click blocked, source audit used |
| Profile `/profile` | `screenshots/web/profile.png` | `screenshots/flutter/profile.png` | Covered |
| Onboarding step1..3 | `screenshots/web/onboarding-step1.png`, `step2.png`, `step3.png` | `screenshots/flutter/onboarding-step1.png`, `step2.png`, `step3.png` | Covered |
| Profile Edit | `screenshots/web/profile-edit.png` | `screenshots/flutter/profile-edit.png` | Covered |
| Pet Edit | `screenshots/web/pet-edit.png` | `screenshots/flutter/pet-edit.png`, `pet-delete-confirm.png` | Covered; Web delete confirm click blocked, source audit used |
| Weight Trend | `screenshots/web/weight-trend.png`, `weight-record-sheet.png` | `screenshots/flutter/weight-trend.png`, `weight-record-sheet.png` | Covered |
| Daily Dashboard | `screenshots/web/daily-dashboard.png` | `screenshots/flutter/daily-dashboard.png` | Covered |
| Auth drawer/panel | `screenshots/web/auth-drawer.png` | `screenshots/flutter/auth-drawer.png` | Covered |

## Findings

### P1 - Global copy and navigation still diverge from Web

- Surface: shell, bottom nav, protected drawers, secondary flows
- Evidence: `screenshots/web/home-initial.png`, `screenshots/flutter/home-initial.png`, `screenshots/flutter/auth-drawer.png`, `screenshots/flutter/profile-edit.png`
- Web expectation: Chinese-first copy, icon-forward bottom nav with a visually raised central plan action, and route-level Chinese labels from the Web app.
- Flutter observed: Main pages have improved Chinese page headings, but bottom nav labels remain English (`Home`, `Calendar`, `Plan`, `Recipes`, `Profile`) and auth/secondary-flow copy is still mostly English (`Continue your pet nutrition plan`, `Save profile`, `Delete pet`, `Weight trend`).
- Recommendation: Treat copy parity as a shared pass before route-specific polish. Localize bottom nav, auth drawer, profile/pet edit, onboarding action labels, and weight trend labels to match the Web audit unless a product-copy decision explicitly changes them.

### P1 - Home hierarchy is functional but visually different from Web

- Surface: `/`
- Evidence: `screenshots/web/home-initial.png`, `screenshots/flutter/home-initial.png`, `screenshots/web/home-expanded-calendar.png`, `screenshots/flutter/home-expanded-calendar.png`
- Web expectation: Pet-centric sticky header with real avatar, compact rounded week card, soft gradient nutrition card, dense Chinese meal cards, and a raised central plan button.
- Flutter observed: Pet header is close structurally but uses a pale icon avatar and different spacing. Calendar and nutrition sections use bordered cards rather than Web's softer elevated/gradient treatment. Meal names and badges are English, and the bottom nav labels create extra visual weight.
- Recommendation: Rework Home as a focused follow-up: avatar/header fidelity, nutrition card treatment, Chinese meal copy, and bottom-nav visual contract first; then refine meal detail overlay.

### P1 - Drawer/sheet layering is not consistently Web-equivalent

- Surface: auth drawer, ingredient sheet, weight/todo sheets
- Evidence: `screenshots/web/auth-drawer.png`, `screenshots/flutter/auth-drawer.png`, `screenshots/flutter/recipes-ingredient-sheet.png`, `screenshots/flutter/home-weight-record-sheet.png`
- Web expectation: Base UI drawers cover the bottom viewport with backdrop, safe-area footer, internal scrolling, drag handle, and no visible bottom nav competing with sheet footer.
- Flutter observed: Sheets are real modal sheets, which is a good native base. However, the Flutter ingredient sheet screenshot still shows the app bottom nav behind/below the sheet footer, making the modal layer feel visually leaky. Auth drawer copy and density differ from Web.
- Recommendation: Audit `NutriSheet`/auth drawer layering with a 390-wide route test. Ensure near-fullscreen sheets own the bottom safe area and visually suppress or cover bottom navigation behind the modal.

### P1 - Ingredient form has a 390-wide layout overflow during capture

- Surface: `/recipes` ingredient sheet
- Evidence: `screenshots/flutter/recipes-ingredient-sheet.png`; capture command emitted repeated `RenderFlex overflowed by 13 pixels on the bottom` at `packages/mobile_design_system/lib/src/nutripaw_field.dart:36` while rendering the ingredient sheet grid.
- Web expectation: Long ingredient form scrolls inside a bottom drawer with stable field sizing, sticky footer, category/subcategory validation, macro/mineral/vitamin/fatty/other nutrient sections.
- Flutter observed: The top of the sheet now includes icon and basic fields, but the fixed grid field constraints overflow at the audit viewport. The screenshot also suggests the modal footer and bottom nav compete near the bottom edge.
- Recommendation: Fix field grid row heights or switch the nutrient grid to adaptive rows at phone widths. Add a widget test that pumps the ingredient sheet at `390x844` and fails on overflow.

### P1 - Secondary flow parity is mostly structure-first, not Web-faithful

- Surface: onboarding, profile edit, pet edit, weight trend, daily dashboard
- Evidence: `screenshots/web/onboarding-step1.png`, `screenshots/flutter/onboarding-step1.png`, `screenshots/web/pet-edit.png`, `screenshots/flutter/pet-edit.png`, `screenshots/web/weight-trend.png`, `screenshots/flutter/weight-trend.png`
- Web expectation: Full-screen secondary flows with Chinese copy, Web-specific form ordering, fixed/safe-area footer CTA, and richer pet/weight controls.
- Flutter observed: Routes exist and render stable native pages, but much of the copy remains English and the form density/control treatment differs. Weight trend does use a chart/list surface, but route chrome and action labels diverge.
- Recommendation: Split secondary-flow parity into a dedicated follow-up: copy pass, form control parity, footer CTA behavior, and API-backed state verification.

### P2 - Calendar is close structurally but differs in density and action treatment

- Surface: `/calendar`
- Evidence: `screenshots/web/calendar-initial.png`, `screenshots/flutter/calendar-initial.png`, `screenshots/flutter/calendar-todo-sheet.png`
- Web expectation: Rounded month card with meal/todo markers and legend, selected-date panel with pet diet-plan group, todo card, and compact plus/export actions.
- Flutter observed: `table_calendar` gives a credible month grid and selected-date panel. Differences remain in spacing, English pet name, action button shape, and the selected pet group row treatment. Todo sheet exists in Flutter, but Web automated todo capture was blocked and source audit remains the overlay baseline.
- Recommendation: Keep this as P2 after global/sheet issues. Align legend, group row density, action copy, and todo sheet semantics.

### P2 - Recipes page structure is closer, but Web grouping and sticky controls still differ

- Surface: `/recipes`
- Evidence: `screenshots/web/recipes-plans.png`, `screenshots/flutter/recipes-plans.png`, `screenshots/web/recipes-ingredients.png`, `screenshots/flutter/recipes-ingredients.png`
- Web expectation: Header icon/title with pill segmented control, saved plans grouped by pet, sticky ingredient filters, and full ingredient CRUD sheet.
- Flutter observed: Header and segmented tabs are now visually closer than the earlier audit described, but card grouping, filter density, and overlay layering still diverge. Some Web ingredient API surfaces could not be captured automatically because the Web ingredient handler is not fully mock-backed.
- Recommendation: After sheet fixes, compare recipes with backend or richer mock data so grouping and ingredient CRUD can be verified end to end.

### P2 - Plan summary and meal detail need stronger comparable state

- Surface: `/plan/summary`
- Evidence: `screenshots/web/plan-summary.png`, `screenshots/flutter/plan-summary.png`, `screenshots/flutter/plan-summary-meal-detail.png`
- Web expectation: Week selector, nutrition sections, expandable principles/suggestions, meal timeline, detailed modal overlay, and save/apply handling.
- Flutter observed: Flutter renders a fuller summary in demo state than the captured Web route, while the Web mock route captured a sparse/no-result state. The archived Web audit remains the richer baseline for meal detail and pending-save behavior.
- Recommendation: Add a Web mock seed or URL setup for a populated plan summary before making pixel-level claims. Use the current Flutter screenshots only for route-level and overlay-shape review.

## Native acceptable differences

- Using Flutter `Scaffold` and `StatefulShellRoute.indexedStack` for tab structure is acceptable if visual spacing and state behavior match the Web contract.
- `table_calendar` and `fl_chart` are acceptable native replacements for Web `react-calendar` and Recharts; parity should focus on markers, labels, density, and user affordances rather than exact implementation.
- Flutter `showModalBottomSheet`/`NutriSheet` is an acceptable drawer foundation, but sheet coverage, footer behavior, drag/back handling, and keyboard behavior still need route-level verification.
- Widget-test screenshots are acceptable fallback evidence for this audit because no Android emulator/device is available; they are not a replacement for a final Android device visual pass.

## Recommended fix order

1. Global copy and shell parity: bottom nav labels/icons, auth drawer copy, common route labels.
2. Sheet/drawer layering: bottom nav coverage, safe-area footer, `390x844` overflow tests, ingredient sheet field grid.
3. Home visual fidelity: pet header, nutrition card, meal copy/cards, meal detail overlay.
4. Secondary flow copy and form parity: onboarding/profile/pet/weight/daily dashboard.
5. Calendar and recipes density polish.
6. Plan summary populated-state capture and detailed meal overlay parity.

## Blocked or limited captures

- Android-native screenshots were blocked: `flutter devices` listed Windows, Chrome, and Edge only; no Android emulator/device was available.
- Flutter web fallback was unavailable because `apps/mobile` has no `web/` platform directory.
- Web automated overlay clicks were blocked for: `home-meal-detail`, `calendar-todo-sheet`, `recipes-ingredient-sheet`, `plan-summary-meal-detail`, and `pet-delete-confirm`. The report uses the archived Web interaction audit and source files as baseline for those overlays.
- Web ingredient data is not fully mock-backed, so recipes ingredient capture may not represent the richest backend state.

## Screenshot index

- Web screenshots: `screenshots/web/*.png`
- Flutter screenshots: `screenshots/flutter/*.png`
- Web capture results: `web-capture-results.json`
- Flutter capture harness: `tools/flutter_visual_capture_test.dart`

