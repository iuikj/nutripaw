# Vite Build-Time Env Contract

Vite replaces `import.meta.env.VITE_*` at build time. For Docker images and APKs, runtime environment variables do not change already built JavaScript.

## Scope

Read this spec when:

- adding or renaming a `VITE_*` variable
- editing `apps/web/Dockerfile`
- editing `deployment/docker-compose*.yml`
- editing `.github/workflows/cd-production.yml`
- editing `.github/workflows/build-android.yml`
- debugging container or APK requests going to the wrong URL

## Current Variables

- `VITE_API_BASE_URL`: REST API base, normally `http://<host>/api/v1`.
- `VITE_ENABLE_SSE`: feature flag for streaming behavior.
- `VITE_RECONNECT_DELAY`: reconnect delay in milliseconds.
- `VITE_AGUI_BASE_URL`: AG-UI host root, normally `http://<host>`.
- `VITE_AGUI_AGENT_NAME`: CopilotKit / AG-UI agent id, default `v2agent`.

## Synchronization Points

Adding or changing a Vite variable requires updating all applicable points in one change:

- `apps/web/src/**` read site.
- `apps/web/.env*.example`.
- `apps/web/Dockerfile` `ARG` declarations.
- `apps/web/Dockerfile` `.env.production` write step.
- `deployment/docker-compose.prod.yml` frontend `build.args`.
- `deployment/.env.prod.example`.
- `.github/workflows/cd-production.yml` frontend `build-args`.
- `.github/workflows/build-android.yml` web build `env`.
- README or docs if humans must configure it.

Do not rely on `environment:` for frontend static image variables after `npm run build`. Use Docker build args and write `.env.production` before the build.

## URL Shape

- REST API URL includes `/api/v1`.
- AG-UI URL does not include `/api/v1`; frontend appends `/langgraph`.
- Avoid trailing slash unless the consuming code explicitly normalizes it.
- Production defaults should come from GitHub environment variables/secrets or `deployment/.env.prod`, not hardcoded local LAN IPs.

## Known Failure Modes

- Dockerfile declares an `ARG` but does not write it into `.env.production`.
- Workflow passes a `build-args` entry the Dockerfile does not declare.
- `docker-compose.prod.yml` sets `environment:` instead of `build.args` for static frontend values.
- APK workflow changes `.env` after `npm run build`.
- Frontend uses `VITE_API_BASE_URL` to derive `/langgraph` and accidentally appends `/api/v1/langgraph`.
- Local phone build points to `localhost`, which resolves to the phone itself.

## Verification

Before release:

```powershell
npm run web:build
npm run compose:config
```

Inspect built output when URL issues are suspected:

```powershell
Select-String -Path "apps\web\dist\assets\*.js" -Pattern "api/v1|langgraph|VITE_"
```

For Docker:

```powershell
docker build apps/web `
  -f apps/web/Dockerfile `
  --build-arg VITE_API_BASE_URL=http://localhost/api/v1 `
  --build-arg VITE_AGUI_BASE_URL=http://localhost
```

For APK, the final integration check is the `Build Android APK` workflow on a real `v*.*.*` tag.
