# Backend Quality Guidelines

## Required Checks

Run from `services/api`:

```powershell
uv run python -m compileall -q src tests
uv run pytest --collect-only -q
uv run pytest tests/test_health.py -q
```

For route/service/model changes, also run focused tests for the touched domain, for example:

```powershell
uv run pytest tests/test_pets.py -q
uv run pytest tests/test_services.py -q
uv run pytest tests/test_plan_service_agent_selection.py -q
```

## Full Suite Boundary

Full `uv run pytest` is desirable before releases, but it may require local PostgreSQL, Redis, MinIO, and time for integration coverage. Record the exact reason if only focused tests are run.

## Database Changes

- Add Alembic migrations under `alembic/versions/` when changing SQLAlchemy models.
- Keep async session usage consistent with `src/db/session.py`.
- Do not rely on production startup `create_all`; `src/api/main.py` skips create-all outside dev mode.

## AG-UI / LangGraph Changes

Changes to `src/agent/v2`, `src/api/agui_agent.py`, `/langgraph`, checkpointing, or event payloads must be checked against frontend AG-UI consumers under:

- `apps/web/src/pages/AGUIPlanRun.jsx`
- `apps/web/src/hooks/useAGUIPlanRunner.js`
- `apps/web/src/components/agui-plan/`

## Secrets And Generated Files

Do not commit:

- `.env`, `.env.prod`
- `.venv`, `.pytest_cache`, `.coverage`, `htmlcov`
- uploads, logs, generated output files
- keystores or signing material

## Logging And Errors

- Use module loggers for app/infrastructure events.
- Preserve structured `HTTPException.detail` payloads for API errors.
- Avoid swallowing exceptions without either logging or converting them into the established response envelope.
