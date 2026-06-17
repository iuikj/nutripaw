# NutriPaw Deployment

This directory is the deployment entrypoint for the NutriPaw monorepo.

## Files

- `docker-compose.dev.yml`: local PostgreSQL and Redis for backend development
- `docker-compose.prod.yml`: full stack API, frontend, PostgreSQL, Redis, MinIO, nginx
- `docker-compose.cd.yml`: CD override that uses prebuilt container images
- `nginx/nginx.conf`: outer reverse proxy config
- `deploy-ghcr.sh`: GHCR deployment entrypoint
- `rollback-ghcr.sh`: rollback helper

## Local Commands

Run these from the monorepo root:

```powershell
npm run compose:dev
npm run compose:config
npm run compose:prod
```

`compose:prod` requires `deployment/.env.prod`, which must be created from
`deployment/.env.prod.example` and kept out of Git.

## Build Contexts

Compose uses monorepo-relative build contexts:

- API: `./services/api`
- Frontend: `./apps/web`

Keep those paths stable unless the monorepo layout changes deliberately.
