# Deployment Troubleshooting

This guide collects current deployment and mobile debugging lessons for the monorepo.

## Compose Project Directory

Compose paths are resolved from the project directory when commands use `--project-directory .`.

Run from the monorepo root:

```powershell
docker compose --project-directory . -f deployment/docker-compose.prod.yml --env-file deployment/.env.prod.example config
```

If a bind mount path is wrong, Docker may create a directory where a file was expected. Check the host path before starting containers.

## Nginx Location Order

`/langgraph` must be matched before the frontend SPA fallback.

Failure:

- `/langgraph` returns frontend HTML.

Fix:

- Ensure `location ^~ /langgraph` exists in `deployment/nginx/nginx.conf`.
- Redeploy or reload nginx after syncing the file.

## Vite Env Built Into Static Assets

Changing `VITE_*` after build does nothing for already built frontend assets.

Symptoms:

- Docker image or APK still calls an old host.
- APK calls `localhost`.
- AG-UI request goes to `/api/v1/langgraph`.

Checks:

```powershell
Select-String -Path "apps\web\dist\assets\*.js" -Pattern "api/v1|langgraph|81.71|localhost"
```

Fix:

- Update all build-time env synchronization points.
- Rebuild image or APK.

## GHCR Push Permission Denied

Symptom:

```text
permission_denied: write_package
```

Fix:

- Jobs must declare `environment: nutripaw-production`.
- GHCR login must use `secrets.GHCR_USERNAME` and `secrets.GHCR_TOKEN`.

`GITHUB_TOKEN` may not have package write permission for images linked from earlier repositories.

## Slow Server Pulls

Symptoms:

- Deploy succeeds but takes a long time pulling image layers.
- Direct `ghcr.io` downloads stall on Tencent Cloud.

Fix:

- Keep mirror pull behavior in `deployment/deploy-ghcr.sh`.
- Prefer `ghcr.1ms.run` unless fresh production tests show direct GHCR is reliable.

## Android AAR Not Found

Symptom:

```text
android-js-engine-release.aar not found
```

Cause:

- npm workspace hoisted `@capacitor/background-runner` to root `node_modules`.

Fix:

- Check both `apps/web/node_modules/...` and `../../node_modules/...` from `apps/web`.
- Print a `find` diagnostic before failing.

## Invalid Gradle Java Home

Symptom:

```text
Java home supplied is invalid
```

Cause:

- `apps/web/android/gradle.properties` contains a machine-specific `org.gradle.java.home`.

Fix:

- Remove project-level local Java paths.
- Let CI use `actions/setup-java`.

## Phone Cannot Reach Local Backend

Checklist:

- Backend binds `0.0.0.0`.
- Phone and computer are on a network that allows device-to-device access.
- `VITE_API_BASE_URL` uses the computer LAN IP, not `localhost`.
- After editing env, run `npm run build` and Capacitor sync again.
- Phone browser can open `http://<computer-ip>:8000/health`.

Phone hotspot is often the fastest way to rule out router AP isolation.
