# Pet Food Monorepo

This context records shared product and visual-parity language used by the Web and Flutter mobile clients.

## Language

**Web Pixel Replication**:
Flutter UI work that uses the Web mobile UI as the visual source of truth for layout, tokens, density, and component geometry.
_Avoid_: Pixel-perfect equality, native redesign

**Parity Fixture**:
A screenshot-only fixed app state used to make Web and Flutter captures comparable.
_Avoid_: Production demo data, mock backend truth

**Web Baseline**:
The Web screenshot captured from a Parity Fixture and used as the visual reference for a Flutter surface.
_Avoid_: Old audit image when the state no longer matches

**Current Flutter Evidence**:
The Flutter screenshot captured from the same Parity Fixture for comparison against a Web Baseline.
_Avoid_: Android proof when captured by widget tests

**Fallback Evidence**:
Widget-test Flutter screenshots used when no Android device or emulator is available.
_Avoid_: Release-grade Android screenshot

## Relationships

- A **Parity Fixture** produces one **Web Baseline** and one **Current Flutter Evidence** screenshot for each reviewed surface.
- **Web Pixel Replication** compares **Current Flutter Evidence** against the matching **Web Baseline**.
- **Fallback Evidence** can support implementation review, but it does not replace Android device evidence for final release claims.

## Example dialogue

> **Dev:** "Can we call the Flutter Home screen pixel matched?"
> **Domain expert:** "Only if its **Current Flutter Evidence** uses the same **Parity Fixture** as the **Web Baseline** and the visual review records the remaining geometric drift."

## Flagged ambiguities

- "Pixel-level" does not mean raw pixel equality across browser and Flutter renderers. In this project it means **Web Pixel Replication** with fixed fixture state, exact visual tokens where possible, and documented geometric tolerance.
