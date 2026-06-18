# Flutter Configuration

## Runtime Values

Flutter release and CI values must be injected with `--dart-define` or `--dart-define-from-file`.

Current values:

- `NUTRIPAW_API_BASE_URL`: REST API base URL, including `/api/v1`.
- `NUTRIPAW_AGUI_BASE_URL`: AG-UI/web host root, without `/api/v1`.
- `NUTRIPAW_AGUI_AGENT_NAME`: AG-UI agent id, default `v2agent`.
- `NUTRIPAW_ALLOW_LOCAL_HTTP`: local development HTTP toggle.

## Local Development

- `apps/mobile/.env.local.example` documents local values for emulator development.
- Use `flutter run --dart-define-from-file=.env.local` from `apps/mobile` when you want local values.
- Android emulator host access should default to `10.0.2.2`, not `localhost`.

## Android IDs

- Release application id: `com.nutripaw.mobile`
- Debug application id: `com.nutripaw.mobile.dev`

## Storage

- Access and refresh tokens belong in `flutter_secure_storage`.
- Non-sensitive preferences can use `shared_preferences`.
- Plan/AG-UI handoff drafts may be stored locally only with explicit version,
  timestamp, and cleanup behavior.
- Repository-level memory cache is acceptable for first-release page parity when
  it stays behind repository APIs.
- Structured offline database/cache and offline editing are deferred until an
  explicit task approves them.

## Scenario: AG-UI WebView Bridge Contract

### 1. Scope / Trigger
- Trigger: embedding the existing web `/planning/detailed` AG-UI run as a
  trusted Flutter WebView island.
- Applies to `apps/mobile/lib/features/agui_webview/**`,
  `apps/mobile/lib/features/plan_create/**`, and the web entry contract in
  `apps/web/src/pages/AGUIPlanRun.jsx`.

### 2. Signatures
- Flutter route: `/planning/detailed`.
- Web route: `${NUTRIPAW_AGUI_BASE_URL}/planning/detailed`.
- JavaScript channel: `NutriPawBridge.postMessage(JSON.stringify(message))`.
- Browser storage keys:
  - `localStorage.access_token`
  - `localStorage.refresh_token`
  - `sessionStorage.pending_agui_plan_payload`

### 3. Contracts
- `NUTRIPAW_AGUI_BASE_URL` is the trusted web origin root and must not include
  `/api/v1`.
- Flutter must load a same-origin bootstrap document that writes tokens and
  `pending_agui_plan_payload` before redirecting to `/planning/detailed`; do
  not load the detailed route first and inject after `onPageFinished`.
- Pending payload shape:
  ```json
  {
    "pet_information": {
      "pet_type": "dog",
      "pet_breed": "Shiba",
      "pet_age": 24,
      "pet_weight": 8.5,
      "health_status": "healthy",
      "special_requirements": "avoid beef",
      "allergens": ["beef"],
      "health_issues": []
    },
    "pet_id": "pet-id",
    "pet_name": "Momo",
    "special_requirements": "avoid beef"
  }
  ```
- Web-to-Flutter messages have `{ type, payload, timestamp }`. Supported types:
  `started`, `completed`, `failed`, `cancelled`, `back`, and
  `navigate_summary`.
- `completed` and `navigate_summary` payloads must carry a real backend
  `plan_id` or `id`; `thread_id` is diagnostic context only.
- Flutter must call the REST API, usually `getPlan(planId)`, before marking the
  native plan shell completed or routing to `/plan/summary?planId=...`.

### 4. Validation & Error Matrix
- No pending handoff payload -> show recoverable bridge error and stay in the
  native shell.
- Missing secure tokens -> prompt/route through auth before loading WebView.
- Top-level WebView navigation to another origin -> block with
  `NavigationDecision.prevent`.
- Completed message without backend plan id -> do not mark native completion.
- Backend plan reload fails -> keep WebView state visible and show an error;
  do not trust WebView-only state.

### 5. Good/Base/Bad Cases
- Good: `CreatePlanViewModel` hydrates the selected pet, prepares an
  `AguiWebViewHandoff`, WebView bootstraps storage, web posts `completed`, and
  Flutter reloads the plan before native summary navigation.
- Base: mock/auth-preview handoff can prepare a payload, but completion still
  requires a backend `plan_id` before native state is marked complete.
- Bad: `AguiWebViewPage` loads `/planning/detailed`, waits for
  `onPageFinished`, then tries to set `sessionStorage`; React may already have
  redirected because the payload was missing at first render.

### 6. Tests Required
- Unit test `AguiWebViewHandoff.toSessionStorageValue()` for the exact web
  payload shape.
- Widget/app test for protected `/planning/detailed` auth behavior.
- Web build after changing `AGUIPlanRun.jsx`, `PlanCompletionCard.jsx`, or the
  bridge helper.
- Debug APK build after changing WebView plugin behavior or Android config.

### 7. Wrong vs Correct
#### Wrong
```dart
await controller.loadRequest(environment.detailedPlanningUri);
await controller.runJavaScript("sessionStorage.setItem(...)");
```

#### Correct
```dart
await controller.loadHtmlString(
  bootstrapHtmlThatWritesStorageAndRedirects,
  baseUrl: trustedOrigin.toString(),
);
```
