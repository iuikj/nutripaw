# Page Inventory for Flutter Migration

Date: 2026-06-18
Scope: `apps/web/src/App.jsx`, `apps/web/src/pages`, route-level provider/API/native dependencies.

## Route Shell

The React app is a provider-wrapped mobile WebView-style SPA:

- Root providers, outer to inner: `UserProvider`, `PetProvider`, `MealProvider`, `PlanGenerationProvider`, `ToastProvider`, `AnchoredToastProvider`, `AuthEntryProvider`, `ErrorBoundary`.
- Main tab shell: `Layout` renders route content plus `BottomNav` for `/`, `/calendar`, `/recipes`, `/plan/create`, `/plan/summary`, `/profile`.
- Auth guards:
  - `ProtectedRoute`: requires auth, otherwise renders `RestrictedPreview` with an auth drawer prompt.
  - `PreviewableRoute`: allows unauthenticated preview shell for tab routes and auto-prompts outside `/`.
  - `PublicRoute`: redirects authenticated users away from `/login`.
- Navigation side effects:
  - Android hardware back is centralized in `useBackButton`.
  - Local notification taps can deep-link by `notification.notification.extra.route`.
  - Lazy route fallback is a centered spinner; initial auth load uses the full `SplashScreen`.

Native Flutter equivalent:

- Use `go_router` with a shell route for bottom tabs and redirect logic backed by auth state. Pub.dev describes `go_router` as a declarative URL router with redirects, deep links, nested routes, and `ShellRoute`, which matches the current React Router shell/guard shape.
- Use a top-level app state scope for auth, pet, meal, plan generation, auth drawer, and toast services.
- Preserve the current route groups: tab routes have persistent bottom nav; onboarding/edit/detail/generation routes are full-screen pushed pages.

## Page Matrix

| Route | Source | Guard | State and API dependencies | Entry and exit points | Loading/error/empty states | Native dependencies | Migration classification |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `/` | `HomePage.jsx` | Public route in tab shell, but many actions call `requireAuth` | `usePets`, `useMeals`, `useWeights`, `usePlanGeneration`, `useUser`, `useAuthEntry`; `calendarApi.getMonthlyCalendar`, `mealsApi.getMealsByDate`; `MealProvider.toggleMealComplete` | Opens pet menu, plan create, weight sheet, weight trend, meal detail modal | Petless onboarding card, no-plan CTA, meal skeletons, meal error alert, empty meal copy | None direct; depends on image rendering and safe-area bottom nav | Flutter-native first |
| `/calendar` | `CalendarPage.jsx` | `PreviewableRoute(calendar)` | `usePets`; `calendarApi.getMonthlyCalendar`; `todosApi.getTodos/create/update/delete/complete/uncomplete`; local `todosByDate` state | From bottom nav; opens daily dashboard, todo form sheet, calendar export; back to `/` | First-load shimmer overlay, empty todo text, silent calendar/todo fetch failures with toast on mutations | Calendar write/share via `calendarExport`; native path uses Capacitor Calendar and Web path downloads `.ics` | Flutter-native page, native calendar bridge required |
| `/recipes` | `RecipesPage.jsx` | `PreviewableRoute(recipes)` | `usePets`, `useIngredients`; `plansApi.getPlans/applyPlan/deletePlan`; ingredients CRUD/filter/page state | From bottom nav; view plan summary with `location.state.planId`; create plan; ingredient sheet | Plan and ingredient skeletons, empty saved plan, empty/no-search ingredient state, mutation toasts | None direct | Flutter-native first |
| `/plan/create` | `CreatePlan.jsx` | `PreviewableRoute(plan)` | `usePets`, `useUser`, `useAuthEntry`; `petsApi.getPet` for detailed AG-UI payload hydration; mock pet fallback | From bottom nav/home; exits to `/planning/detailed` or `/planning`; stores `pending_agui_plan_payload` or `pending_special_requirements` in `sessionStorage` | Pet list skeleton, no pet empty state, detailed-mode preparation error | None direct, but writes handoff state for generation | Flutter-native first, with WebView handoff for detailed mode |
| `/plan/summary` | `PlanSummary.jsx` | `PreviewableRoute(summary)` | `usePlanGeneration`, `usePets`; `plansApi.getPlan/confirmPlan`; `transformPetDietPlan`; pending-save storage | From generation complete, recipes view, bottom FAB; exits to plan create, home, meal detail | Route plan skeleton, no-result empty state, local fallback when confirm fails | None direct | Flutter-native first |
| `/profile` | `Profile.jsx` | `PreviewableRoute(profile)` | `usePets.deletePet`; `useUser.logout/user`; DOM `.dark` class toggle | From bottom nav; edit profile, onboarding, pet edit, logout | Profile skeleton, empty pets state, delete/logout confirm dialogs | None direct | Flutter-native first |
| `/login` | `Login.jsx` | `PublicRoute` | `AuthPanel`, mock mode controls, `setMockMode`, `isMockMode`, `isManualOverride` | Direct route; success navigates `/` | Mock-mode banner/control | None direct | Flutter-native first if auth pages are migrated; otherwise can remain WebView during auth bridge |
| `/onboarding/step1` | `OnboardingName.jsx` | `ProtectedRoute` | `usePhotoSelect`; `sessionStorage` keys for draft pet photo/name/referrer | From profile/home/create plan; exits to step2 or referrer | Next disabled until name | Camera/photo picker via `usePhotoSelect` | Flutter-native first, native image picker required |
| `/onboarding/step2` | `OnboardingBasic.jsx` | `ProtectedRoute` | `sessionStorage` draft keys; `toMonths`; `WheelPicker`, `WeightScale` | Step1 -> step3; back to step1 | Next disabled until breed, age, weight | None direct | Flutter-native first |
| `/onboarding/step3` | `OnboardingHealth.jsx` | `ProtectedRoute` | `usePets.addPet/uploadPetAvatar`; `sessionStorage` draft read/clear; `EnhancedTagSelect`, `InlineTagInput` | Step2 -> referrer after create | `alert` on missing data, create failure, avatar upload failure | Avatar file upload if photo exists | Flutter-native first |
| `/planning` | `Loading.jsx` | `ProtectedRoute` | `usePlanGeneration.startGeneration/resetGeneration`; `usePets.currentPet/setPetHasPlan`; `sessionStorage.pending_special_requirements` | Preview generation from create plan; auto-navigates `/plan/summary` when complete | Progress cards, logs, week status grid, cancel confirm | PlanGenerationProvider uses background mode and notifications | Flutter-native for legacy preview flow after plan runner is ported |
| `/planning/detailed` | `AGUIPlanRun.jsx` | `ProtectedRoute` | `CopilotKitProvider`, `createContextualHttpAgent`, `useAGUIPlanRunner`, `usePets`, `usePlanGeneration.completeWithAguiResult`; `sessionStorage.pending_agui_plan_payload` | Detailed generation from create plan; back/cancel returns to create plan; completion stays on run page and hands result to context | Missing payload redirects, stale stream alert, startup error alert, empty timeline, retry/stop controls | Background mode; AG-UI `/langgraph` streaming; CopilotKit runtime | WebView-first island |
| `/agui-test` | `AGUITest.jsx` | `ProtectedRoute` | CopilotKit chat, contextual agent, `usePets`, `useUser`, query `?dev=1` | Developer/test page; link back to create plan | Agent ready/running status | AG-UI `/langgraph` direct chat | Deferred dev-only WebView island |
| `/profile/edit` | `ProfileEdit.jsx` | `ProtectedRoute` | `useUser.updateUser/updateAvatar`; `usePhotoSelect` | Profile -> save back to profile | Full-page spinner, inline error block | Camera/photo picker | Flutter-native first, native image picker required |
| `/pet/edit/:id` | `PetEdit.jsx` | `ProtectedRoute` | `usePets.getPetById/updatePet/deletePet/uploadPetAvatar`; `usePhotoSelect`; `fromMonths/toMonths` | Profile/PetCard -> profile; link to weight trend | Spinner while missing/loading, inline errors, delete confirm | Camera/photo picker | Flutter-native first |
| `/pet/:id/weight` | `WeightTrend.jsx` | `ProtectedRoute` | `usePets.getPetById`; `useWeights` -> `weightsApi.recordWeight/getWeightHistory/getLatestWeight/deleteWeightRecord`; Recharts | Home/PetEdit/Profile -> back; opens weight sheet | Missing pet state, chart/list skeletons, empty/one-record chart states | None direct | Flutter-native first; use Flutter chart package |
| `/dashboard/daily` | `DashboardDaily.jsx` | `ProtectedRoute` | `usePets`, `useMeals`, local dated meal/weight state; `mealsApi.getMealsByDate/completeMeal/uncompleteMeal`; `weightsApi.getWeightHistory/getLatestWeight/recordWeight`; `showToast` | Calendar day detail or home; back to `/calendar` if query date else `/`; opens weight sheet and meal detail | Meal skeletons, today error alert, empty meal state, toast on weight save errors | None direct | Flutter-native first |
| Redirects `/agui-plan`, `/agui-plan/run`, `/agui-plan/result` | `App.jsx` | None beyond target route | React Router `Navigate` | Legacy URLs redirect to create, detailed, summary | N/A | N/A | Keep as route aliases |
| `*` | `App.jsx` | None | `Navigate` | Unknown path -> `/` | N/A | N/A | Keep fallback |

## API and State Ownership

### Auth and User

- `UserProvider` owns `user`, `isLoading`, `isAuthenticated`, tokens, login/register/verification/password/profile/avatar actions.
- API: `authApi.login/register/sendCode/verifyRegister/refresh/getMe/changePassword/sendPasswordResetCode/resetPassword/updateProfile/uploadAvatar/getSubscription`.
- Storage: access/refresh tokens in `utils/storage.ts`; mock mode initialized before token check.
- Native mapping: secure token storage should replace local storage for tokens in Flutter. Non-secret preferences can use shared preferences.

### Pets and Active Plan

- `PetProvider` owns pet list, current selected pet, selected-pet persistence per user, active plan id/data maps, CRUD, avatar upload.
- API: `petsApi.getPets/createPet/getPet/updatePet/deletePet/uploadPetAvatar`.
- Storage: selected pet map, active plan map, active plan data map.
- Native mapping: Riverpod/ChangeNotifier-style controller should keep selected pet stable on list refresh and persist only ids and cached plan metadata.

### Meals

- `MealProvider` derives today's meals from current pet and `has_plan`.
- API: `mealsApi.getTodayMeals`, `completeMeal`, `uncompleteMeal`; page-specific date views call `getMealsByDate`.
- Behavior: optimistic meal completion with nutrition summary update and rollback on failure; refreshes summary after success.
- Native mapping: one meal repository plus a today-meals controller keyed by current pet.

### Plan Generation

- Legacy preview flow is in `PlanGenerationProvider`: streaming fetch to `/plans/stream`, task resume, polling fallback, background mode, local notifications, persisted pending task, transform to `PetDietPlan`.
- Detailed AG-UI flow is route-local in `AGUIPlanRun` plus `useAGUIPlanRunner`: contextual AG-UI agent, event normalization, timeline rendering, completed-detail handoff to `PlanGenerationProvider`.
- Native mapping: keep the legacy preview flow native later; keep detailed AG-UI as WebView-first because the event renderer, CopilotKit runtime, widget registry, and `/langgraph` AG-UI contract are already mature on web.

### Calendar and Todos

- `CalendarPage` merges monthly pet meal calendar (`calendarApi.getMonthlyCalendar`) with todos (`todosApi.getTodos`) into day markers.
- Todo CRUD is local optimistic-ish state update after API success.
- Native calendar export:
  - Web path generates `.ics`.
  - Native path writes to system calendar or opens calendar UI.
- Native mapping: use Flutter calendar UI for the page and platform calendar plugin only for export/write operations.

### Ingredients and Recipes

- `RecipesPage` plans tab uses `plansApi.getPlans/applyPlan/deletePlan` and groups by pet.
- Ingredients tab uses `useIngredients`: list, total, category aggregations, keyword/category/scope filters, pagination, create/update/delete.
- `PlanDetails` resolves ingredient icons at open time through `ingredientsApi.resolveIcons`.
- Native mapping: repository/query-controller pattern; keep icon fallback rules in shared model utilities.

### Weights

- `useWeights` owns latest/history/days/loading/error for a pet id; pages use it directly except `DashboardDaily`, which fetches a 30-day snapshot inline.
- API: `weightsApi.recordWeight/getWeightHistory/getLatestWeight/deleteWeightRecord`.
- Native mapping: a reusable controller keyed by pet id and range; chart view uses same data as dashboard cards.

## Native Capability Dependencies

| Capability | Current source | Current behavior | Flutter equivalent candidate |
| --- | --- | --- | --- |
| Hardware back | `useBackButton`, `useFanoutDetail`, `AuthEntryProvider` | Handles Android back for route stack, auth drawer, onboarding, profile/edit flows, and exit-app double press | `PopScope`, router observers, Android back dispatcher |
| Keyboard-aware bottom nav | `BottomNav` with `@capacitor/keyboard` | Hides bottom nav while native keyboard is visible | Flutter scaffold resize/keyboard insets; hide bottom nav on focused text input where needed |
| Camera/gallery | `usePhotoSelect` | Native Capacitor Camera prompt, Web file input fallback, returns data URL + File | `image_picker` plus image crop/compress policy if needed |
| System calendar | `calendarExport.js` | Auto-sync native todos to calendar; manual export; Web `.ics` download fallback | `add_2_calendar` for confirmation UI; evaluate direct-write plugin only if silent auto-sync remains required |
| Local notifications | `PlanGenerationProvider`, `App.jsx` notification listener | Request permission, schedule completion notification, deep-link on tap | `flutter_local_notifications`; route payload opens summary |
| Background generation | `PlanGenerationProvider`, `AGUIPlanRun` | Enables background mode while plan generation runs | Native background policy requires design; Android foreground-service style behavior may be needed |
| WebView island | planned for AG-UI | Keep detailed event/timeline UI in web until native event rendering is redesigned | `webview_flutter` for stable system WebView; `flutter_inappwebview` if richer JS bridge/cookie/intercept controls are required |
| Secure/cached images | `SecureImage` | Authenticated image rendering and fallback | `cached_network_image` plus auth headers/cache key strategy |

## Migration Classification

### Direct Flutter-Native Candidates

These pages are mostly CRUD, forms, charts, or list composition and should be migrated with native widgets first:

- `/`, `/calendar`, `/recipes`, `/plan/create`, `/plan/summary`, `/profile`, `/login`
- `/onboarding/step1`, `/onboarding/step2`, `/onboarding/step3`
- `/profile/edit`, `/pet/edit/:id`, `/pet/:id/weight`, `/dashboard/daily`
- `PlanDetails` modal/sheet

Implementation notes:

- Keep API envelope handling (`code === 0`) and user-facing fallback messages equivalent to web providers/hooks.
- Use the same domain repositories as native controllers rather than page-local raw HTTP calls.
- Build reusable native equivalents for `PageHeader`, `BottomNav`, cards, sheets, confirm dialogs, skeletons, toast, tag inputs, number pickers, and weight scale before porting all pages.

### WebView Island Candidates

These should remain web-backed initially:

- `/planning/detailed`: AG-UI detailed generation, timeline, fanout/detail widgets, CopilotKit runtime, contextual agent setup, custom event aggregation, stale-stream diagnostics.
- `/agui-test`: developer-only CopilotKit chat page.

Required bridge data:

- Flutter -> WebView: auth token/cookies, API base URLs, AG-UI base URL, current pet/user context, `pending_agui_plan_payload`, theme mode, safe-area values if the island is visually embedded.
- WebView -> Flutter: completion payload or plan id, cancel/back intent, link navigation intents, error state, notification/background-state requests if retained.
- WebView storage: detailed generation currently consumes `sessionStorage.pending_agui_plan_payload`; native bridge should inject this through JS or a route query/bootstrap payload, then let web clear it after accepted/cancelled.

### Deferred or High-Risk Pages/Areas

- Native rewrite of AG-UI event widgets and CopilotKit chat: defer until a native AG-UI client/event renderer exists.
- Background plan generation parity: direct migration is risky because Android foreground/background behavior, notification taps, and task resume semantics need native lifecycle testing.
- Silent system calendar auto-sync: keep manual add-to-calendar first unless direct calendar write permissions and calendar selection are validated on target Android devices.
- Advanced swipe/drag card stack behavior under `fanned-card-stack.jsx`: migrate only if a native UX needs the same interaction.

## Flutter Library Candidates

Verified against pub.dev on 2026-06-18:

- `go_router`: route graph, auth redirects, deep links, and tab shell routes. Current pub.dev page lists 17.3.0 and explicitly supports redirects, deep links, sub-routes, and `ShellRoute`.
- `flutter_riverpod`: async state controllers/repositories. Pub.dev lists 3.3.2 and highlights built-in loading/error handling and UI/logic separation.
- `dio`: API client, interceptors, token refresh, cancellation, multipart upload. Pub.dev lists 5.9.2 and describes interceptors, request cancellation, FormData, upload/download, and timeout support.
- `table_calendar`: calendar page/month/week UI. Pub.dev lists 3.2.0 and supports custom builders, locale, events, and month/week formats.
- `fl_chart`: weight trend chart. Pub.dev lists 1.2.0 and supports line/bar/pie/scatter/radar charts.
- `cached_network_image`: authenticated/cached image wrapper candidate once header injection/cache policy is designed.
- `image_picker`: onboarding/profile/pet avatar image source. Pub.dev lists 1.2.2 and is published by flutter.dev.
- `add_2_calendar`: manual system calendar confirmation flow. Pub.dev lists 3.1.1 and notes Android/iOS calendar event integration.
- `flutter_local_notifications`: generation completion notifications and route payloads. Pub.dev lists 22.0.1 and supports display/scheduling with platform customization.
- `webview_flutter`: first AG-UI island candidate. Pub.dev lists 4.14.0 and describes a system WebView widget.
- `flutter_inappwebview`: evaluate only if the AG-UI island requires richer JS bridge, request interception, or cookie control beyond `webview_flutter`.
- `shared_preferences`: non-secret preferences such as selected pet id and active plan metadata; do not use for auth secrets.

## Open Decisions for Later Tasks

- Whether Flutter auth uses bearer headers, cookie sync into WebView, or both.
- Whether selected pet/active plan caches are purely local preference data or mirrored from backend after login.
- Whether the detailed AG-UI WebView island owns its own route chrome or is embedded inside a Flutter shell.
- Whether calendar auto-sync remains a product requirement or becomes a manual export/add action on native.
