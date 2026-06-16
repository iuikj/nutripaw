# Frontend State Management

## State Layers

- Local UI state stays in components.
- Cross-page domain state lives in Context providers under `src/context/`.
- Server state is fetched through API wrappers and stored in providers/hooks when it must be reused.
- Persistent lightweight state uses helpers from `src/utils/storage.ts`.

## Provider Pattern

Providers expose a memoized context value. `PetProvider.jsx` is the reference shape:

- Own domain data, selected IDs, loading state, and error state.
- Persist selected or active IDs through storage helpers.
- Expose async actions that return `{ success, ... }` objects for pages/components.
- Keep the current selection stable when lists refresh.

## Context File Split

- Keep context value definitions separate from providers when the local pattern already does so: `PetContextValue.js`, `UserContextValue.js`, `PlanGenerationContextValue.js`.
- Hooks should consume those contexts through `src/hooks/` where possible.

## Server State And Errors

- Backend success envelopes use `code === 0`; providers and hooks should check that before mutating state.
- Use the backend `message` or `getApiErrorMessage` fallback for user-facing failures.

## Avoid

- Do not duplicate selected pet/user/plan state in unrelated page components.
- Do not bypass provider actions for mutations that affect global UI state.
- Do not persist secrets in local storage beyond the existing auth token helpers.
