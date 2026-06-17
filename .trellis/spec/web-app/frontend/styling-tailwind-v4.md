# Frontend Tailwind CSS v4 Styling

This app uses Tailwind CSS 4 with `@tailwindcss/vite`. Styling rules should preserve the current CSS-first setup in `apps/web/src/index.css`.

## Index CSS Order

Keep `src/index.css` organized so Tailwind v4 can parse it predictably:

1. Imports and Tailwind entry directives.
2. Theme tokens and CSS variables.
3. Base element rules.
4. Utility definitions.
5. Component-level compatibility patches.

Do not move token definitions into places where Tailwind cannot see them at build time.

## Tailwind v4 Rules

- Do not put `:root` or `.dark` token definitions inside `@layer base` unless existing local CSS already does that for a specific reason.
- Do not reintroduce `tailwindcss-animate`; the project uses `tw-animate-css`.
- Do not nest `@utility`.
- Do not put `@keyframes` inside `@theme`.
- Prefer modern focus styles over `outline-none`; preserve visible keyboard focus.
- Do not add a global unlayered `* { @apply border-border }` compatibility patch without verifying visual regressions.

## Token Naming

- Keep shadcn-style primitive tokens separate from product/business tokens.
- Reuse existing tokens before adding a new color, radius, shadow, or animation.
- When adding a token, search `src/index.css`, `src/components/ui`, and nearby feature components for existing equivalents.

## Component Styling

- UI primitives own generic variants and focus behavior.
- Feature components own feature-specific layout and composition.
- Page files may compose large sections, but repeated visual patterns should move into feature components.
- Do not style page sections as nested cards; reserve cards for repeated items, modals, or framed tool surfaces.

## Capacitor And Mobile Constraints

Tailwind v4 output must work inside Android WebView through Capacitor 8.

- Keep fixed-format controls dimensionally stable with explicit sizing, aspect ratios, or min/max constraints.
- Avoid layout that depends on hover-only affordances.
- Preserve safe-area and keyboard behavior; see `capacitor-guidelines.md`.

## Verification

Run:

```powershell
npm run web:build
```

For visual or token work, also inspect:

- light and dark mode
- desktop and mobile widths
- Capacitor Android when the change affects WebView-only behavior

When editing Tailwind/Vite integration, also read `asset-rules.md` because the CopilotKit CSS shim intentionally bypasses the normal CSS pipeline.
