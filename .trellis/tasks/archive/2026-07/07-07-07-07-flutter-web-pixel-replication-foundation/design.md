# Flutter Web pixel replication foundation design

## Boundary

This task owns the first reusable pixel-replication foundation slice for the Flutter Android client. It touches Web code only to seed and capture comparable baseline screenshots. Product behavior should remain unchanged outside screenshot fixtures and explicit parity variants.

Primary implementation packages:

- `apps/mobile` for app-level routes, providers, screenshot harnesses, and page composition.
- `packages/mobile_design_system` for reusable WebParity visual variants.
- `apps/web` for deterministic Web capture seed/setup.

## Architecture

### Parity fixture

Add a screenshot-only fixture path that can be injected into tests/capture flows. It should provide fixed date, pet identity, plan/meal data, auth context, and selected routes without forcing production demo data to always match the visual test state.

The fixture must be explicit at capture time. Normal app routes continue to use existing providers and demo/API behavior unless the test/capture harness overrides them.

### Web baseline capture

The Web capture should set the same fixture state before capturing each surface. The capture artifact is the Web Baseline for this task, not the older 06-20 or 06-24 comparison image.

Outputs live under this task:

- `screenshots/web/home-initial.png`
- `screenshots/web/calendar-initial.png`
- `screenshots/web/recipes-ingredient-sheet.png`
- `screenshots/web/auth-drawer.png`

### Flutter fallback capture

The Flutter capture uses widget-test screenshots at `390x844`, with real CJK and Material icon fonts. These are Fallback Evidence, not Android-native release proof.

Outputs mirror Web names under `screenshots/flutter/`.

### WebParity variants

Implement WebParity as explicit variants or modes, not global default rewrites. The foundation slice should make the following reusable contracts available:

- WebParity shell/header/bottom nav mode for fixed mobile layout and icon-forward nav.
- WebParity card/button/input/segmented variants for Web tokenized geometry.
- WebParity sheet/drawer frame that covers shell nav, owns safe area, and supports sticky footers.
- Compact field mode for dense ingredient grids.

Pages should opt into the variants only where this task's four foundation screenshots need them.

## Data Flow

```text
Parity fixture seed
  -> Web local/mock state setup
  -> Web capture PNGs

Parity fixture seed
  -> Flutter provider/test overrides
  -> Flutter widget-test capture PNGs

Web PNG + Flutter PNG
  -> comparison generator
  -> visual-review.md
```

## Visual Gate

The gate is geometric and token-based:

- Primary component bounds should align within `3-6px` after fixture parity.
- Radius should align within `2px`.
- Font sizes should align within `1px`; font glyphs may differ between browser and Flutter.
- Colors should use exact Web token values where known.
- Sheets must not reveal the shell bottom nav.
- Captures must not emit `RenderFlex overflowed`.

## Compatibility

- Existing app tests should keep passing.
- Existing NutriPaw primitives remain available.
- WebParity variants may become the preferred path for later pixel-replication tasks, but this slice should not force unrelated routes to migrate.

## Risks

- Shared shell and sheet changes can affect every tab route.
- Fixture injection can accidentally leak into production demo behavior if not kept explicit.
- Browser/Flutter text rendering will not be byte-for-byte identical.
- Web capture may need local dev server or mock state repair before screenshots can be generated.
