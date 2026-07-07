# Flutter Web Pixel Replication Plan

Date: 2026-06-24

## Objective

Make the Flutter Android client visually reproduce the existing Web mobile UI at a `390 x 844` viewport, using the archived Web screenshots as the visual source of truth and the current Flutter screenshots as gap evidence.

This is not a loose native redesign. The target is page-by-page and component-by-component visual parity: layout positions, card sizes, radii, shadows, colors, typography, bottom navigation, drawers/sheets, form density, sticky controls, empty/loading/error states, and representative overlay states.

## Source Evidence

Web baseline screenshots:

- `.trellis/tasks/archive/2026-06/06-20-flutter-visual-parity-audit/screenshots/web/*.png`

Current Flutter screenshots:

- `.trellis/workspace/lyz/visual-check-2026-06-24/screenshots/flutter/*.png`

Side-by-side comparison images:

- `.trellis/workspace/lyz/visual-check-2026-06-24/comparisons/*.png`

Primary Web source files:

- `apps/web/src/index.css`
- `apps/web/src/components/layout/BottomNav.jsx`
- `apps/web/src/components/auth/AuthDrawer.jsx`
- `apps/web/src/components/auth/AuthPanel.jsx`
- `apps/web/src/components/ui/drawer.jsx`
- `apps/web/src/pages/HomePage.jsx`
- `apps/web/src/pages/CalendarPage.jsx`
- `apps/web/src/pages/RecipesPage.jsx`
- `apps/web/src/pages/CreatePlan.jsx`
- `apps/web/src/pages/PlanSummary.jsx`
- `apps/web/src/pages/Profile.jsx`
- `apps/web/src/pages/ProfileEdit.jsx`
- `apps/web/src/pages/PetEdit.jsx`
- `apps/web/src/pages/WeightTrend.jsx`

Primary Flutter source files:

- `apps/mobile/lib/shared/nutri_shell.dart`
- `packages/mobile_design_system/lib/src/nutripaw_*.dart`
- `apps/mobile/lib/features/home/home_page.dart`
- `apps/mobile/lib/features/calendar/calendar_page.dart`
- `apps/mobile/lib/features/recipes/recipes_page.dart`
- `apps/mobile/lib/features/plan_create/plan_create_page.dart`
- `apps/mobile/lib/features/plan_summary/plan_summary_page.dart`
- `apps/mobile/lib/features/profile/profile_page.dart`
- `apps/mobile/lib/features/secondary_flows/secondary_flow_pages.dart`

## Critical Prerequisite: Comparable Fixtures

Pixel replication is impossible while screenshots render different dates, pets, avatars, meal names, and plan states.

Create a parity screenshot mode before page polish:

- Fixed viewport: `390 x 844`.
- Fixed logical date: `2026-06-20`, matching the archived Web captures.
- Fixed selected pet: Web baseline `小鸡毛`, avatar asset matching `apps/web` output.
- Fixed plan state: active plan present for Home, Calendar, Recipes, and Profile.
- Fixed plan summary state: both Web and Flutter must render either the same populated plan or the same empty state. Do not compare populated Flutter against empty Web.
- Fixed meal names/copy: use the Web Chinese fixture copy where the Web screenshot has Chinese text; do not use `Chicken pumpkin breakfast` in parity screenshots unless Web source also displays it for that state.
- Fixed auth drawer context: use the same route guard context text as the Web drawer screenshot.
- Fixed screenshot surfaces: every capture should start from a clean app state and route directly to the target.

Implementation shape:

- Add a Flutter-only screenshot fixture override, not production demo data, so regular development can still use English/sample backend data when useful.
- Add an injectable clock/date provider for screenshot tests and date-sensitive ViewModels.
- Keep Web capture seeded through localStorage/sessionStorage/mock handlers.
- Record the exact route, auth state, date, and mock seed beside each screenshot.

Acceptance:

- Calendar screenshot must show `2026年6月` with selected `20`, not `24`.
- `flutter test apps/mobile` must stop depending on the real current day.
- Side-by-side comparisons must pair equivalent UI states.

## Global Visual Tokens

Use the Web token set as authoritative.

### Colors

| Token | Web value | Flutter target |
| --- | --- | --- |
| Primary green | `#A3D9A5` | `NutriPawColors.primary` already correct |
| Secondary yellow | `#FFE898` | `NutriPawColors.secondary` already correct |
| Accent blue | `#B2EBF2` | `NutriPawColors.accentBlue` already correct |
| App background | `#FAFAF9` | `NutriPawColors.backgroundLight` already correct |
| Surface | `#FFFFFF` | keep pure white for cards/sheets |
| Main text | `#2D3748` | already correct |
| Muted text | `#718096` | already correct |
| Border | `#E5E7EB`, often `#F3F4F6` | use sparingly; Web cards rely more on shadow than border |
| Destructive | Tailwind red family | use red-500-ish text/background for delete buttons |

### Radius Map

The Web Tailwind theme overrides radii:

- `rounded-lg`: about `10px`
- `rounded-xl`: `12px`
- `rounded-2xl`: target `24-32px` depending component
- `rounded-3xl`: `32px`
- circular: `999px`

Flutter target map:

- Small controls: `12px`.
- Input fields and inline segmented active pills: `16px`.
- Standard cards: `24px` when Web uses `rounded-2xl`.
- Large hero/summary cards: `32px` when Web uses `rounded-3xl`.
- Bottom sheets/drawers: top radius `32px`.
- Bottom nav container: top radius `32px`.
- Central plan FAB and avatars: circular.

Do not use one global `NutriPawRadius.lg = 16` card radius for all parity cards.

### Shadows

Use the Web shadows, not Material elevation.

- `shadow-soft`: `0 4px 20px -2px rgba(0,0,0,0.05)`.
- `shadow-medium`: `0 8px 24px -4px rgba(0,0,0,0.10)`.
- `shadow-glow`: `0 0 15px rgba(163,217,165,0.40)`.
- Bottom nav: `0 -5px 20px rgba(0,0,0,0.03)`.
- Avoid visible card borders unless Web source uses `border border-gray-100`.

Flutter action:

- Add Web parity shadow constants and use them from page components.
- Make `NutriPawCard` support `variant: webSoft | bordered | gradient | none` rather than one bordered style.

### Typography

Web font stack:

- Body: `Plus Jakarta Sans`, `Geist Variable`, system fallback.
- Chinese glyphs come from browser fallback.

Flutter:

- Production CJK font is `NutriPawCjk` / Noto Sans SC. Keep it for glyph safety.
- Match size/weight/line-height rather than exact glyph shape.

Target sizes:

- Page title: `20px`, weight `700-800`.
- Section title: `18px` or `16px`, weight `700-800`.
- Card title: `14-16px`, weight `700`.
- Body: `14px`, line height about `20-22px`.
- Captions/chips: `11-12px`, weight `600-700`.
- Large numeric values: `48px` on Web weight page, `30-32px` where Flutter uses compact metric cards only if Web does.

### Page Layout

- Viewport: `390 x 844`.
- Standard horizontal page padding: `24px` (`px-6`).
- Main page section spacing: `24-32px`.
- Tab-page bottom padding: at least `112px` so content does not sit behind the fixed bottom nav.
- Full-screen secondary forms: no bottom nav; content scrolls; primary CTA visually fixed near bottom/safe area where Web does so.

## Shared Component Contracts

### 1. WebParityScaffold

Target:

- Background `#FAFAF9`.
- Optional sticky `WebParityHeader`.
- Body padding exactly `24px` horizontal by default.
- Tab pages reserve bottom nav space.
- Secondary pages do not show bottom nav.

Current Flutter issue:

- `NutriScaffold` defaults to `20px` horizontal padding and uses a generic top header with border on many pages.

Plan:

- Add `WebParityScaffold` or extend `NutriScaffold` with `visualMode: webParity`.
- Default tab page padding: `EdgeInsets.fromLTRB(24, 12, 24, 112)`.
- Default secondary padding: `EdgeInsets.fromLTRB(24, 16, 24, 24)`.
- Allow Home and Recipes to supply custom header slots instead of generic `NutriHeader`.

### 2. WebParityHeader

Target:

- Sticky at top.
- Safe-area aware.
- Horizontal padding `24px`.
- Background `#FAFAF9` with `95%` opacity and backdrop blur when sticky.
- Back icon size `24px`, touch target `44px`.
- Title `20px bold`.
- Subtitle `12px muted`.
- Optional bottom slot for segmented controls.

Plan:

- Replace generic `NutriHeader` on parity pages with Web-like header variants:
  - `petSelectorHeader` for Home.
  - `iconTitleHeader` for Recipes.
  - `centerTitleHeader` for Profile Edit/Pet Edit.
  - `titleSubtitleHeader` for Calendar/Plan Summary/Weight.

### 3. WebParityBottomNav

Web target:

- Fixed bottom full width.
- `bg-white/90`, backdrop blur.
- Top border `#F3F4F6`.
- Top radius `32px`.
- Padding: left/right `24px`, top `8px`, bottom safe area + `24px`.
- Five slots.
- Four side tabs show icons only, no visible labels in the Web screenshot.
- Central plan action is a raised `56 x 56` circular button, offset upward by `24px`.
- Central button color:
  - idle active: primary green with glow.
  - idle inactive: dark gray.
  - generating: secondary yellow and spinning icon.
  - completed: green-500/check icon.

Current Flutter issue:

- Bottom nav shows visible text labels under every icon, increasing visual weight and height.
- Central Plan item is prominent but still includes visible label.
- Flutter nav container padding is `10/8/10/8`, narrower than Web `24px`.

Plan:

- Add icon-only visual mode while preserving semantics labels.
- Height target: nav background begins around bottom `72-86px` depending safe area; central button top floats above nav.
- Side icon size `24px`; inactive color `#718096`; active color `#A3D9A5`.
- Hide labels in visual layout; labels remain in `Semantics`.
- Use exact icon mapping from Web Material Icons:
  - home: `home`
  - calendar: `calendar_today`
  - plan: `menu_book` / `sync` / `check_circle`
  - recipes: `restaurant_menu`
  - profile: `person`

Acceptance:

- `home-initial` bottom nav visually matches Web: icon-only side tabs and raised circular center button.

### 4. WebParityCard

Target variants:

- Soft card: white, radius `24-32px`, `shadow-soft`, no visible border.
- Bordered card: white, radius `24px`, `border #F3F4F6`, optional soft shadow.
- Gradient card: `linear-gradient(to bottom right, primary/10, white, secondary/10)`, radius `24px`, `shadow-soft`, optional border.
- CTA green panel: `primary/20`, radius `32px`, decorative blurred circles.

Current Flutter issue:

- `NutriPawCard` is always white + border + 16px radius + no soft shadow.

Plan:

- Extend card primitive with radius, border, shadow, gradient/background.
- Replace page-local `NutriPawCard` calls by visual role, not by one shared default.

### 5. WebParityButton

Target:

- Primary full-width CTA height `48px`, radius `12-16px`, bold text.
- Primary background `#A3D9A5`.
- Web often uses white text for primary buttons; dark-mode can use dark text. Match screenshot per surface.
- Small pills height `28-36px`, radius `999px` or `12px`.
- Active press scale `0.97-0.98`.
- Destructive buttons use red-50 background and red-500 text.

Current Flutter issue:

- `NutriButton` medium height `48`, radius `16`, OK structurally, but text color and icon placement vary from Web.

Plan:

- Add `WebParityButtonStyle` variants:
  - primaryCta
  - softPill
  - ghostText
  - dangerSoft
  - iconCircle

### 6. WebParityInputField

Auth Web target:

- Label `14px`, weight `600`.
- Input outer height about `56px`.
- Radius `16px` or `24px` depending sheet/page.
- White background.
- `shadow-soft`.
- Icon left `24px`, x `16px`.
- Text left padding `48px` when icon present.

Sheet form Web target:

- Labels often `12px`, uppercase/tracking for nutrition sheet groups.
- Inputs are `rounded-xl`, gray fill `#F9FAFB`, compact vertical padding `8-12px`.
- Nutrient grid inputs are compact: two columns, `gap 12px`, label `12px`, input py `8px`, radius `8-12px`.

Current Flutter issue:

- `NutriField` label + input column overflows in ingredient nutrient grid at `390px`.
- Input field radius always `16px`, fill white, border visible.

Plan:

- Add compact field mode for grid cells:
  - label `11-12px`
  - input height `40px`
  - radius `8px`
  - no nested large vertical label spacing
  - content padding `8px horizontal`, `8px vertical`
- Ingredient nutrient grid must use adaptive rows or a two-column layout with fixed cell min height `76-84px`, not current `GridView.count` ratio causing `67px` cell height.

Acceptance:

- `recipes-ingredient-sheet` capture emits no `RenderFlex overflowed`.

### 7. WebParitySheet / Drawer

Web target:

- Backdrop: black `32%` plus subtle blur.
- Max width `430px`.
- Bottom drawer top radius `32px`.
- Auth drawer height: `min(96dvh, 820px)`.
- Ingredient drawer height: `min(92dvh, 820px)`.
- Todo drawer height: `min(90dvh, 760px)`.
- Handle: centered `48 x 4px`, radius pill, color input/border gray.
- Body padding `24px`.
- Footer: sticky, two buttons, `24px` horizontal padding, top border when Web has it.
- Long content scrolls inside the sheet, not behind the footer.
- Sheet covers bottom nav; bottom nav must not show through below sticky footer.
- Drag/backdrop/back close enabled unless submitting/busy.

Current Flutter issue:

- Ingredient sheet footer ends above visible bottom nav; modal layer leaks.
- Some sheet body/footer spacing differs.
- Auth drawer top starts lower than Web and includes different density.

Plan:

- Make `showNutriSheet` use `useRootNavigator: true` when launched from tab pages so it overlays the shell/nav.
- Use full-width bottom alignment with `maxWidth: 430`.
- When actions exist, footer extends to the actual screen bottom/safe area, covering the bottom nav.
- Draggable long sheets use `DraggableScrollableSheet` with:
  - min `0.48`
  - initial `0.9`
  - max based on Web height factor.
- Auth drawer should be a dedicated `WebParityAuthDrawer` using the same frame, close icon, drag enabled while not submitting, height `0.96`.

Acceptance:

- Ingredient sheet screenshot shows no bottom nav underneath.
- Auth drawer top radius, handle, close button, title block, and input spacing align with Web within a few pixels.

### 8. WebParitySegmentedControl

Target:

- Container: white, radius `12px`, padding `4px`, `shadow-soft`.
- Two equal tabs for Recipes page.
- Active tab: primary green fill, text main/dark, optional icon.
- Inactive: transparent/white, muted text.
- Height about `40-44px`.

Current Flutter issue:

- Some controls are close but not standardized.

Plan:

- Add shared segmented control and replace Recipes main tab, ingredient scope, weight range, Create Plan mode selector.

### 9. WebParityAvatar / Pet Selector

Target:

- Pet avatar size `48px`.
- Image circular, object cover.
- Border `2px` white.
- `shadow-sm`.
- Online/status dot `12px`, bottom-right, green-500, border `2px` white.
- Add avatar uses dashed primary/50 border.

Plan:

- Use real fixture avatar assets for screenshots.
- Add `WebPetAvatar` with status dot and fallback initial/icon.

## Page Plans

## Home `/`

Baseline: `home-initial.png`, `home-expanded-calendar.png`, `home-weight-record-sheet.png`.

Current mismatch:

- Flutter header is generic and uses pale icon avatar + `Momo`; Web header is pet selector with real avatar + `小鸡毛`.
- Flutter bottom nav has labels; Web side tabs are icon-only.
- Flutter cards are bordered and rectilinear; Web cards are softer, shadowed, and denser.
- Flutter meal copy and badges are English.

Target component tree:

1. `WebParityHomeHeader`
   - Container: sticky/safe, padding `24px`, height roughly `76-84px`.
   - Left: avatar `48`, status dot `12`, eyebrow `计划用于`, pet name `20px bold`, small pet icon.
   - Right: optional chevron / pet selector affordance.
2. `HomeCalendarPreview`
   - Section heading: `本周` or selected date, `24px bold`.
   - Subtitle: `AI计划：体重管理`, `14px`.
   - Link button `日历` with green text and chevron.
   - Collapsed week card: white, radius `32px`, shadow-soft, padding `12px`.
   - Seven day cells: equal width, weekday `12px`, date circle `40px`, selected/today green fill, marker dot `6px`.
   - Expanded month: `react-calendar` equivalent inside white card radius `24px`, padding `12px`.
3. `NutritionProgressCard`
   - Card: gradient `primary/10 -> white -> secondary/10`, radius `24px`, shadow-soft, padding `24px`.
   - Header: `每日营养`, subtitle completion text.
   - Left progress ring: about `96-104px`, thick `10px`, number center.
   - Right macro bars: labels `12px`, value right aligned, bar height `8px`, radius pill.
4. `MealList`
   - Section header: `今日餐食`, progress chip.
   - Meal card: white, radius `24px`, shadow-soft, padding `20px`.
   - Icon circle `48px`.
   - Title `14px` bold Chinese, subtitle `12px`.
   - Completion circle/check at right `48px`.
   - Expanded/details overlay uses Web `PlanDetails` visual language.
5. Weight/action cards
   - Match Web weight card visual role: soft card, green/yellow accents, CTA buttons.

Implementation order:

1. Add fixture data to make Home text/avatar/date match Web.
2. Replace Flutter header with `WebParityHomeHeader`.
3. Replace `NutriPawCard` styling for calendar/nutrition/meal cards.
4. Hide bottom nav labels.
5. Restore expanded month calendar visual.

Acceptance:

- `home-initial-side-by-side.png` should show matching header, bottom nav, week strip shape, nutrition gradient, and first meal row density.
- Element drift target: within `3-6px` for primary block edges; no major content block order changes.

## Calendar `/calendar`

Baseline: `calendar-initial.png`.

Current mismatch:

- Flutter screenshot uses `6/24` with empty plan; Web baseline uses `6/20` with plan group.
- Flutter month card has borders and English weekday labels; Web uses Chinese weekdays and softer card.
- Flutter selected-date panel renders empty plan because of fixture date.

Target component tree:

1. `WebParityHeader`
   - Back icon left, title `饮食日历`, subtitle `1只宠物有饮食计划`, right export icon.
2. `CalendarMonthCard`
   - White, radius `32px`, shadow-soft, padding `16-24px`.
   - Navigation title centered `2026年6月`; left/right chevrons.
   - Weekday labels: `周一`...`周日`, `12px`, gray.
   - Tile size about `40 x 40`.
   - Today/selected green rounded square/circle exactly like Web.
   - Dots: meal green, todo blue, today yellow/green per legend.
   - Legend at bottom left, today pill at bottom right.
3. `SelectedDatePanel`
   - Date heading `6月20日周六`.
   - Diet plan card: white, radius `24px`, shadow-soft, padding `16px`.
   - Pet row with avatar `32px`, pet name, count `1/3餐`, chevron.
   - Progress bar height `8px`, full width.
   - Detail link green, arrow.
4. `TodoCard`
   - White, radius `24px`, shadow-soft.
   - Plus FAB/pill matching Web.

Implementation order:

1. Add fixed date provider and screenshot seed.
2. Convert weekday labels and tile sizing to Web values.
3. Align month card radius/shadow/padding.
4. Align selected plan group card and todo card.
5. Fix app test to select a known plan date or inject fixed current date.

Acceptance:

- `flutter test apps/mobile` passes without real-date flakiness.
- `calendar-initial` shows the plan group and `查看详情` in the same visual region as Web.

## Recipes `/recipes`

Baselines: `recipes-plans.png`, `recipes-ingredients.png`, `recipes-delete-confirm.png`.

Current mismatch:

- Flutter ingredients screenshot shows richer ingredient data than Web baseline state; fixture mismatch.
- Bottom nav labels differ from Web.
- Ingredient tab shape is close but spacing/card styles differ.
- Ingredient sheet has overflow and leaks bottom nav.

Target component tree:

1. `RecipesHeader`
   - Safe header, padding `24px`.
   - Icon circle `40px`, background primary/15.
   - Title `食谱与食材`, subtitle.
   - Bottom segmented control full width, white card, radius `12px`, padding `4px`, shadow-soft.
2. Plans tab
   - Pet group header row: avatar `40px`, pet name, count, chevron.
   - Plan card: white, radius `24px`, border only when Web uses it, padding `20px`.
   - Action buttons: apply green, view gray, delete red soft.
3. Ingredient sticky filter block
   - Sticky below header, background `#FAFAF9/95`, blur.
   - Search field: radius `16px`, height `48px`, icon left, clear button right.
   - Scope segmented: white, radius `12px`, padding `4px`.
   - Category chips: horizontal scroll, height `28-32px`, pill radius.
4. Ingredient card
   - White, radius `16-24px`, border gray-100, padding `16px`.
   - Icon square/circle per Web `IngredientIcon`.
   - Nutrition grid four columns.

Ingredient sheet target:

- Height `min(92dvh, 820px)`.
- Top radius `32px`.
- Header centered, title `18px bold`, subtitle `12px muted`.
- Body padding `24px`, `space-y-4`.
- Icon picker:
  - current icon preview `48px`.
  - grid 6 columns, gap `8px`, max height `192px`, gray background, radius `12px`.
- Sections:
  - section wrapper border gray-100, radius `12px`.
  - header `px 12`, `py 10`.
  - content `px 12 pb 12 pt 4`.
- Basic info:
  - name full width.
  - category/subcategory two-column grid, gap `12px`.
- Nutrient grid:
  - two columns, gap `12px`.
  - compact labels and inputs.
  - no overflow at 390 width.
- Footer:
  - sticky two equal buttons.
  - top border `#F3F4F6`.
  - full bottom safe coverage hiding bottom nav.

Implementation order:

1. Fix shared sheet overlay/nav leakage.
2. Fix compact field/nutrient grid overflow.
3. Match Recipes header and segmented controls.
4. Align cards and filters.
5. Re-seed screenshots so plans/ingredients states are comparable.

Acceptance:

- No overflow logs during `recipes-ingredient-sheet` capture.
- No bottom nav visible under sheet footer.
- Header/segmented/filter block matches Web geometry.

## Auth Drawer

Baseline: `auth-drawer.png`.

Current mismatch:

- Flutter drawer top starts lower than Web.
- Flutter title area includes extra `登录` route heading, making content taller.
- Input styling is close but not as soft/large as Web.
- Close button/drag handle density differs.

Target:

- Backdrop black `32%` with blur.
- Drawer height `min(96dvh, 820px)`, max width `430px`.
- Top radius `32px`.
- Handle `48 x 4px`, margin top `12px`.
- Close icon absolute right `16px`, top `16px`, touch target `32px`.
- Body `px 24`, top `36px`.
- Context pill: primary/10, radius pill, `12px bold`.
- Title `24px bold`.
- Description `14px`, line height `24px`.
- Inputs: label `14px semibold`, field `56px`, radius `24px`, soft shadow, icons left.
- Primary button: `48px`, radius `16px`, green, bold, arrow icon.
- Secondary link centered, green.

Plan:

- Replace AuthDrawerHost visual frame with the shared WebParitySheet frame.
- Remove redundant route title above auth panel when drawer mode is used.
- Reuse exact Web AuthPanel copy and spacing.
- Enable drag/backdrop close except while submitting.

Acceptance:

- `auth-drawer-side-by-side.png` matches top edge, title position, input field height, and CTA vertical position.

## Profile `/profile`

Target:

- Use Web Profile source, not current generic settings-card look.
- Header safe-area spacing but minimal chrome.
- User card: white radius `24-32px`, shadow-soft.
- Pet cards: avatar, pet metadata, action buttons.
- Settings rows: white rows/cards with theme/logout actions.

Plan:

- Build profile-specific Web card components after global card/nav work.
- Keep API/ViewModel behavior separate from visual refactor.

Acceptance:

- `profile.png` shows same major block order and card density as Web.

## Profile Edit `/profile/edit`

Baseline: `profile-edit.png`.

Current mismatch:

- Flutter uses left-aligned card-like avatar row; Web centers avatar and text.
- Web has centered title header and fixed-looking bottom CTA.
- Flutter fields are more compact and bordered.

Target:

- Full-screen secondary route, no bottom nav.
- Header: centered title `编辑个人资料`, back icon left.
- Avatar picker centered:
  - circle `96px`.
  - border primary/soft, gray fill.
  - label `点击更换头像`.
- Form padding `24px`, fields stacked.
- Inputs:
  - white, radius `24px`, shadow-soft.
  - disabled email gray fill.
  - icon left.
- Primary save button:
  - fixed/safe-area bottom region where Web places it.
  - height `60px`, radius `24px`, margin `24px`.

Plan:

- Add `WebSecondaryFormScaffold` with fixed footer CTA.
- Refactor ProfileEdit page visual tree to Web order.

Acceptance:

- `profile-edit-side-by-side.png` shows centered avatar and bottom save CTA like Web.

## Pet Edit `/pet/edit/:id`

Target:

- Same `WebSecondaryFormScaffold`.
- Header title centered; delete icon/button in header.
- Avatar picker centered.
- Form fields match Web ordering.
- Allergens/health tags use Web chip/tag input density.
- Delete confirm uses Web destructive dialog style.

Plan:

- Reuse ProfileEdit primitives.
- Add fixture pet copy and avatar.

## Onboarding

Baselines: `onboarding-step1.png`, `onboarding-step2.png`, `onboarding-step3.png`.

Target:

- Full-screen shell with safe header, step indicator, scrollable body, fixed footer CTA.
- Step indicator bar height `6px`, radius pill.
- Step 1 photo/name layout.
- Step 2 species/gender/breed/age/weight controls.
- Step 3 chips/tag inputs and enhanced selects.

Plan:

- Build `WebOnboardingScaffold`.
- Match each step against Web screenshots after Profile/Pet edit primitives land.

## Weight Trend `/pet/:id/weight`

Baseline: `weight-trend.png`, `weight-record-sheet.png`.

Current mismatch:

- Web baseline captured sparse/empty state while Flutter shows populated chart; data mismatch.
- Web summary is one large gradient hero card; Flutter uses two metric cards.
- Web has range selector white pill card; Flutter shape differs.

Target:

- Header with back + centered/left title `体重曲线`.
- Summary hero:
  - `primary/20` gradient panel, radius `32px`, padding `24px`.
  - Large numeric `48px bold`, `kg` label.
  - Pet/current weight caption.
- Range selector:
  - white, radius `12px`, padding `4px`, shadow-soft.
  - four equal tabs: `30天`, `90天`, `半年`, `1年`.
  - active green rounded `12px`.
- Chart card:
  - white, radius `24px`, shadow-soft, padding `16px`.
  - chart height `224px`.
  - empty/skeleton states match Web.
- History rows:
  - white, radius `24px`, shadow-soft, padding `16px`.
- Add button:
  - floating `56px` green circle at bottom right when Web uses FAB.

Weight record sheet:

- Drawer header centered, title `记录体重`.
- Weight scale/wheel component preferred over plain numeric field.
- Date and notes fields gray `rounded-xl`.
- Footer two buttons.

Plan:

- Seed equivalent empty/populated state first.
- Refactor summary hero and range selector.
- Align sheet with Web drawer footer.

## Plan Create `/plan/create`

Baseline: `plan-create.png`.

Target:

- Header title `智能饮食规划`, back, help icon.
- Step cards with numbered markers.
- Horizontal pet cards:
  - selected border/ring primary.
  - inactive opacity/grayscale behavior.
  - add pet dashed card.
- Requirements card radius `32px`.
- Recommended tag chips with active check.
- Bottom mode segmented (`预览` / `详细`) and full-width CTA.

Plan:

- Introduce `WebStepSection`, `WebPetChoiceCard`, `WebTagChip`.
- Match bottom CTA and mode control before AG-UI behavior work.

## Plan Summary `/plan/summary`

Baseline limitation:

- Archived Web screenshot is empty, current Flutter screenshot is populated. Need a populated Web mock seed before pixel claims.

Target populated structure:

- Header `专属计划`, subtitle `为 [pet] 定制`, back home.
- Empty state if no plan: centered icon, text, CTA, no fake populated content.
- Populated:
  - plan title card.
  - week selector cards.
  - nutrition overview card.
  - expandable principles/suggestions cards.
  - meal timeline/list.
  - sticky/final save/apply and retry actions.
- Meal detail overlay:
  - translucent black backdrop.
  - rounded `32px` detail surface.
  - gradient header.
  - close button.
  - ingredient icons, macro cards, micronutrient chips.

Plan:

- Add Web populated plan fixture.
- Align empty state first if fixture remains empty.
- Then align populated state and meal overlay.

## Daily Dashboard `/dashboard/daily`

Target:

- Respect `date=YYYY-MM-DD` query and back target.
- Header/date strip.
- Meal list and completion toggles.
- Weight card mini trend.
- Weight record sheet.

Plan:

- Reuse Home meal cards and Weight components after those are aligned.
- Do not create separate visual variants.

## Implementation Phases

### Phase 0: Evidence And Harness

- Add fixed screenshot fixture/date provider.
- Re-run Web and Flutter captures into a fresh task/workspace folder.
- Add side-by-side generation script.
- Add overflow detection to fail captures except where explicitly recorded.

Exit criteria:

- Every target surface has Web and Flutter screenshots of the same state.
- `flutter test apps/mobile` no longer has date-sensitive failures.

### Phase 1: Shared Token And Primitive Alignment

- Extend card, button, input, segmented, header, bottom nav, sheet primitives.
- Keep old primitives available if non-parity surfaces still need them.
- Add widget tests for primitive geometry/state:
  - bottom nav icon-only + central FAB
  - sheet covers bottom nav
  - compact field grid no overflow
  - fixed footer CTA scaffold

Exit criteria:

- Shared primitive screenshots match Web component snippets before page work.

### Phase 2: Global Shell And Sheets

- Bottom nav icon-only Web parity.
- Auth drawer Web parity.
- Generic `showNutriSheet` root overlay/nav leak fix.
- Ingredient/weight/todo sheet frame alignment.

Exit criteria:

- `auth-drawer`, `recipes-ingredient-sheet`, `home-weight-record-sheet`, `weight-record-sheet` show no structural mismatch in shell/drawer chrome.

### Phase 3: Home And Calendar

- Home pet header, calendar preview, nutrition card, meal cards.
- Calendar fixed date, month card, selected plan group, todo card.

Exit criteria:

- `home-initial`, `home-expanded-calendar`, `calendar-initial` match major block positions, radii, and text state.

### Phase 4: Recipes And Ingredient CRUD

- Recipes header/segmented.
- Plans grouped by pet.
- Sticky filters.
- Ingredient cards.
- Full ingredient sheet form.

Exit criteria:

- `recipes-plans`, `recipes-ingredients`, ingredient sheet, delete confirm match Web structure.

### Phase 5: Secondary Forms And Weight

- Profile edit, Pet edit, Onboarding shell.
- Weight trend hero/range/chart/history.
- Weight sheet.

Exit criteria:

- `profile-edit`, `pet-edit`, `onboarding-step1..3`, `weight-trend`, `weight-record-sheet` pass visual review.

### Phase 6: Plan Create, Plan Summary, Daily Dashboard

- Create Plan step layout and bottom CTA.
- Plan Summary empty/populated state and meal overlay.
- Daily dashboard reused meal/weight components.

Exit criteria:

- `plan-create`, `plan-summary`, `plan-summary-meal-detail`, `daily-dashboard` have comparable seeded screenshots and pass visual review.

## Verification Plan

Commands:

```powershell
flutter pub get
dart run build_runner build # from packages/mobile_api when API sources changed
flutter analyze
flutter test apps/mobile
flutter test packages/mobile_api
flutter test packages/mobile_core
flutter test packages/mobile_design_system
cd apps/mobile
flutter build apk --debug
cd ../..
npm run web:build
```

Visual gates:

- Capture Web baseline at `390 x 844`.
- Capture Flutter fallback screenshot at `390 x 844`.
- Android emulator/device screenshots remain required before final release parity claims.
- Every screenshot referenced by the report must exist.
- No `RenderFlex overflowed` logs during visual captures.
- No bottom nav visible under modal sheet footers.
- No visible English chrome where Web baseline is Chinese.
- Bottom nav side tabs are icon-only in parity mode.
- Page block order and primary component bounds match within a small visual tolerance.

Suggested measurable thresholds after fixture parity:

- Primary component top/left/right edges: within `3-6px`.
- Radii: within `2px`.
- Colors: use exact tokens; visual differences only from renderer antialiasing.
- Font sizes: within `1px`; weight visually equivalent.
- Shadows: same blur/offset/opacity family; no Material elevation shadows unless Web has an equivalent.

## Known Hard Limits

- Browser and Flutter text rendering will not be pixel-identical because font stacks differ. Match hierarchy, size, line-height, weight, and wrapping.
- Android final screenshots are not available in the current environment; widget-test screenshots are fallback evidence only.
- Plan Summary cannot be pixel-judged until Web and Flutter render the same populated/empty state.
- Some Web overlay captures were previously blocked by locator/mock limitations; the harness needs repair before final overlay parity.

## First Fix Slice Recommendation

Start with a narrow but foundational slice:

1. Add fixed screenshot fixture/date provider.
2. Replace bottom nav visual with Web icon-only layout.
3. Fix `NutriSheet` root overlay so sheets cover bottom nav.
4. Add compact field mode and fix ingredient grid overflow.
5. Re-capture `home-initial`, `calendar-initial`, `recipes-ingredient-sheet`, and `auth-drawer`.

This slice removes the most obvious global mismatches and makes later page-level pixel work meaningful.
