# Component and Design Token Inventory for Flutter Migration

Date: 2026-06-18
Scope: `apps/web/src/components`, `apps/web/src/components/ui`, `apps/web/src/index.css`, shared visual/runtime conventions.

## Design System Summary

NutriPaw is a mobile-first, rounded, soft-shadow UI tuned for a Capacitor WebView. Flutter should not copy Tailwind classes literally; it should preserve the product-level token semantics and interaction rules.

### Core Product Tokens

| Token role | Web source | Value | Flutter `mobile_design_system` target |
| --- | --- | --- | --- |
| Primary brand | `--color-primary` | `#A3D9A5` | `AppColors.primary` |
| Secondary highlight | `--color-secondary` | `#FFE898` | `AppColors.secondary` |
| Accent blue | `--color-accent-blue` | `#B2EBF2` | `AppColors.accentBlue` |
| Week 1 | `--color-week-1` | `#C9D6C9` | `AppColors.week1` |
| Week 2 | `--color-week-2` | `#E8DDC8` | `AppColors.week2` |
| Week 3 | `--color-week-3` | `#D9B8A8` | `AppColors.week3` |
| Week 4 | `--color-week-4` | `#B8C4CF` | `AppColors.week4` |
| Subagent soft | `--color-subagent-soft` | `#D5C5B8` | AG-UI island/native AG-UI token only |
| Background light | `--color-background-light` | `#FAFAF9` | `AppColors.backgroundLight` |
| Background dark | `--color-background-dark` | `#1C1C1E` | `AppColors.backgroundDark` |
| Surface light | `--color-surface-light` | `#FFFFFF` | `AppColors.surfaceLight` |
| Surface dark | `--color-surface-dark` | `#2C2C2E` | `AppColors.surfaceDark` |
| Text main light | `--color-text-main-light` | `#2D3748` | `AppColors.textMainLight` |
| Text main dark | `--color-text-main-dark` | `#F7FAFC` | `AppColors.textMainDark` |
| Text muted light | `--color-text-muted-light` | `#718096` | `AppColors.textMutedLight` |
| Text muted dark | `--color-text-muted-dark` | `#A0AEC0` | `AppColors.textMutedDark` |

### Semantic Primitive Tokens

The web app also defines shadcn/Base UI-compatible CSS variables:

- Light: `background`, `foreground`, `card`, `popover`, `primary`, `secondary`, `muted`, `accent`, `destructive`, `border`, `input`, `ring`, `chart-1..5`, `sidebar-*`.
- Dark: same token names with dark values.
- Status aliases: `info`, `success`, `warning`, `destructive` and `*-foreground`.
- Important naming rule: shadcn primary/secondary are exposed in Tailwind as `sh-primary` / `sh-secondary` to avoid overriding product `primary` / `secondary`.

Flutter should mirror the separation:

- Product tokens for NutriPaw surfaces, cards, actions, and branding.
- Primitive/semantic tokens for reusable controls, borders, focus rings, destructive states, and status chips.

### Typography

| Role | Web source | Rule |
| --- | --- | --- |
| Display/default body | `--font-display` | `"Plus Jakarta Sans", sans-serif` |
| Sans/system and heading alias | `--font-sans` | `"Geist Variable", sans-serif` |
| Material icon font | `.material-icons-round`, `.material-symbols-outlined` alias | Current icon names map to Material Icons Round |

Flutter target:

- Bundle/use Plus Jakarta Sans for app chrome and major text.
- Use Geist only if parity with current system text is required; otherwise define a single app font and map display/body weights consistently.
- Replace string-based Material icon spans with `Icons`/Material Symbols or a generated icon enum.
- Keep letter spacing at default except small uppercase labels already using explicit tracking.

### Radius

| Web token/class pattern | Value | Usage |
| --- | --- | --- |
| shadcn `--radius` | `0.625rem` | Base primitive radius; produces md/lg aliases |
| `--radius-xl` | `1.5rem` | Common cards, large controls |
| `--radius-2xl` | `2rem` | Larger surfaces |
| `--radius-3xl` | `2rem` | Alias used by Tailwind classes |
| `.rounded` compat | `1rem` | Bare rounded chip compatibility |
| Full/pill/circle | `999px` equivalent | Avatars, nav FAB, chips |

Flutter target:

- `r8`, `r12`, `r16`, `r20`, `r24`, `r32`, `pill`.
- Use `r16` for small cards/sheets, `r20/r24` for page cards, `pill` for chips/FAB/avatars.
- Do not nest cards inside cards unless the inner element is a repeated item, modal, or true tool surface.

### Shadows

| Token | Web value | Flutter target |
| --- | --- | --- |
| `shadow-soft` | `0 4px 20px -2px rgb(0 0 0 / 0.05)` | Low elevation page cards |
| `shadow-glow` | `0 0 15px rgb(163 217 165 / 0.4)` | Primary FAB/CTA glow |
| `shadow-medium` | `0 8px 24px -4px rgb(0 0 0 / 0.1)` | Hover/elevated card state |

Flutter target:

- Use subtle `BoxShadow` only; avoid heavy Material elevation defaults that darken surfaces too much.
- Primary glow should be reserved for main CTA/FAB and current-day/current-selection affordances.

### Safe Area and Layout

Web tokens/utilities:

- `--spacing-safe-top/bottom/left/right` map to `env(safe-area-inset-*)`.
- Utilities: `safe-area-top`, `safe-area-bottom`, `safe-area-x`, `pt-safe`, `pb-safe`, `px-safe`.
- `PageHeader` uses `paddingTop: calc(env(safe-area-inset-top, 0px) + 12px)`.
- `BottomNav` uses fixed bottom, safe bottom padding, rounded top, and hides under keyboard.
- `body` has `min-height: max(884px, 100dvh)` and hidden scrollbars.

Flutter target:

- Wrap full-screen pages with `SafeArea` or explicit `MediaQuery.padding`.
- Bottom navigation must account for `viewPadding.bottom` and keyboard `viewInsets.bottom`.
- Floating CTAs use `max(24px, bottomInset + 16px)` equivalent.
- Screens should remain mobile-first with max content width only where needed for WebView island parity.

### Motion and Animation

Web animation tokens:

- `pulse-slow`, `spin-slow`, `shimmer`, `bounce-gentle`, `float`, `dot-blink`, `paw-step`.
- Toast animations: success scale pulse, error horizontal shake.
- AG-UI-specific: `agui-breathe`, `agui-soft-pulse`, `agui-line-flow`.
- `prefers-reduced-motion` disables AG-UI animations.
- Route/page motion uses `framer-motion` helpers from `utils/animations.js`.

Flutter target:

- Provide app animation durations: 100ms press, 150-200ms controls, 250-350ms sheets/cards, 500ms progress.
- Honor reduced-motion accessibility by reducing nonessential animation durations.
- Keep shimmer as a skeleton utility.
- Do not port decorative floating bubbles/orbs into the Flutter design system unless used by a specific screen state; ordinary app screens should stay functional and calm.

### Dark Mode

Current dark mode is class-based `.dark`, not OS-only, with some `prefers-color-scheme` fallback for `react-calendar`.

Rules for Flutter:

- Theme mode is user-toggleable from profile and should persist.
- Keep paired light/dark tokens for backgrounds, surfaces, text, borders, and status chips.
- AG-UI island has separate `data-agui-run` scoped tokens; do not mix those into the app-level design system except where native AG-UI widgets are later built.

## Shared Feature Components

| Component | Current role | Main dependencies | Flutter target |
| --- | --- | --- | --- |
| `AppIcon` | App logo/icon image from `assets/temp_icon.png` | Static asset | `AppLogo` widget using packaged asset |
| `AuthDrawer` / `AuthPanel` | Sign-in/register/reset-password entry surfaces reused from preview guards and login | `useUser`, mock-mode controls, auth entry state | Native auth sheet/page or WebView bridge during auth migration |
| `PetIcon` | Lightweight pet-species icon helper | Material icon names/classes | Native pet icon mapper or generated icon enum |
| `SecureImage` | Authenticated/fallback image rendering | API/client token behavior | `SecureCachedImage` with auth headers and placeholders |
| `PageHeader` | Sticky safe-area top app bar with slots | CSS safe area, optional back/title/right/bottom | `NutriHeader` sliver/fixed widget |
| `BottomNav` | Fixed 5-item tab nav with central plan FAB and keyboard hiding | router, `usePlanGeneration`, auth prompt, Capacitor Keyboard | `NutriBottomNav` shell widget |
| `OnboardingLayout` | 3-step onboarding shell | `StepIndicator`, safe-area footer | Native onboarding scaffold |
| `StepIndicator` | Step progress dots/bars | Styling only | Native step indicator |
| `PetCard` | Profile pet list item/actions | `SecureImage`, edit/delete routes | Native pet card |
| `PetSelectorMenu` | Home pet selection overlay/menu | `usePets` consumers | Native bottom sheet or menu |
| `MealCard` | Meal row/card with complete toggle and expand/detail action | meal type icon utilities | Native meal card |
| `PlanDetails` page component | Meal detail modal with ingredient icons and nutrition bars | `ingredientsApi.resolveIcons`, `extractMicronutrients` | Native modal sheet/dialog |
| `TodoItem` / `TodoForm` | Calendar todo list rows and create/edit sheet | todos payload, export callbacks | Native todo card and form sheet |
| `WeightRecordSheet` | Weight entry sheet | `WeightScale` or number input, `useWeights` submit | Native bottom sheet |
| `IngredientCard` | Ingredient library item with nutrition chips | `IngredientIcon` | Native ingredient card |
| `IngredientFormSheet` | Ingredient create/edit form | form fields, category data | Native sheet |
| `IngredientIcon` | Icon/image fallback for ingredients | icon key/image URL/name fallback | Native ingredient icon mapper |
| `EnhancedTagSelect` | Animated selectable tag group | `framer-motion` | Native chip multi-select |
| `FormField` | Older form input wrapper with validation | `Field`, `Input`, motion | Prefer newer native form field set |
| `DropdownMenu` | Generic dropdown menu | Local state | Native popup menu/select |
| `ErrorAlert` | Animated inline error alert | `framer-motion` | Native inline alert |
| `NumberPicker`, `WheelPicker`, `WeightScale` | Mobile numeric pickers/scale controls | Scroll math and snapping | Native wheel picker/scale component |
| `ScrollToTop` | Route-change scroll reset helper | React Router location changes, browser window scroll | Router observer/scroll controller reset where native pages need it |

## UI Primitives

Current UI primitives are in `apps/web/src/components/ui`.

| Primitive | Web implementation | Flutter equivalent |
| --- | --- | --- |
| `button.jsx` | Base UI `Button`, class-variance-authority variants, `render` composition | `NutriButton` variants: primary, secondary, ghost, destructive, icon |
| `button-group.jsx` | Grouped segmented controls | `SegmentedButton`/custom segmented control |
| `badge.jsx` | Status/label chips | `NutriBadge` |
| `alert-dialog.jsx`, `ConfirmDialog.jsx` | Confirmation/destructive dialogs | `showDialog` with `NutriConfirmDialog` |
| `collapsible.jsx` | Expand/collapse content primitive | `ExpansionTile` or custom animated disclosure |
| `dialog.jsx` | Base UI dialog | Generic dialog/sheet primitive |
| `drawer.jsx` | Base UI drawer/checkbox/radio composition | Bottom sheet and side sheet primitives |
| `field.jsx`, `form-fields.jsx`, `input.jsx`, `textarea.jsx`, `otp-field.jsx` | Field labels, errors, text inputs, inline tags | `NutriTextField`, `NutriTextarea`, `InlineTagInput`, OTP field if auth keeps code entry |
| `select.jsx`, `menu.jsx`, `popover.jsx`, `tooltip.jsx` | Base UI popovers/menus/selects | Popup menu, dropdown, tooltip |
| `calendar.jsx`, `date-picker.jsx` | shadcn DayPicker date picker | Flutter date picker; `table_calendar` for calendar pages |
| `scroll-area.jsx` | Base UI scroll area | Native scroll views |
| `separator.jsx` | Hairline separator | Divider primitive |
| `Skeleton.jsx`, `spinner.jsx` | Shimmer skeletons and icon spinner | Skeleton shimmer and spinner widgets |
| `toast.jsx` | Anchored and global toast providers with success/error/info/loading variants | Toast/snackbar service with anchored top and bottom options |
| `fanned-card-stack.jsx` | GSAP draggable stacked cards | Defer unless a native AG-UI/detail stack requires it |
| `WeightScale.jsx`, `WheelPicker.jsx` | Custom scroll pickers | Native picker widgets |

## AG-UI Component Island

AG-UI components live under `components/agui-plan` and `components/ai-elements`.

Route/runtime files:

- `AGUIPlanRun.jsx`
- `useAGUIPlanRunner.js`
- `utils/aguiPlanEvents.js`
- `utils/eventPresentation.js`
- `components/agui-plan/*`
- `components/agui-plan/EventStream/widgetRegistry.js`
- `components/ai-elements/*`

Classification:

- WebView-first, not native-first.
- Reason: these components depend on CopilotKit v2 runtime, AG-UI event objects, streaming text/reasoning/tool events, fanout detail stacks, widget registry, and CSS scoped by `[data-agui-run]`.
- Flutter should treat this as an embedded island with a typed bridge until a separate native AG-UI renderer task is planned.

Design constraints for the island:

- Keep `[data-agui-run]` scoped tokens isolated.
- Native shell should pass theme and safe-area information, not rewrite AG-UI CSS.
- Bridge must surface completion, cancel, retry/error, and navigation events to Flutter.

## Native Polish and Browser Behavior to Preserve

From `index.css`:

- Disable long-press callout and tap highlight globally in WebView.
- Allow text selection only in inputs/textareas/contenteditable.
- Use momentum scrolling and `overscroll-behavior: contain`.
- Force input font size to 16px to avoid mobile browser zoom.
- Hide scrollbars throughout the Web UI.

Flutter target:

- These become native defaults or gesture rules rather than global CSS.
- Keep touch targets at least 44-48px.
- Avoid hover-only affordances; current hover styles are nice-to-have desktop behavior.
- Inputs must remain keyboard-safe and should not be occluded by bottom nav or fixed action bars.

## Page-Level Component Reuse Priority

Build these Flutter components first because they unblock many pages:

1. `NutriScaffold`: background, safe areas, scroll body, optional bottom nav/FAB.
2. `NutriHeader`: equivalent to `PageHeader`.
3. `NutriBottomNav`: equivalent to `BottomNav` and plan-generation-aware FAB.
4. `NutriButton`, `NutriIconButton`, `NutriSegmentedControl`.
5. `NutriCard`, `MetricCard`, `ProgressRing`, macro progress bars.
6. `NutriTextField`, `NutriTextarea`, `InlineTagInput`, validation/error text.
7. `NutriSheet`, `NutriConfirmDialog`, `ToastService`.
8. `Skeleton`, `AvatarRowSkeleton`, `LoadingSpinner`.
9. Domain widgets: `PetAvatar`, `PetCard`, `MealCard`, `IngredientIcon`, `IngredientCard`, `WeightRecordSheet`, `PlanMealDetailSheet`.

## Flutter Design Rules

- Use `backgroundLight/backgroundDark` for page backgrounds and `surfaceLight/surfaceDark` for cards/sheets.
- Use primary green for main positive actions, selected tabs, progress, current-day markers, and active nav.
- Use secondary yellow for highlight/plan-generation accents and warning-adjacent warmth, but keep destructive actions red.
- Keep cards softly rounded (`r16-r24`) with low shadows; use full-width sections rather than nested floating cards.
- Use pill chips for filters/tags and round icon buttons for compact actions.
- Preserve compact mobile density: no marketing hero layout in the app shell.
- Bottom nav and fixed action areas must reserve safe-area bottom padding and hide or resize around the keyboard.
- Prefer native controls for pickers, sheets, dialogs, calendar, image picking, charts, and notifications.
- Keep AG-UI detailed generation as a WebView island until a native AG-UI renderer is explicitly designed.

## External Candidate Notes

Current pub.dev checks on 2026-06-18:

- `go_router` 17.3.0: route shell and auth redirects.
- `flutter_riverpod` 3.3.2: async controller/state ownership.
- `dio` 5.9.2: HTTP client with interceptors, cancellation, FormData, and upload/download support.
- `table_calendar` 3.2.0: calendar page with custom builders/events/locales.
- `fl_chart` 1.2.0: weight line chart and future macro charts.
- `cached_network_image` 3.4.1: cached secure image candidate after auth header design.
- `image_picker` 1.2.2: avatar and pet photo selection.
- `add_2_calendar` 3.1.1: manual calendar event creation.
- `flutter_local_notifications` 22.0.1: generation completion notifications.
- `webview_flutter` 4.14.0: AG-UI island baseline.
- `flutter_inappwebview` 6.1.5: alternative only if bridge/cookie/intercept needs exceed `webview_flutter`.
- `shared_preferences` 2.5.5: non-secret local preferences.
