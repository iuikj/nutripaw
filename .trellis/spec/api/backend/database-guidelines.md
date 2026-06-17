# Backend Database Guidelines

This spec covers PostgreSQL, SQLAlchemy async, Alembic, Redis, and MinIO usage in `services/api`.

## Current Stack

- PostgreSQL via SQLAlchemy async.
- Alembic migrations in `services/api/alembic`.
- Redis for verification codes, rate limits, event streams, and temporary plan data.
- MinIO for object storage such as pet avatars.

## SQLAlchemy Rules

- Database models live under `services/api/src/db`.
- Async sessions come from `services/api/src/db/session.py`.
- Services accept `AsyncSession` and own persistence-heavy logic.
- Routes decide HTTP status and response envelopes.
- Use SQLAlchemy async `select(...)` patterns consistent with existing services.

## Alembic Rules

- Add an Alembic migration when changing persistent SQLAlchemy schema.
- Do not rely on production startup `create_all`; production should use migrations.
- Keep migration names descriptive and avoid hand-editing generated constraints without checking the real model names.

## Redis Rules

- Keep key prefixes namespaced by feature.
- Set TTL for temporary values that should not persist forever.
- Redis failures in optional features should be logged and converted deliberately; do not silently lose required state.
- Verification-code and rate-limit state must remain separate from plan event streams.

## MinIO Rules

- Backend-internal endpoint may use container DNS such as `minio:9000`.
- Browser-facing presigned URLs must use `MINIO_PUBLIC_ENDPOINT`.
- `MINIO_SERVER_URL` / public endpoint must not include an unintended path unless nginx is configured for that path.
- On partial file-upload failure, clean up uploaded objects.

## Local Commands

From the monorepo root:

```powershell
npm run compose:dev
```

From `services/api`:

```powershell
uv run alembic upgrade head
uv run pytest --collect-only -q
```

## Data Safety

Do not delete Docker volumes or production data as part of normal debugging. If a task requires destructive data operations, document the exact target and confirm it is not production.
