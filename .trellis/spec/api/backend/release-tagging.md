# Monorepo Release Tagging And CD Contract

This monorepo uses one tag to trigger Docker image CD and Android APK builds.

## Trigger

Release trigger:

```bash
git push origin vX.Y.Z
```

Matching workflows:

- `.github/workflows/cd-production.yml`
- `.github/workflows/build-android.yml`

The old dual-repository requirement to tag backend and frontend separately is obsolete.

## Image Contract

Repository and package identity:

- GitHub repository: `iuikj/nutripaw`
- Root npm package name: `nutripaw`
- Do not add a `-monorepo` suffix to public repository or root package slugs. The monorepo shape is an implementation detail; `NutriPaw` is the product identity.

Keep GHCR image names stable:

- `ghcr.io/iuikj/nutripaw-api:<tag>`
- `ghcr.io/iuikj/nutripaw-web:<tag>`
- `latest` for both images

The monorepo workflow builds from:

- API: `services/api/Dockerfile`
- Frontend: `apps/web/Dockerfile`

## GitHub Environment And Secrets

Jobs that need deployment, package push, Android signing, or server secrets must use:

```yaml
environment: nutripaw-production
```

GHCR push jobs must log in with:

- `secrets.GHCR_USERNAME`
- `secrets.GHCR_TOKEN`

Do not assume `GITHUB_TOKEN` can push to existing or previously linked GHCR packages.

Android signing secrets:

- `ANDROID_KEYSTORE_FILE`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

Server deployment secrets live in the same environment.

## Version Sync

The workflows use `services/api/scripts/sync-version.sh` to synchronize:

- backend version
- frontend version
- Android version name/code

Do not hand-edit version files in one package only for release tasks without checking this script and both workflows.

## Frontend Env Contract

CD and APK builds must pass the same Vite build-time variables:

- `VITE_API_BASE_URL`
- `VITE_ENABLE_SSE`
- `VITE_RECONNECT_DELAY`
- `VITE_AGUI_BASE_URL`
- `VITE_AGUI_AGENT_NAME`

Read `.trellis/spec/web-app/frontend/vite-build-time-env.md` before changing them.

## Server Pull Strategy

Production deploys use `deployment/deploy-ghcr.sh`.

Known deployment fact from the monorepo CD validation:

- Tencent Cloud access to direct `ghcr.io` can be extremely slow.
- The deployment script should prefer `USE_MIRROR=true` and `MIRROR_REGISTRY=ghcr.1ms.run`, then fall back as configured.

Do not remove mirror behavior unless production pull tests justify it.

## Pre-Tag Checklist

Run or intentionally waive:

```powershell
npm run web:build
npm run compose:config
cd services/api
uv run python -m compileall -q src tests
uv run pytest --collect-only -q
uv run pytest tests/test_health.py -q
```

If frontend lint is still at the known baseline, record that `npm run web:lint` is not a gating check for the release task.

## Post-Tag Validation

After pushing `vX.Y.Z`:

- `CD Production` builds and pushes API/frontend images.
- `CD Production` deploys the selected tag.
- `Build Android APK` uploads debug artifact.
- On tag builds with signing secrets, release APK is attached to the GitHub Release.
- API `/health` works through nginx.
- Frontend app loads and uses the expected API/AG-UI base URLs.

## Known Failure Signatures

- `permission_denied: write_package`: missing `environment: nutripaw-production` or GHCR credentials.
- AAR not found: workflow only checked workspace-local `node_modules`, not hoisted root `node_modules`.
- Invalid Java home on Ubuntu runner: committed local `org.gradle.java.home`.
- `/langgraph` returns frontend HTML: nginx location missing or not reloaded.
- Server deploy takes unusually long: direct GHCR pull is slow; check mirror path.
