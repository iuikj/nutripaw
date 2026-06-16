# Frontend Directory Structure

## Ownership Boundaries

- App entry and routing live in `apps/web/src/App.jsx` and route screens under `apps/web/src/pages/`.
- Backend calls belong in `apps/web/src/api/`; UI components should call wrapper modules such as `petsApi` rather than constructing raw Axios requests.
- Shared UI primitives belong in `apps/web/src/components/ui/`; feature-specific components stay near their feature folder, such as `src/components/agui-plan/`.
- Cross-page state belongs in `src/context/` and is consumed through hooks in `src/hooks/`.
- Stable helper logic belongs in `src/utils/`; avoid creating one-off helpers inside pages when the same logic is reused.

## Local Patterns

- API wrappers are grouped by domain: `src/api/pets.ts`, `src/api/meals.ts`, `src/api/plans.ts`, `src/api/todos.ts`, and `src/api/weights.ts`.
- Contexts use a provider/value split, for example `PetProvider.jsx` plus `PetContextValue.js`.
- AG-UI display logic is split into event mapping utilities (`src/utils/aguiPlanEvents.js`, `src/utils/eventPresentation.js`) and visual widgets (`src/components/agui-plan/EventStream/widgets/`).
- Mock mode is isolated under `src/mock/`; do not mix mock data into production API wrappers.

## Adding Files

- New route screens go in `src/pages/` and should use existing layout primitives from `src/components/layout/`.
- New reusable controls go in `src/components/ui/` only if they are generic; otherwise keep them under `src/components/<feature>/`.
- New API payload types should be colocated with API modules or in `src/api/types.ts`.
- Native or Capacitor integration scripts stay under `apps/web/scripts/` or `apps/web/android/`, not `src/`.

## Avoid

- Do not put backend code or server-only secrets under `apps/web`.
- Do not import from `services/api` directly; frontend/backend contract crosses HTTP only.
- Do not create duplicate state stores when an existing provider owns the domain.
