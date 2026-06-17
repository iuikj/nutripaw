# Backend Error Handling Guidelines

This spec covers API errors, middleware exceptions, auth failures, and response envelopes.

## Response Shape

Success responses should use `ApiResponse` with `code=0`.

Expected HTTP failures should raise `HTTPException` with structured `detail`:

```python
raise HTTPException(
    status_code=status.HTTP_404_NOT_FOUND,
    detail={"code": 3001, "message": "宠物不存在", "detail": None},
)
```

The frontend error helper reads both top-level `message` and nested `detail.message`, so do not flatten or rename fields without updating frontend code.

## Route Responsibilities

Routes should:

- Validate HTTP-facing inputs.
- Convert service not-found/forbidden/conflict results into HTTP errors.
- Return `ApiResponse[...]` envelopes for successful REST responses.
- Avoid leaking raw exception strings for unexpected failures.

Services should:

- Return domain values, `None`, or boolean status for expected business outcomes.
- Raise only domain/infrastructure exceptions that routes or middleware intentionally handle.

## Middleware

Exception middleware should preserve:

- consistent JSON shape
- useful logs
- no secret leakage
- CORS behavior for failed requests where applicable

Rate-limit and auth middleware should fail closed for security-sensitive decisions.

## Validation Errors

FastAPI/Pydantic validation errors may return `detail` arrays. If customizing validation responses, keep frontend behavior in sync with `apps/web/src/api/client.ts` and `getApiErrorMessage`.

## AG-UI Errors

AG-UI stream failures must be observable. Log enough context to identify:

- thread id
- agent/graph path
- current node or middleware when available
- exception type

Do not convert a failed generation into a normal completed event.

## Tests

For route/service error changes, run focused tests for the touched domain. For global error-shape changes, run frontend build and inspect error display paths.
