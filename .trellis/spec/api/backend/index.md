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
| [AG-UI LangGraph](./agui-langgraph.md) | Changing `/langgraph`, `agui_agent.py`, V2 graph/middleware, event streaming, context injection, or view types |
| [AG-UI Pitfalls](./agui-pitfalls.md) | Debugging adapter, context, recursion, tool warning, or frontend widget drift issues |
| [AG-UI Event Replay](./agui-event-replay.md) | Changing Redis Stream event replay, plan event subscriptions, or stream payload contracts |
| [AG-UI Reconnect State Rebuild](./agui-reconnect-state-rebuild.md) | Changing thread ids, checkpoints, temporary plan confirmation, or reconnect behavior |
| [AG-UI Nginx Deployment](./agui-nginx-deployment.md) | Editing nginx `/langgraph` routing or debugging deployed AG-UI streaming |
| [Database Guidelines](./database-guidelines.md) | Editing SQLAlchemy models, Alembic, Redis, MinIO, or persistence behavior |
| [Error Handling](./error-handling.md) | Changing API errors, middleware, auth failures, or response envelopes |
| [Logging Guidelines](./logging-guidelines.md) | Changing request logs, app logs, deployment logs, or streaming diagnostics |
| [Release Tagging](./release-tagging.md) | Cutting releases or editing tag-triggered CD/APK workflow behavior |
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
