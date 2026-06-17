# Web App Frontend Guidelines

This layer covers the Vite + React + Capacitor app in `apps/web`.

## Package Facts

- Package path: `apps/web`
- Runtime: Vite 7, React 19, React Router 7, Tailwind CSS 4, Base UI / shadcn-style primitives, Capacitor 8
- API client: `apps/web/src/api/client.ts`, using `VITE_API_BASE_URL` with fallback `http://localhost:8000/api/v1`
- Root scripts: `npm run web:dev`, `npm run web:build`, `npm run web:lint`, `npm run web:preview`

## Source Map

- `src/api/`: typed API wrapper modules and shared Axios client
- `src/components/`: shared feature components
- `src/components/ui/`: reusable UI primitives such as `button.jsx`, `dialog.jsx`, `select.jsx`
- `src/components/agui-plan/`: AG-UI plan run timeline, widgets, fanout views, and status UI
- `src/components/ai-elements/`: local AI message, reasoning, tool, code, and source components
- `src/context/`: provider/value split for auth entry, user, pet, meal, and plan generation state
- `src/hooks/`: reusable hooks for data, native integrations, AG-UI runs, and UI helpers
- `src/mock/`: mock data and mock API handlers
- `src/pages/`: route-level screens
- `src/utils/`: storage, event presentation, icon mapping, calendar export, and helpers

## Read Before Coding

| Guide | Use When |
| --- | --- |
| [Directory Structure](./directory-structure.md) | Adding or moving files |
| [Component Guidelines](./component-guidelines.md) | Building UI components or pages |
| [Hook Guidelines](./hook-guidelines.md) | Adding hooks or data-fetching logic |
| [State Management](./state-management.md) | Touching providers or shared state |
| [AG-UI Workflow](./agui-workflow.md) | Changing `/planning/detailed`, `useAGUIPlanRunner`, event parsing, widgets, or frontend/backend AG-UI contracts |
| [Tailwind CSS v4 Styling](./styling-tailwind-v4.md) | Editing `src/index.css`, tokens, utilities, animations, or Tailwind/Vite integration |
| [Capacitor Guidelines](./capacitor-guidelines.md) | Mobile WebView behavior, Android packaging, APK builds, Gradle, or local phone debugging |
| [Vite Build-Time Env](./vite-build-time-env.md) | Adding `VITE_*` variables or editing Docker/compose/workflow env injection |
| [Asset Rules](./asset-rules.md) | Touching static assets, app icons, icon fonts, Android resources, or the CopilotKit CSS shim |
| [Error Handling](./error-handling.md) | Changing API error display, provider errors, auth refresh behavior, or AG-UI error states |
| [Quality Guidelines](./quality-guidelines.md) | Before verification or commits |
| [Type Safety](./type-safety.md) | Editing TS API/mock files or structured JS data |

## Quality Check

Run from the monorepo root:

```powershell
npm run web:build
npm run web:lint
```

Known current state: `npm run web:lint` fails on pre-existing lint debt. Do not treat those existing errors as caused by unrelated migration or backend changes; fix only when the task scope includes frontend lint cleanup.
