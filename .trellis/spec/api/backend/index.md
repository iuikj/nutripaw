# API Backend Guidelines

This layer covers the FastAPI + LangGraph backend in `services/api`.

## Package Facts

- Package path: `services/api`
- Runtime: Python 3.12, FastAPI, SQLAlchemy async, Alembic, Redis, MinIO, LangGraph / AG-UI
- Package manager: `uv`
- App entry: `services/api/main.py` and `services/api/src/api/main.py`
- REST prefix: `/api/v1/*`
- AG-UI endpoint: `/langgraph`

## Source Map

- `src/api/main.py`: FastAPI app, lifespan, middleware, route registration, `/langgraph`
- `src/api/routes/`: REST route handlers
- `src/api/services/`: business logic used by routes
- `src/api/models/`: Pydantic request/response envelopes
- `src/api/middleware/`: auth, logging, exception, and rate-limit middleware
- `src/api/infrastructure/`: MinIO, email, Redis verification code storage, and interfaces
- `src/db/`: SQLAlchemy models, async sessions, Redis helpers
- `src/agent/`: LangGraph agent implementations and AG-UI-facing logic
- `alembic/`: database migrations
- `tests/`: pytest suite

## Read Before Coding

| Guide | Use When |
| --- | --- |
| [Directory Structure](./directory-structure.md) | Adding/moving backend files |
| [API Contracts](./api-contracts.md) | Editing routes, response envelopes, frontend-facing behavior |
| [Quality Guidelines](./quality-guidelines.md) | Before verification or commits |

## Quality Check

Run from the monorepo root or `services/api`:

```powershell
cd services/api
uv run python -m compileall -q src tests
uv run pytest --collect-only -q
uv run pytest tests/test_health.py -q
```

Full `uv run pytest` may need local PostgreSQL, Redis, MinIO, and enough time for integration coverage; do not claim full-suite success unless it actually completes.
