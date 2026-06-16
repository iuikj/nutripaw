# Backend Directory Structure

## Layer Boundaries

- Routes live in `services/api/src/api/routes/` and own HTTP concerns: dependencies, status codes, request parsing, and response envelopes.
- Business logic lives in `services/api/src/api/services/`. For example, `PetService` owns pet persistence operations while `routes/pets.py` owns HTTP error conversion and file upload handling.
- Pydantic request/response schemas live in `services/api/src/api/models/`.
- Database models and sessions live in `services/api/src/db/`.
- External adapters live in `services/api/src/api/infrastructure/`.
- Agent and LangGraph code lives in `services/api/src/agent/`; use `src/agent/v2` for current AG-UI diet plan work unless a task explicitly targets older versions.

## Route Pattern

Routes should:

- Use FastAPI dependencies such as `get_current_user`, `get_db_session`, and `get_minio_storage`.
- Call a service class for persistence-heavy logic.
- Return `ApiResponse[...]` envelopes on success.
- Raise `HTTPException` with structured `detail` dictionaries for expected HTTP failures.

Reference files:

- `src/api/routes/pets.py`
- `src/api/routes/auth.py`
- `src/api/routes/plans.py`

## Service Pattern

Services should:

- Accept `AsyncSession` in the constructor.
- Use SQLAlchemy async `select(...)` queries.
- Commit/refresh when they own mutations.
- Return domain entities or `None`/`False` for not-found cases so routes decide HTTP status.

Reference files:

- `src/api/services/pet_service.py`
- `src/api/services/weight_service.py`
- `src/api/services/task_service.py`

## Avoid

- Do not put database query logic directly into route handlers when an existing service pattern fits.
- Do not put frontend code or Vite assumptions into `services/api`.
- Do not remove older `src/agent/v0` / `src/agent/v1` code unless the task explicitly deprecates them.
