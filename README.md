# NutriPaw Monorepo

This repository contains the product code for `宠膳师 / NutriPaw`, an AI pet diet planning assistant.

## Layout

```text
apps/web/        Vite + React + Capacitor frontend
services/api/    FastAPI + LangGraph backend
deployment/      Docker Compose, nginx, and deployment scripts
.github/         GitHub Actions workflows
```

The old frontend and backend repositories are not modified by this snapshot migration.

## Local Setup

Frontend:

```powershell
npm ci
npm run web:build
```

Backend:

```powershell
cd services/api
uv pip install -e .
pytest
```

Development dependencies:

```powershell
npm run compose:dev
```

Production compose config check:

```powershell
npm run compose:config
```

## Migration Verification

The initial monorepo migration was checked with:

```powershell
npm ci
npm run web:build
npm run compose:config
cd services/api
uv run python -m compileall -q src tests
uv run pytest --collect-only -q
uv run pytest tests/test_health.py -q
```

Known limits from the snapshot source code:

- `npm run web:lint` currently fails on pre-existing frontend lint debt, including unused imports, React Hooks compiler rules, fast-refresh export rules, and public runner globals.
- A full backend `uv run pytest` run is not recorded as passing in this migration; use focused tests first unless PostgreSQL, Redis, MinIO, and slow integration coverage are available.

## Environment

Do not commit real `.env` files. Use the example files instead:

- `apps/web/.env.example`
- `apps/web/.env.development.example`
- `apps/web/.env.development.local.example`
- `services/api/.env.example`
- `deployment/.env.prod.example`

Vite variables are compiled at build time. For container or APK builds, pass `VITE_API_BASE_URL`, `VITE_ENABLE_SSE`, `VITE_RECONNECT_DELAY`, and `VITE_AGUI_BASE_URL` before `npm run build`.
