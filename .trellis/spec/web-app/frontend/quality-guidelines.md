# Frontend Quality Guidelines

## Required Checks

Run from the monorepo root:

```powershell
npm run web:build
npm run web:lint
```

For deployment or Android changes, also consider:

```powershell
npm --workspace apps/web run mobile:build
```

## Current Lint Baseline

`npm run web:lint` currently fails on existing source debt:

- unused `motion` imports
- React hooks compiler rules such as `set-state-in-effect`, `refs`, and `preserve-manual-memoization`
- `react-refresh/only-export-components`
- public runner globals in `public/runners/planGeneration.js`

Do not report these as new failures unless your task touched the relevant files. If you touch a lint-failing file, avoid adding new violations and fix local violations when the scope is reasonable.

## Build-Sensitive Files

Always run `npm run web:build` after editing:

- `apps/web/vite.config.js`
- `apps/web/Dockerfile`
- root `package.json` / lockfiles
- `deployment/docker-compose*.yml` build args
- `.github/workflows/*` frontend build steps

## Vite / Workspace Constraint

When resolving third-party package files in Vite config, use Node package resolution. Do not hardcode `apps/web/node_modules/...`; npm workspaces may hoist dependencies to the monorepo root. The CopilotKit v2 CSS shim in `apps/web/vite.config.js` uses `createRequire(import.meta.url).resolve(...)` for this reason.

## Secrets And Generated Files

- Do not commit `.env`, `.env.prod`, keystores, `*.keystore.base64`, build output, `.venv`, `.pytest_cache`, `.coverage`, uploads, or logs.
- Android signing material must come from GitHub secrets in `.github/workflows/build-android.yml`.

## Scenario: Monorepo Release Workflow Wiring

### 1. Scope / Trigger
- Trigger: editing `.github/workflows/cd-production.yml`, `.github/workflows/build-android.yml`, `apps/web/Dockerfile`, or frontend release env wiring.
- Scope: tag-triggered releases (`v*.*.*`) for Docker image CD and Android APK builds after moving the frontend into this monorepo.

### 2. Signatures
- CD trigger: `git push origin vX.Y.Z`
- APK trigger: `git push origin vX.Y.Z`
- Frontend Docker build: `docker build -f apps/web/Dockerfile apps/web --build-arg VITE_*`
- Android build path: install dependencies in `apps/web`, run Capacitor in `apps/web`, run Gradle in `apps/web/android`.

### 3. Contracts
- Repo variables used by frontend builds:
  - `VITE_API_BASE_URL`
  - `VITE_ENABLE_SSE`
  - `VITE_RECONNECT_DELAY`
  - `VITE_AGUI_BASE_URL`
  - `VITE_AGUI_AGENT_NAME`
- `apps/web/Dockerfile` must declare every Vite build arg that the CD workflow passes, then write it into `.env.production`.
- `build-android.yml` must pass the same Vite variables as environment variables for `npm run build`.
- Android signing material stays in GitHub environment secrets; no keystore or decoded signing file is committed.

### 4. Validation & Error Matrix
- Missing Vite build arg in `apps/web/Dockerfile` -> production Docker image silently falls back to the Dockerfile default.
- Unconditional `npx cap add android` when `apps/web/android` is committed -> CI can fail because the platform already exists.
- `android/gradlew` checked out without executable mode -> Linux runner fails with permission denied.
- Dependency install location and generated `capacitor.settings.gradle` disagree -> Gradle cannot find Capacitor plugin projects.

### 5. Good/Base/Bad Cases
- Good: tag `v0.2.4` builds Docker images and APK using the same `VITE_*` values from repo variables.
- Base: workflow dispatch uses the same image/version input and follows the monorepo paths.
- Bad: old dual-repository checkout assumptions reappear, such as `FRONTEND_REPOSITORY_TOKEN` or `frontend/web-app` paths.

### 6. Tests Required
- `npm run web:build` must pass after changing frontend Docker/workflow build args.
- `docker compose --project-directory . -f deployment/docker-compose.prod.yml -f deployment/docker-compose.cd.yml --env-file deployment/.env.prod.example config` must pass with `API_IMAGE` and `FRONTEND_IMAGE` set.
- `uv run python -m compileall -q src tests`, `uv run pytest --collect-only -q`, and `uv run pytest tests/test_health.py -q` should pass when release workflow changes also touch backend deployment behavior.
- A real `v*.*.*` tag push is the final integration test for GitHub-hosted Docker and Android runners.

### 7. Wrong vs Correct

#### Wrong
```yaml
- name: Add Android platform
  working-directory: apps/web
  run: npx cap add android
```

#### Correct
```yaml
- name: Ensure Android platform
  working-directory: apps/web
  run: |
    if [ -d android ]; then
      echo "Android platform already exists"
    else
      npx cap add android
    fi

- name: Ensure Gradle wrapper is executable
  working-directory: apps/web
  run: chmod +x android/gradlew
```
