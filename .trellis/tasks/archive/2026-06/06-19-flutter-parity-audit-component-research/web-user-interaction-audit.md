# Web User Interaction Audit

Date: 2026-06-19

Scope: user-facing behavior in `apps/web/src/App.jsx`, `apps/web/src/pages`, and shared Web UI components that Flutter parity work must reproduce or consciously replace.

## Evidence And Artifact Status

- `page-inventory.md` is useful as a route/API map, but it is not deep enough for page reconstruction. It does not fully describe visual hierarchy, exact overlay behavior, per-click results, or route chains.
- `component-design-token-inventory.md` is useful as the token/component source, especially for radius, shadows, safe-area behavior, drawer/sheet expectations, and package candidates.
- `flutter-main-tab-pages-parity/parity-checklist.md` is too shallow to prove parity. It lists high-level expectations but does not verify actual layout and user interaction details.
- No historical artifact was deleted because the older inventory files are still referenced by active and archived Trellis tasks. This audit supersedes them for Flutter UI parity decisions.

## Global Shell

The Web app is a mobile-first SPA with a Capacitor/WebView posture.

- Provider stack: `UserProvider`, `PetProvider`, `MealProvider`, `PlanGenerationProvider`, `ToastProvider`, `AnchoredToastProvider`, `AuthEntryProvider`, then `ErrorBoundary`.
- Route loading uses two tiers:
  - Initial auth load uses a full splash screen with brand icon, decorative motion, and dot loading.
  - Lazy route fallback uses a centered primary spinner on app background.
- Tab routes are `/`, `/calendar`, `/recipes`, `/plan/create`, `/plan/summary`, `/profile`.
- Tab routes render through `Layout`, which appends fixed `BottomNav`.
- Non-tab routes are full-screen pushes without bottom nav: onboarding, planning, edit pages, weight trend, daily dashboard, AG-UI, login.
- `ProtectedRoute` requires auth and otherwise renders `RestrictedPreview` with an auth prompt.
- `PreviewableRoute` allows unauthenticated preview for tab routes, auto-prompting except on `/`.
- `/login` redirects authenticated users back to `/`.
- Legacy AG-UI aliases redirect to current routes: `/agui-plan` -> `/plan/create`, `/agui-plan/run` -> `/planning/detailed`, `/agui-plan/result` -> `/plan/summary`.
- Unknown paths redirect to `/`.
- Android hardware back is centralized through `useBackButton`; individual sheets also register handlers while open.
- Native notification taps deep-link to `notification.notification.extra.route`.

## Shared Visual Contract

- Background: `background-light` / `background-dark`; cards/sheets use surface tokens.
- Page content is compact and mobile dense, usually `px-6`, vertical section gaps, and `pb-24` to `pb-32` to avoid the fixed bottom nav.
- Common card radius is `rounded-2xl` or `rounded-3xl`; smaller controls use `rounded-xl`; avatars and central FABs use full circles.
- Primary action buttons use green primary background, bold text, `rounded-xl` or `rounded-2xl`, glow shadow, hover brightness, and active scale.
- Cards use `shadow-soft`; more elevated selected/hover states use `shadow-medium`; the central plan FAB can use `shadow-glow`.
- `PageHeader` is sticky, `top-0`, `z-50`, safe-area aware, `px-6`, translucent background with backdrop blur, and supports title/subtitle/back/right/left/bottom slots.
- `BottomNav` is fixed bottom, full width, safe-area padded, rounded top `3xl`, translucent, blurred, with five slots and a raised central Plan button. It hides when native keyboard is visible.
- Toasts are Base UI top-centered stacked/collapsible toasts, not plain browser alerts. They support success/error/info/loading/action variants, swipe exit, repeated-message animation replay, and anchored variants.
- Confirm dialogs use Base UI AlertDialog with a blurred black backdrop, rounded white/dark surfaces, two buttons, destructive red action styling, and mobile bottom-stick behavior at small widths.

## Drawer And Sheet Contract

The Web bottom drawers are real Base UI drawers, not static panels.

- `Drawer` sets `swipeDirection` from position; bottom drawers swipe down.
- `DrawerPopup` renders through a portal with backdrop, fixed viewport, transform-driven enter/exit, safe-area bottom padding, drag/swipe CSS variables, nested drawer scaling support, and optional drag handle.
- Bottom drawer popup uses `rounded-t-2xl`, border-top, shadow, and a bottom safe-area footer.
- `DrawerPanel` can wrap content in a scroll area with `touch-auto`; long forms scroll inside the sheet.
- `DrawerFooter` reserves safe-area bottom and can be sticky with top border/muted background.
- Open-change handlers usually call `onClose` only when not saving/submitting.
- Sheets register Android back handlers and swallow back while submitting/saving.
- Auth drawer watches `visualViewport` to detect keyboard, scrolls focused inputs into view, keeps mounted, and disables closing while submitting.

## Route Details

### Home `/`

Source: `apps/web/src/pages/HomePage.jsx`.

Layout:
- Sticky `PageHeader` uses a custom left slot, not a plain "Home" title.
- Header left slot shows selected pet avatar or add avatar, green online dot, eyebrow text (`计划用于` / `欢迎使用`), selected pet name, and a small pet/arrow icon.
- Main content is `px-6 space-y-8`, bottom padded for the nav.
- First section is a week calendar preview. Collapsed mode is a compact seven-day strip inside a rounded white card. Expanded mode animates open to a `react-calendar` month card.
- No-pet state shows a large green card with rounded decorative background, pet icon, and primary "立即添加" CTA.
- No-plan state shows a gradient/soft card "开始智能饮食规划" with primary "开启规划".
- With an active plan, Home shows nutrition progress, meal list, and unlocked weight/action cards.

Interactions:
- Tapping selected pet avatar/name:
  - If unauthenticated, opens auth drawer targeting `/profile`.
  - If authenticated with no current pet, opens pet selector flow.
  - If authenticated with pets, opens `PetSelectorMenu`.
- Pet selection calls `setCurrentPet(pet.id)` and closes the selector.
- Tapping "日历" toggles between compact week strip and expanded month calendar with an animated chevron.
- Tapping a compact day or month day selects that date. Today resets selected date to null and uses today's meal state.
- "今" in expanded calendar returns to current month, clears selected date and date meal summary.
- "开启规划" requires auth and routes to `/plan/create`.
- Weight trend card routes to `/pet/:id/weight` when there is a current pet; otherwise prompts auth/pet selection.
- Record weight opens `WeightRecordSheet`.
- Meal card tap opens `PlanDetails` overlay if `_raw` meal data exists.
- Meal completion toggles optimistically; future selected dates are read-only.

States:
- No pet, no plan, plan active, selected-date meals, future read-only meals, meal loading skeletons, meal error alert, empty meal copy.
- Weight card text changes based on latest/current weight and days since last record.

### Calendar `/calendar`

Source: `apps/web/src/pages/CalendarPage.jsx`, `apps/web/src/components/TodoForm.jsx`.

Layout:
- Sticky `PageHeader` title "饮食日历"; subtitle is either count of pets with plans or "点击日期管理待办"; back routes home.
- Main content uses a rounded `react-calendar` month card with meal/todo dot markers and a legend.
- First-load shows a shimmer overlay over the calendar card; later month changes update silently.
- Selected-date panel contains a date heading, optional "仅查看" chip for future dates, diet-plan card grouped by pet, and todo card.
- Pet diet-plan groups are collapsible rows with avatar, completion count, animated chevron, progress bar, completion percent, and "查看详情/查看计划" link to `/dashboard/daily?date=YYYY-MM-DD`.

Interactions:
- Month arrows update active month and refetch monthly calendar/todos.
- Day click selects that day.
- "今" returns to today and current month.
- Todo `+` opens `TodoForm`; editing a todo opens the same sheet with values prefilled.
- Todo checkbox toggles complete/uncomplete via API and updates local `todosByDate`.
- Todo delete calls API and shows success/error toast.
- Todo export calls native calendar export if available; web fallback downloads `.ics`; batch export handles all selected-day todos.
- Batch export with no todos shows info toast.

Todo sheet:
- Bottom drawer height `min(90dvh,760px)`, drag handle, scrollable body.
- Fields: title, notes, associated pet radio chips, date picker, all-day switch, optional animated time field, priority radio group, category icon radio grid.
- Validation: missing title/date displays inline error.
- Submit creates or updates todo, closes sheet, and shows toast.
- Android back closes sheet unless submitting.

### Recipes `/recipes`

Source: `apps/web/src/pages/RecipesPage.jsx`, `apps/web/src/components/IngredientFormSheet.jsx`.

Layout:
- `PageHeader` title slot contains round restaurant icon, "食谱与食材", subtitle "管理饮食计划与食材库".
- Header bottom slot is a pill segmented control with two equal buttons: `食谱` and `食材库`.
- Plans tab groups saved plans by pet. Each pet group header is collapsible with avatar, count, and animated chevron.
- Plan cards are rounded white/dark cards with pet icon, plan metadata, active badge, 4-week marker, applied date marker, and Apply/View/Delete buttons.
- Ingredient tab has a sticky filter block below the header: search field with clear button, scope segmented control, horizontal category chips.
- Ingredient list shows count, add custom action, skeletons, empty/no-search states, ingredient cards, and load-more button.

Interactions:
- Switching tabs changes local `activeTab`; tabs stay inside page header.
- Plan Apply is disabled while applying and shows spinner text. Success toast includes pet name and days created.
- Plan View navigates to `/plan/summary` with `location.state.planId`.
- Plan Delete opens destructive confirm dialog; confirm optimistically removes plan, rolls back on failure.
- Ingredient search, scope, and category filters update the `useIngredients` controller.
- "新增自定义" opens `IngredientFormSheet`; ingredient card actions can edit/delete.
- Ingredient delete opens confirm dialog.

Ingredient sheet:
- Bottom drawer height `min(92vh,820px)`, drag handle, scrollable content, sticky two-button footer.
- Header title is add/edit text with subtitle "所有营养数值按每 100 g 可食部分填写".
- Sections: icon picker, basic information, macro nutrition, collapsible mineral, vitamin, fatty acid, and other nutrient groups.
- Category/subcategory selects preserve stale values with "(已不可用)" labels and validation.
- Validation toasts and inline errors cover missing name/category/subcategory, stale categories, missing child categories, and invalid numeric nutrient fields.
- Success toasts "食材已创建/食材已更新"; sheet closes on success.

### Create Plan `/plan/create`

Source: `apps/web/src/pages/CreatePlan.jsx`.

Layout:
- Sticky `PageHeader` title "智能饮食规划", back button, right help icon.
- Main content has numbered steps:
  - Step 1: horizontal pet cards with loading skeleton, no-pet card, selected-card scale/border, and add-pet dashed card.
  - Step 2: rounded `3xl` requirements card with textarea and recommended tag chips.
- Bottom action area contains a two-option mode segmented control (`预览`, `详细`) and a full-width primary CTA.

Interactions:
- Unauthenticated generate prompts auth targeting `/plan/create`.
- Add pet requires auth and routes `/onboarding/step1`.
- Pet card click selects pet.
- Recommended tag chips toggle selected state, show check icon, scale/ring when active.
- Generate merges free-text requirement and selected tags.
- Detailed mode hydrates detailed pet payload through `petsApi.getPet`, writes `sessionStorage.pending_agui_plan_payload`, removes legacy requirements, then routes `/planning/detailed`.
- Preview mode writes `sessionStorage.pending_special_requirements` and routes `/planning`.
- CTA disabled while no pet or detailed mode is preparing.
- Preparation errors render inline above the bottom CTA.

### Plan Summary `/plan/summary`

Source: `apps/web/src/pages/PlanSummary.jsx`, `apps/web/src/pages/PlanDetails.jsx`.

Layout:
- Header title "专属计划", subtitle "为 [pet] 定制", back to home.
- Route loading state has header and centered spinner/card.
- Empty state has header, icon, "暂无计划结果", and CTA back to create.
- Main summary uses week tabs/cards, nutrition/progress sections, expandable principles and suggestions, meal timeline/list, and sticky/final action area.
- Meal detail overlay is centered modal-like sheet with black translucent backdrop, blurred background, rounded `3xl` surface, gradient header, close button, scrollable body, ingredient icons, macro cards, and micronutrient chips.

Interactions:
- If `sessionStorage.pending_save` exists after AG-UI completion, it auto-confirms the plan once, sets active plan, and shows success/info toast.
- Route plan id is loaded through API and transformed before rendering.
- Week tab click sets active week.
- Principles and suggestions sections expand/collapse with animated chevron.
- Meal row click opens `PlanDetails`.
- Save/apply CTA calls `plansApi.confirmPlan`, sets active plan and active plan data; on confirm failure it still locally applies and shows info toast.
- Retry/create resets generation and routes `/plan/create`.
- Overlay closes on backdrop click or close button.

### Profile `/profile`

Source: `apps/web/src/pages/Profile.jsx`.

Layout:
- Uses `PageHeader` mostly for safe-area spacing.
- User card, settings rows, pet list cards, empty pets state, logout button.
- Theme row shows dynamic icon reflecting dark/light state.

Interactions:
- Theme toggle toggles `.dark` class and swaps icon.
- Edit profile routes `/profile/edit`.
- Add pet routes onboarding.
- Pet card edit routes `/pet/edit/:id`; weight action routes `/pet/:id/weight`; delete opens confirm dialog.
- Delete confirm calls `deletePet`, closes modal, clears selected pet state.
- Logout opens confirm dialog; confirm calls logout and routes `/login`.

### Login And Auth Entry

Sources: `apps/web/src/pages/Login.jsx`, `apps/web/src/components/auth/AuthDrawer.jsx`, `AuthPanel.jsx`, `RestrictedPreview.jsx`.

Layout:
- `/login` renders full-page auth panel for public login.
- Restricted preview pages render contextual preview content and auto-open auth drawer depending on route.
- Auth drawer is a near-fullscreen bottom drawer with height `min(96dvh,820px)`, background matching app background, close icon, drag bar, and an embedded `AuthPanel`.

Interactions:
- Auth panel supports login/register/reset-password modes, password visibility toggle, verification code sending, reset code sending, and success toasts.
- Auth drawer close is disabled while submitting.
- Keyboard focus scrolls the focused input into view.
- Successful auth invokes target navigation and closes the drawer.

### Onboarding `/onboarding/step1..3`

Sources: `OnboardingLayout.jsx`, `OnboardingName.jsx`, `OnboardingBasic.jsx`, `OnboardingHealth.jsx`.

Layout:
- Full-screen onboarding shell with safe-area header, step indicator, scrollable content, and fixed safe-area footer CTA.
- Step 1 collects photo/name.
- Step 2 collects species, gender, breed, age, and weight with wheel/scale controls.
- Step 3 collects allergens and health issues with removable chips, inline tag input, and enhanced tag select.

Interactions:
- Step 1 stores referrer and draft photo/name in `sessionStorage`, opens native/web photo picker, and routes step2 when name is present.
- Step 2 stores species/breed/age/months/weight/gender in `sessionStorage` and routes step3.
- Step 3 reads all draft keys, creates pet, optionally uploads avatar, clears draft keys, then routes back to referrer.
- Missing draft data or create/upload failures use alert/error behavior.

### Profile Edit `/profile/edit`

Source: `apps/web/src/pages/ProfileEdit.jsx`.

Layout and interactions:
- Full-screen form with centered title header, avatar picker, display name, email disabled field, phone/profile fields, inline error, fixed-looking primary save button.
- Avatar picker uses native/web photo selection.
- Save first updates profile, then uploads avatar if a new file exists.
- Success routes `/profile`; failure shows inline error.

### Pet Edit `/pet/edit/:id`

Source: `apps/web/src/pages/PetEdit.jsx`.

Layout and interactions:
- Full-screen form with delete button in header, avatar picker, fields for name/type/gender/breed/age/weight, allergens and health issue tag inputs, health/special requirement textareas, fixed primary save.
- Missing pet redirects `/profile`.
- Save validates name, updates pet, uploads avatar if present, then routes `/profile`.
- Delete button opens destructive confirm; confirm deletes pet and routes `/profile`.

### Weight Trend `/pet/:id/weight`

Source: `apps/web/src/pages/WeightTrend.jsx`.

Layout:
- Header with pet name and latest weight summary.
- Range selector buttons for history days.
- Chart card uses Recharts `LineChart` with tooltip.
- List/history section shows records, each with delete action.
- Floating or bottom CTA opens weight record sheet.

Interactions:
- Range buttons set `days` and refetch through `useWeights`.
- Record button opens `WeightRecordSheet`.
- Save delegates to `useWeights.record`.
- Delete opens confirm dialog; confirm calls `deleteRecord`.
- Missing pet state routes/profile fallback.

### Daily Dashboard `/dashboard/daily`

Source: `apps/web/src/pages/DashboardDaily.jsx`.

Layout and interactions:
- If query `date=YYYY-MM-DD` is present, page uses that date and back target `/calendar`; otherwise today and back target `/`.
- Header and date/week strip summarize selected day.
- Meal list supports meal detail overlay and completion toggle unless future.
- Weight card shows latest/mini trend and opens `WeightRecordSheet`.
- Save weight records through API, updates latest/history, and shows success/error toasts.

### Legacy Planning `/planning`

Source: `apps/web/src/pages/Loading.jsx`, `PlanGenerationProvider`.

Layout and interactions:
- Protected full-screen route with header "生成计划中".
- On mount reads and clears `sessionStorage.pending_special_requirements`, starts generation, shows progress card, event feed, week status grid, and follow-up navigation actions.
- Back while generating opens confirm dialog; confirm resets generation and navigates back.
- Completion sets current pet as having a plan and routes `/plan/summary`.
- Bottom quick links route home/calendar/recipes/profile.

### Detailed AG-UI Planning `/planning/detailed`

Source: `apps/web/src/pages/AGUIPlanRun.jsx`.

Layout and interactions:
- Protected full-screen route and WebView-island candidate.
- Reads `sessionStorage.pending_agui_plan_payload`; missing or invalid payload redirects `/plan/create`.
- Starts AG-UI run through contextual agent and `useAGUIPlanRunner`.
- Enables Capacitor background mode during active run.
- Shows timeline/progress widgets, stale stream warning, retry/stop controls, and cancel confirm.
- Back/cancel while running opens confirm; confirm cancels, clears pending payload, posts Flutter bridge event, and routes `/plan/create`.
- Completion posts result to `PlanGenerationProvider` and Flutter bridge, sets pending save, and keeps result available for summary.

## Component-Level Implications For Flutter

- Bottom sheets should be real modal sheets with drag/backdrop/back/keyboard behavior. A static bottom-aligned container is not parity.
- Auth drawer can use Flutter `showModalBottomSheet`, but should only disable drag while submitting; otherwise swipe/backdrop/back should match Web.
- Todo and ingredient sheets require their full form semantics, not only a small subset of fields.
- Plan meal detail is a modal overlay/card on Web, not a bare list. Flutter may use a bottom sheet, but must preserve header, close behavior, ingredient detail, nutrition cards, and scroll bounds.
- Calendar and weight trend are complex widgets and should use existing Flutter calendar/chart libraries instead of hand-rolled approximations unless a custom implementation is explicitly tested.
- All user-facing copy in parity pages should match the existing Chinese Web UI unless a separate localization/product-copy decision changes it.
