# Design — PetLive standalone Demo

A locked design system for the standalone PetLive Demo. Every changed route reads this file before implementation. Preserve the product identity, deterministic local runtime, paired character artwork, Home health drawer, and smart receipt.

## Genre

Playful, at its quiet and exact end: warm, character-led, friendly, and consumer-facing without saturated novelty or decorative motion.

## Audience, use, and tone

- Audience: investor-demo viewers, product reviewers, and pet caregivers evaluating the concept.
- Primary use: select a pet, converse with its digital twin, and complete a context-correct Diet plan.
- Tone: warm, calm, tactile, precise, and Demo-safe.

## Macrostructure family

- Home: character-led hero, retaining the existing illustration and health-drawer interaction. The character is the visual proof; the CTA stays short and visible.
- Agent and Diet app pages: Workbench family. Agent is a conversation workspace, Setup is a form workbench, Preview is a live progress instrument, and Detailed is a chronological event rail.
- Result: Long Document family with recipe headings, rules, aligned ingredient rows, and the existing smart receipt as the visual anchor.

These routes share one system. Structural variety comes from the job each route performs, not from changing theme, typography, or CTA voice.

## Theme

- Paper: warm ivory `oklch(95.5% 0.012 85)`.
- Raised paper: `oklch(98.5% 0.008 85)`.
- Ink: moss-tinted charcoal `oklch(26.5% 0.015 150)`.
- Accent: restrained moss `oklch(52% 0.055 155)`.
- Supporting anchor: warm sand `oklch(69% 0.085 62)`.
- Focus: darker amber `oklch(56% 0.12 54)`.
- Status colours always pair colour with icon or text.

## Typography

- Display: Plus Jakarta Sans 800, roman. The family tops out at 800; `font-black` is mapped to that real loaded weight instead of synthesizing 900.
- Body: Geist Variable 400; UI emphasis uses 600 or 700.
- Data and receipt: Geist Variable with tabular numerals.
- Headings are never italic. Body copy stays at 16 px where it carries more than a short label.
- Display tracking: `-0.03em`; type scale uses a 1.25 ratio and no more than five visible sizes per route.

## Spacing and containment

- Use the 4-point named scale in `tokens.css`.
- Character artwork uses the named hero and drawer-edge drop shadows from `tokens.css`; do not add per-image shadow colours in page code.
- One meaningful containment layer per job. Use rules, alignment, typography, and negative space for subordinate structure.
- Product radii: 10 px controls, 12 px surfaces, 24 px only for the character hero. Pills are reserved for compact filters or status.
- Data rows use tabular numerals and stable right-aligned quantities.

## Motion

- Named easings: `--ease-out`, `--ease-in`, and `--ease-in-out`.
- Named durations: 120 ms, 220 ms, and 420 ms.
- Motion primitives: button press, streamed-state reveal, and functional progress. Avoid route-wide reveal choreography.
- Animate transform and opacity only, except the numeric progress width that directly conveys state.
- Reduced motion collapses spatial movement to an opacity change no longer than 150 ms; functional progress remains readable.

## Microinteractions and states

- Silent success when the changed state is already visible.
- Suggestions and typed messages share one send pipeline.
- Interactive controls cover default, hover (fine pointers only), focus-visible, active, disabled, loading/streaming, error/cancelled, and success/completed.
- Focus rings appear instantly and use `--color-focus`.
- Touch targets are at least 44 × 44 CSS pixels.

## CTA voice

- Primary: ink fill, raised-paper text, concise one-line verb label.
- Secondary: transparent or raised paper with a rule border.
- Only one primary action per route state. Result has one customization entry point; Detailed has one result action.

## Responsive contract

- Verify 320, 375, 414, and 768 px.
- `html` and `body` use `overflow-x: clip`.
- Clickable labels never wrap or truncate.
- Image-bearing grid tracks use `minmax(0, 1fr)` and children have `min-width: 0`.
- The composition stays mobile-width and centered at 768 px; no desktop shell is introduced.

## Per-page allowances

- Home may use the existing bundled character images. No generated or remote imagery.
- App pages use no decorative enrichment; function carries the page.
- Result may use receipt paper treatment and rules but no fake device or browser chrome.

## What pages must share

- Warm paper, ink, moss, sand, and rule roles.
- Plus Jakarta Sans display and Geist body/data roles.
- Compact primary CTA voice and instant focus treatment.
- The same spacing, radius, state, and reduced-motion contracts.

## Exports

`tokens.css` is the runtime source of truth.

### Tailwind v4 `@theme`

```css
@theme {
  --color-paper: var(--color-paper);
  --color-paper-raised: var(--color-paper-raised);
  --color-ink: var(--color-ink);
  --color-muted-ink: var(--color-muted);
  --color-rule-petlive: var(--color-rule);
  --color-moss: var(--color-moss);
  --color-moss-soft: var(--color-moss-soft);
  --color-sand: var(--color-sand);
  --color-sand-soft: var(--color-sand-soft);
  --font-display: var(--font-display);
  --font-body: var(--font-body);
  --font-data: var(--font-data);
  --radius-petlive-control: var(--radius-control);
  --radius-petlive-surface: var(--radius-surface);
  --radius-petlive-hero: var(--radius-hero);
}
```

### DTCG `tokens.json`

```json
{
  "$schema": "https://design-tokens.github.io/community-group/format/",
  "color": {
    "paper": { "$value": "oklch(95.5% 0.012 85)", "$type": "color" },
    "paper-raised": { "$value": "oklch(98.5% 0.008 85)", "$type": "color" },
    "ink": { "$value": "oklch(26.5% 0.015 150)", "$type": "color" },
    "accent": { "$value": "oklch(52% 0.055 155)", "$type": "color" },
    "focus": { "$value": "oklch(56% 0.12 54)", "$type": "color" }
  },
  "font": {
    "display": { "$value": "Plus Jakarta Sans, Geist Variable, sans-serif", "$type": "fontFamily" },
    "body": { "$value": "Geist Variable, sans-serif", "$type": "fontFamily" },
    "data": { "$value": "Geist Variable, monospace", "$type": "fontFamily" }
  },
  "space": {
    "sm": { "$value": "1rem", "$type": "dimension" },
    "md": { "$value": "1.5rem", "$type": "dimension" },
    "lg": { "$value": "2rem", "$type": "dimension" }
  },
  "duration": {
    "micro": { "$value": "120ms", "$type": "duration" },
    "short": { "$value": "220ms", "$type": "duration" },
    "long": { "$value": "420ms", "$type": "duration" }
  }
}
```

### shadcn/ui CSS variables

```css
:root {
  --background: oklch(95.5% 0.012 85);
  --foreground: oklch(26.5% 0.015 150);
  --card: oklch(98.5% 0.008 85);
  --card-foreground: oklch(26.5% 0.015 150);
  --primary: oklch(26.5% 0.015 150);
  --primary-foreground: oklch(98.5% 0.008 85);
  --secondary: oklch(90.5% 0.025 150);
  --secondary-foreground: oklch(26.5% 0.015 150);
  --muted: oklch(93% 0.016 82);
  --muted-foreground: oklch(46% 0.014 82);
  --border: oklch(84.5% 0.018 78);
  --input: oklch(84.5% 0.018 78);
  --ring: oklch(56% 0.12 54);
  --radius: 0.75rem;
}
```
