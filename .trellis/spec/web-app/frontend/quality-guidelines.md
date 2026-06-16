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
