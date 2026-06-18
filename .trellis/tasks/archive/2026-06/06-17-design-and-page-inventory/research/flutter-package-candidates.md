# Flutter Package Candidate Research

Date: 2026-06-18
Task: 06-17-design-and-page-inventory

## Sources Consulted

- pub.dev `go_router`
- pub.dev `flutter_riverpod`
- pub.dev `dio`
- pub.dev `table_calendar`
- pub.dev `fl_chart`
- pub.dev `cached_network_image`
- pub.dev `image_picker`
- pub.dev `add_2_calendar`
- pub.dev `flutter_local_notifications`
- pub.dev `webview_flutter`
- pub.dev `flutter_inappwebview`
- pub.dev `shared_preferences`

Latest versions observed from the pub.dev package API on 2026-06-18:

| Package | Latest |
| --- | --- |
| `go_router` | 17.3.0 |
| `flutter_riverpod` | 3.3.2 |
| `dio` | 5.9.2 |
| `table_calendar` | 3.2.0 |
| `fl_chart` | 1.2.0 |
| `cached_network_image` | 3.4.1 |
| `image_picker` | 1.2.2 |
| `add_2_calendar` | 3.1.1 |
| `flutter_local_notifications` | 22.0.1 |
| `webview_flutter` | 4.14.0 |
| `flutter_inappwebview` | 6.1.5 |
| `shared_preferences` | 2.5.5 |

## Findings

### go_router

Best fit for the app shell and route graph.

- Declarative route table with redirects.
- Supports nested routes, deep links, and `ShellRoute`.
- Matches the current React Router shell layout plus auth redirect behavior.

Use it for:

- Tab shell routing.
- Auth redirects.
- Deep-link entry from notifications.
- Full-screen generation and onboarding routes.

### flutter_riverpod

Strong candidate for app state.

- Good fit for auth, pets, meals, plan generation, and selected pet state.
- Handles async loading/error states cleanly.
- Separates UI from repository/controller logic.

Use it for:

- User session/controller.
- Pet selection and active plan state.
- Meal/weight/calendar repositories.
- AG-UI bridge state if a Flutter wrapper is added later.

### dio

Best HTTP client candidate.

- Interceptors for auth headers and refresh.
- Request cancellation.
- Multipart upload support for avatars.
- Timeout and download support.

Use it for:

- API wrapper layer.
- Auth token injection.
- Avatar upload.
- Streaming or polling requests when needed.

### table_calendar

Best calendar page base.

- Month/week style calendar UI.
- Custom builders and event markers.
- Locale support.

Use it for:

- `/calendar` day markers.
- Meal/todo dots.
- Month navigation.

### fl_chart

Best chart candidate for weight trend.

- Line chart support with tooltips and reference lines.
- Enough for current weight trend and future summary charts.

Use it for:

- `/pet/:id/weight`
- Small trend sparkline cards.

### cached_network_image

Good image rendering base.

- Cache-aware network image widget.
- Needs auth header/cookie strategy before final adoption.

Use it for:

- Pet avatars.
- User avatars.
- Ingredient images.

### image_picker

Best source picker for onboarding and profile edit.

- Native camera/gallery access.
- Matches current Capacitor Camera + file input behavior.

Use it for:

- Pet avatar onboarding.
- Pet edit avatar.
- Profile avatar edit.

### add_2_calendar

Useful for manual calendar export/add flow.

- Good for user-confirmed calendar event addition.
- Better fit than custom platform code for the first native pass if silent write is not required.

Use it for:

- Calendar export from todo actions.

### flutter_local_notifications

Needed for generation-complete notifications.

- Scheduling/display support.
- Route payload handling is appropriate for the plan-complete deep-link.

Use it for:

- Plan generation completion notification.
- Deep-link back into summary.

### webview_flutter

Baseline WebView island candidate.

- System WebView widget.
- Good enough for a stable AG-UI island if bridge needs stay simple.

Use it for:

- `/planning/detailed`
- `/agui-test`

### flutter_inappwebview

Keep as fallback if AG-UI bridge needs become more advanced.

- Better if request interception, cookie control, or JS bridge depth becomes necessary.
- Heavier than `webview_flutter`, so not the default choice.

### shared_preferences

Good for non-secret local persistence.

- Selected pet id.
- Theme mode.
- Active plan cache metadata.

Do not use for:

- Auth tokens.

## Notes for Inventory

- Detailed AG-UI generation should stay WebView-first.
- Native pages can still use WebView for the detailed generation island.
- The current web app already separates route shell, auth, pet, meal, and plan-generation concerns cleanly enough to map to native controllers.

## Spec Paths to Keep Handy

- `.trellis/spec/web-app/frontend/index.md`
- `.trellis/spec/web-app/frontend/component-guidelines.md`
- `.trellis/spec/web-app/frontend/state-management.md`
- `.trellis/spec/web-app/frontend/styling-tailwind-v4.md`
- `.trellis/spec/web-app/frontend/agui-workflow.md`
- `.trellis/spec/web-app/frontend/capacitor-guidelines.md`
