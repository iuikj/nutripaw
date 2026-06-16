# Frontend Type Safety

## Current Type Mix

The frontend is mixed TypeScript and JavaScript:

- API wrappers and mock data commonly use `.ts`.
- React components and providers commonly use `.jsx`.
- Structured shared shapes live in `src/api/types.ts` or domain API modules.

Match nearby files rather than converting a feature wholesale.

## API Contracts

- Use `src/api/client.ts` as the only shared Axios client.
- API wrappers should preserve the backend envelope shape: `{ code, message, data }`.
- Keep frontend route paths aligned with backend prefixes under `services/api/src/api/main.py`, especially `/api/v1/*` and `/langgraph`.

## Error Messages

- Use `getApiErrorMessage(error, fallback)` for API failures that reach UI state.
- Backend validation errors may arrive as `detail` arrays; do not assume every failure is a flat string.

## Runtime Validation

There is no project-wide Zod/Yup runtime validation layer. Validate at boundaries already used by the project:

- Backend validates through Pydantic models.
- Frontend guards response envelope fields before updating provider state.
- Forms perform local checks in page/component logic.

## Avoid

- Do not introduce `any` in TypeScript files when a local response/request type already exists.
- Do not use type assertions to hide backend contract drift; update the API type and the backend/fixture together.
