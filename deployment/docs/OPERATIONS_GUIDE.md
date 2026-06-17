# Production Operations Guide

This guide documents day-to-day monorepo deployment operations.

## Release

From a clean `main` branch:

```bash
git tag -a vX.Y.Z -m "Release vX.Y.Z"
git push origin vX.Y.Z
```

This triggers:

- `CD Production`
- `Build Android APK`

Use GitHub Actions to monitor both workflows.

## Server Deployment Layout

The CD workflow syncs deployment files to `SERVER_APP_DIR`:

- `deployment/docker-compose.prod.yml`
- `deployment/docker-compose.cd.yml`
- `deployment/deploy-ghcr.sh`
- `deployment/rollback-ghcr.sh`
- `deployment/nginx/nginx.conf`
- `deployment/.env.prod` generated from the `ENV_PROD_FILE` secret

The server deploy script pulls GHCR images and starts compose with the CD override.

## Health Checks

On the server:

```bash
docker compose -f deployment/docker-compose.prod.yml -f deployment/docker-compose.cd.yml ps
curl -f http://localhost/health
```

From outside:

```bash
curl -f http://<host>/health
```

Also check:

- frontend loads in browser
- `/docs` reaches FastAPI docs when enabled
- detailed plan page can connect to `/langgraph`

## Rollback

Use the rollback helper on the server:

```bash
cd "$SERVER_APP_DIR"
chmod +x deployment/rollback-ghcr.sh
./deployment/rollback-ghcr.sh vX.Y.Z
```

Validate `/health` and frontend load after rollback.

## Environment Updates

Update production environment values in the GitHub `nutripaw-production` environment, especially:

- `ENV_PROD_FILE`
- server SSH fields
- GHCR credentials
- Vite repo/environment variables

After updating `ENV_PROD_FILE`, trigger a deployment or manually sync/restart the affected containers.

## GHCR Pull Speed

Tencent Cloud direct access to `ghcr.io` can be very slow. The deployment script should keep mirror support enabled:

- `USE_MIRROR=true`
- `MIRROR_REGISTRY=ghcr.1ms.run`

If image pulls stall, compare direct GHCR and mirror connectivity before changing deployment logic.

## Routine Maintenance

Daily:

- check container status
- check `/health`
- inspect recent API/nginx errors

Weekly:

- check disk usage
- prune old unused images carefully
- confirm backups or export procedures for PostgreSQL and MinIO

Monthly:

- rotate or review secrets when needed
- review workflow deprecation warnings
- verify rollback path still works with recent image tags
