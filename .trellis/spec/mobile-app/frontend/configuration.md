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
