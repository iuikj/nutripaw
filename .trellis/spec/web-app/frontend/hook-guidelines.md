# Frontend Hook Guidelines

## Local Hook Shape

- Hook files live in `apps/web/src/hooks/` and use `use*` names, for example `usePets.js`, `useWeights.js`, and `useAGUIPlanRunner.js`.
- Hooks may wrap Context consumption (`useUser`, `usePlanGeneration`) or own feature-side async workflows.
- Return structured values and functions rather than forcing callers to understand internal refs or storage.

## Data Fetching

- Use API wrapper modules from `src/api/`, not raw `axios` or `fetch` in hooks.
- Normalize errors with `getApiErrorMessage` from `src/api/client.ts` when surfacing API failures.
- Keep optimistic UI updates in the provider/hook that owns the affected state, following patterns in `PetProvider.jsx` and `MealProvider.jsx`.

## Effects And Dependencies

- Existing code contains React hooks lint debt around `setState` in effects and manual memoization. Do not expand that pattern in new code.
- When touching affected files, prefer fixing the local dependency or effect shape rather than suppressing rules.
- Keep `useCallback` / `useMemo` dependencies explicit; stateful providers rely on referential stability.

## Native / Capacitor Hooks

- Keep native integrations behind hooks or scripts, not inline inside unrelated UI components.
- After native-impacting changes, run at least the web build and consider `npm run mobile:build`.

## Avoid

- Do not call backend endpoints directly from page-level event handlers if an existing hook/provider owns that domain.
- Do not store long-lived app state in module globals unless it is already a deliberate queue/control primitive, such as the token refresh queue in `api/client.ts`.
