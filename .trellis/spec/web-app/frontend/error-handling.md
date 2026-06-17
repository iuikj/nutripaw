# Frontend Error Handling Guidelines

This spec covers UI-facing errors from API calls, AG-UI runs, context providers, and forms.

## Unified API Error Message

Use `getApiErrorMessage(error, fallback)` for API failures that reach UI state.

Backend errors may arrive in multiple shapes:

- `response.data.message`
- `response.data.detail.message`
- FastAPI validation `detail` arrays
- network errors with no response

Do not assume every error is a flat string.

## Network Error States

Represent network failures with clear UI states:

- loading / pending
- recoverable error with retry or navigation option
- empty state when the request succeeds with no data

Avoid using an empty string as both "no error" and "unknown error". Use `null` for no error and a fallback message for display.

## Context Error Contract

Providers under `apps/web/src/context` should expose consistent state:

- data value
- loading/pending flag when needed
- error value as `null` or a displayable string/object
- action functions that either handle errors internally or document thrown errors

Do not let background provider failures crash route rendering.

## ErrorAlert

Use the existing `ErrorAlert` component or nearby local pattern before adding a new alert component.

Rules:

- Keep retry and navigation actions explicit.
- Do not show raw stack traces or provider exception objects to users.
- Preserve accessibility: readable text, not color-only signals.

## Auth And Token Refresh

Login/register/verification endpoints should not trigger token refresh loops. When editing `apps/web/src/api/client.ts`, preserve special-case handling for auth endpoints and 401 behavior.

## AG-UI Errors

AG-UI run errors must include enough context for debugging:

- `/langgraph` request status in Network
- active `threadId`
- agent id from `VITE_AGUI_AGENT_NAME`
- whether no events arrived versus an explicit error event

User-facing messages should remain concise. Technical details belong in console logs or diagnostics.

## Backend Coupling

Frontend error behavior depends on backend `HTTPException.detail` and `ApiResponse` envelopes. For backend changes, read:

- `.trellis/spec/api/backend/api-contracts.md`
- `.trellis/spec/api/backend/error-handling.md`
