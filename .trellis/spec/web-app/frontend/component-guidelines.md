# Frontend Component Guidelines

## UI Primitive Pattern

Use existing primitives from `apps/web/src/components/ui/` before adding new base controls. `button.jsx` is the local pattern:

- Use `class-variance-authority` for variants.
- Use `cn` from `src/lib/utils.js` for class merging.
- Preserve accessibility state such as `aria-disabled`, `disabled`, and focus-visible styling.
- Prefer composition through props such as `render` when a primitive already supports it.

## Feature Components

- Keep feature components focused on rendering and interaction orchestration.
- Data fetching should go through hooks or context providers, not scattered raw `fetch` calls.
- Page components under `src/pages/` can compose providers, hooks, and feature components, but should not become API clients.

## Styling

- Tailwind CSS 4 utility classes are the default styling mechanism.
- Use tokens/classes already defined in `src/index.css` and existing UI primitives.
- Keep mobile and Capacitor constraints in mind; fixed controls should have stable dimensions and touch-friendly hit areas.

## Icons And Loading

- Prefer existing icon systems and `lucide-react`/Material icon usage already in the project.
- Use existing `Spinner` and loading state patterns from UI primitives before inventing new loaders.

## Avoid

- Do not export unrelated constants from component files unless the file already suppresses `react-refresh/only-export-components` for a good reason.
- Do not add remote image/icon URLs for packaged UI assets; commit assets under `src/assets/`, `public/`, or the Android resource tree as appropriate.
- Do not introduce another component library for one control.
