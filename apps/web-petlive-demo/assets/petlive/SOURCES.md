# PetLive Demo asset and component sources

All files listed here are packaged locally. The application does not hotlink these sources at runtime.

## Add Pet identity portraits and 3D character pose sets — OpenAI imagegen

Generated on 2026-07-14 with the built-in OpenAI `imagegen` workflow for this standalone Demo. The five realistic portraits are identity masters; each of the three new breeds has Natural, Playful, and Light Accessory two-pose character sets. Character sheets were generated on a flat chroma-key background, split into Hero/drawer pairs, and converted locally to transparent PNGs.

| Prepared portrait | Character assets | Demo identity |
| --- | --- | --- |
| `onboarding/peter-real-avatar.png` | existing `characters/peter-*.png` | Peter · Ragdoll |
| `onboarding/xiaojimao-real-avatar.png` | existing `characters/xiaojimao-*.png` | 小鸡毛 · Golden Retriever |
| `onboarding/british-shorthair-real-avatar.png` | `characters/british-shorthair-*.png` | British Shorthair |
| `onboarding/shiba-inu-real-avatar.png` | `characters/shiba-inu-*.png` | Shiba Inu |
| `onboarding/corgi-real-avatar.png` | `characters/corgi-*.png` | Pembroke Welsh Corgi |

Usage boundary: generated mock identities for the PetLive standalone Demo. Do not present them as photographs of real user-owned pets.

## Add Pet prepared portraits — Pexels

License verified 2026-07-14: https://www.pexels.com/license/

The files below were downloaded on 2026-07-14 as local, aspect-ratio-preserving 1200 px-wide copies. The Add Pet picker crops them only with CSS at render time.

| Local file | Dimensions | Pexels page | Photographer |
| --- | --- | --- | --- |
| `onboarding/ragdoll-alina-zahorulko-20155212.jpg` | 1200 × 900 | https://www.pexels.com/photo/a-beautiful-ragdoll-cat-portrait-20155212/ | Alina Zahorulko |
| `onboarding/ragdoll-rain-lu-15718620.jpg` | 1200 × 1600 | https://www.pexels.com/photo/portrait-of-a-ragdoll-cat-15718620/ | Rain Lü |
| `onboarding/ragdoll-amber-janssens-6856518.jpg` | 1200 × 1500 | https://www.pexels.com/photo/ragdoll-cat-with-shiny-blue-eyes-6856518/ | Amber Janssens |
| `onboarding/golden-gustavo-denuncio-26607800.jpg` | 1200 × 2133 | https://www.pexels.com/photo/portrait-of-golden-retriever-26607800/ | Gustavo Denuncio |
| `onboarding/golden-carlos-reyes-18106143.jpg` | 1200 × 1500 | https://www.pexels.com/photo/portrait-of-golden-retriever-18106143/ | Carlos Reyes |
| `onboarding/golden-mithul-varshan-2318990.jpg` | 1200 × 1728 | https://www.pexels.com/photo/portrait-of-a-golden-retriever-2318990/ | Mithul Varshan |

## Community photography — Pexels

License: https://www.pexels.com/license/

| Local file | Pexels page | Photographer | Demo placement |
| --- | --- | --- | --- |
| `community/freshcook-waiting-19086863.jpg` | https://www.pexels.com/photo/dog-sitting-by-table-in-kitchen-19086863/ | Amar Preciado | FreshCook waiting post |
| `community/cat-hydration-14553201.jpg` | https://www.pexels.com/photo/a-cat-drinking-water-from-stainless-bowl-14553201/ | Linny (Frosty) | Hydration post |
| `community/clean-bowl-8434618.jpg` | https://www.pexels.com/photo/close-up-shot-of-a-dog-eating-8434618/ | MART PRODUCTION | Meal / clean-bowl post |

## Owner avatar — UI Faces

- Local file: `profile/owner-avatar-108.jpg`
- Collection: https://uifaces.co/category/popular
- Direct source: https://mockmind-api.uifaces.co/content/human/108.jpg
- License guidance: https://uifaces.co/licenses
- Usage boundary: AI-generated mock identity approved for this standalone Demo only; do not reuse as a production user identity.

## Login background — Haikei

- Local file: `backgrounds/login-blob-scene.svg`
- Generator: https://app.haikei.app/?generator=blob-scene
- Project: https://haikei.app/
- Approved export: 900 × 600, background `#F5F1E6`, blobs `#D8E0D6`.

## Motion patterns — Motion Primitives

- Animated Number: https://motion-primitives.com/docs/animated-number
- Transition Panel: https://motion-primitives.com/docs/transition-panel
- Repository: https://github.com/ibelick/motion-primitives
- License: MIT, copyright (c) 2024 ibelick. See `THIRD_PARTY_NOTICES.md`.

The Demo adapts these interaction patterns into small local components backed by its existing `framer-motion` dependency. It does not install or hotlink Motion Primitives.

## Shenzhen stray-animal mock map — Leaflet

- Interactive map library: Leaflet 1.9.4, https://leafletjs.com/
- Repository: https://github.com/Leaflet/Leaflet
- License: BSD 2-Clause. See `THIRD_PARTY_NOTICES.md`.
- Basemap: locally authored PetLive SVG concept under `maps/shenzhen-community-map.svg`; it does not contain or request OpenStreetMap tiles.
- Data boundary: every marker, animal, update and coordinate is fictional and intentionally approximate. The Demo does not request device location or display a real rescue case.
