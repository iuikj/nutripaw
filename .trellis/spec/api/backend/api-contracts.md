# Backend API Contracts

## Response Envelope

Frontend code expects backend responses to follow the envelope used by `src/api/models/response.py`:

```python
ApiResponse(code=0, message="获取成功", data=...)
```

Success responses should use `code=0`. Error responses should preserve a structured `detail` object where existing routes do so:

```python
raise HTTPException(
    status_code=status.HTTP_404_NOT_FOUND,
    detail={"code": 3001, "message": "宠物不存在", "detail": None},
)
```

The frontend Axios client in `apps/web/src/api/client.ts` reads both `message` and nested `detail`, so avoid changing the envelope without updating frontend wrappers and tests.

## Route Prefixes

Route registration in `src/api/main.py` is the public contract:

- `/api/v1/auth`
- `/api/v1/pets`
- `/api/v1/meals`
- `/api/v1/calendar`
- `/api/v1/analysis`
- `/api/v1/weights`
- `/api/v1/plans`
- `/api/v1/tasks`
- `/api/v1/todos`
- `/api/v1/ingredients`
- `/langgraph`

If a route prefix changes, update frontend `src/api/*`, Vite env defaults, compose build args, CI build args, and nginx routing together.

## File / Avatar Contract

Pet avatar upload in `routes/pets.py` validates:

- content type: `image/jpeg`, `image/png`, `image/webp`
- size: 2 MB max
- object path: `avatars/pets/{pet_id}/{uuid}.{ext}`

On partial failure, uploaded objects must be deleted. Keep this cleanup behavior when modifying upload flows.

## Environment Contract

Required production secrets are represented by examples, never real committed values:

- `JWT_SECRET_KEY`
- `SECRET_KEY`
- `DATABASE_URL` / `POSTGRES_PASSWORD`
- `REDIS_URL` / `REDIS_PASSWORD`
- MinIO root/user password values
- provider API keys

Do not commit `.env` or `deployment/.env.prod`.

## Frontend Coupling

Frontend `VITE_API_BASE_URL` should point to the REST prefix, normally `http://<host>/api/v1`. `VITE_AGUI_BASE_URL` should point to the host root and is used to build `/langgraph`.
