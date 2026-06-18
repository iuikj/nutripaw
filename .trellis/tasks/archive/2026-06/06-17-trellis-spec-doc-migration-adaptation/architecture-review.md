# NutriPaw Monorepo Architecture Review

Date: 2026-06-17

## Executive Summary

The migration to the NutriPaw monorepo is a net improvement over the old `E:/Graduate` split layout. The current repository has clearer package boundaries, one tag-driven release flow, one deployment root, package-scoped Trellis specs, and a consistent product identity: `宠膳师 / NutriPaw`.

I do not recommend introducing Nx/Turborepo or a broad shared-package refactor right now. The useful optimizations are smaller and more operational: clarify npm lockfile ownership, generate frontend API types from backend OpenAPI when contract drift becomes painful, and keep deployment secrets/environments synchronized after the repository rename.

## Current Shape

- `apps/web`: Vite + React + Capacitor app, AG-UI client defaults to `v2agent`.
- `services/api`: FastAPI + LangGraph backend. Runtime default is V2 via `settings.diet_plan_agent_version = "v2"` and `/langgraph`.
- `deployment`: root-owned Docker Compose, nginx, GHCR deploy and rollback scripts.
- `.github/workflows`: tag-triggered CD and APK workflows using one monorepo release tag, starting at `v0.0.1`.
- `.trellis/spec`: package-scoped frontend/backend rules plus shared thinking guides.
- Product/release identity:
  - display name: `宠膳师`
  - English/technical brand: `NutriPaw`
  - slug/repository target: `nutripaw`
  - Android app id: `com.nutripaw.app`
  - GHCR images: `nutripaw-api`, `nutripaw-web`
  - GitHub environment: `nutripaw-production`

Diagram source: `monorepo-architecture.mmd`; exported SVG: `monorepo-architecture.svg`.

## Compared With The Old Project

Old `E:/Graduate` mixed several concerns:

- `frontend/web-app` was its own app/repo shape.
- `pet_food_backend/pet-food` was its own backend/deployment shape.
- Root `E:/Graduate` also contained thesis, DOCX, paper, output, cache, and agent/runtime material.
- Release knowledge was split across frontend/backend/deployment documents and old dual-repository assumptions.

Current monorepo improvements:

- One source tree now owns frontend, backend, deployment, workflows, and Trellis specs.
- One tag can trigger both GHCR image publication and APK packaging.
- Current deployment docs can refer to root `deployment/` rather than backend-local deployment copies.
- Package boundaries are discoverable through `.trellis/config.yaml` and `get_context.py --mode packages`.

## Optimization Backlog

### P0: Fix Current Documentation Drift

Status: done in this task.

- Backend architecture docs still described V1 as current, but runtime defaults to V2 and `/langgraph` registers `v2agent`.
- The docs now need to present V2 as the active AG-UI runtime and V1/V0 as reference or fallback architectures.

### P1: Decide NPM Lockfile Ownership

Current state:

- Root has `package-lock.json` with `workspaces: ["apps/web"]`.
- `apps/web` also has its own `package-lock.json`.
- Android workflow installs from `apps/web` and caches `apps/web/package-lock.json`.
- Frontend Docker build context is `./apps/web`, so it can only see the package-local lockfile.

Recommendation:

- Short term: keep both until the Docker/workflow path is changed, because the current CD/APK flow is working.
- Long term: choose one source of truth. For a monorepo, prefer the root lockfile and change frontend Docker/CI to install with workspace-aware root context, or explicitly document that `apps/web` is intentionally an independently locked workspace.

Why it matters:

- Two lockfiles can diverge silently.
- The recent Android AAR issue already showed that `node_modules` may be workspace-hoisted.

### P1: Align Dev And Production Infrastructure Defaults

Current state:

- `deployment/docker-compose.dev.yml` and `deployment/docker-compose.prod.yml` both use PostgreSQL 17.
- Development and production database/user defaults now use `nutripaw`.
- `services/api/.env.example`, deployment examples, MinIO defaults, and tests use `nutripaw-bucket`.

Recommendation:

- Treat this as aligned for new environments.
- For existing local or production data, plan an explicit database/user/bucket migration instead of deleting volumes.

### P1: Make API Contract Sharing A Monorepo Benefit

Current state:

- Backend contracts live in Pydantic models/OpenAPI.
- Frontend API wrappers and TS types are manually maintained under `apps/web/src/api`.

Recommendation:

- Add generated OpenAPI types/client later, either under `apps/web/src/api/generated` or a small `packages/api-client`.
- Keep the handwritten ergonomic wrapper layer on top if it is useful for auth refresh and display-specific error mapping.

Trigger:

- Do this when a backend response change causes frontend drift, or before adding many new endpoints.

### P1: Clarify Deployment Ownership Boundaries

Current state:

- Root `deployment/` owns Compose, nginx, and server scripts.
- `services/api/deployment/entrypoint.sh` is still inside the API package because the API Docker image copies it to `/app/deployment/entrypoint.sh`.

Recommendation:

- Keep this split for now.
- Document the naming distinction as "root deployment orchestration" versus "API image runtime entrypoint".
- Consider moving API-only runtime scripts to `services/api/docker/` in a later low-risk cleanup.

### P2: Centralize Version And Brand Metadata

Current state:

- Root package, frontend package, backend package, and package lock metadata are reset to `0.0.1`.
- Release workflows sync backend/frontend/Android versions from the tag.
- Brand naming is now consistent across app metadata, package metadata, docs, workflows, deployment names, tests, and Trellis specs.

Recommendation:

- Keep `services/api/scripts/sync-version.sh` for the `v0.0.1` release.
- Later, consider moving release metadata tooling to a root-owned script so the monorepo root is the obvious release control surface.

### P2: Container And Workflow Hardening

Candidates:

- Investigate the frontend container healthcheck that was reported unhealthy in the archived CD/APK task.
- Consider API image size reduction if first pulls remain slow even through `ghcr.1ms.run`.
- Remove temporary debug logging in CD once deployment secrets/host setup is stable.
- Replace hardcoded fallback IPs with GitHub environment variables or a domain once production DNS is ready.

## Not Recommended Now

- Do not add Nx/Turborepo only for one frontend package and one Python service.
- Do not create a shared JS/Python package until there is a clear shared contract or generated client boundary.
- Do not introduce another broad rename in the same release after `NutriPaw` lands; repository, GHCR package, Android install identity, and secrets all need stable validation.
- Do not move deployment scripts while CD/APK stabilization is still fresh unless a specific failure requires it.

## Product Naming Decision

Adopted product name:

- Chinese display name: `宠膳师`
- English brand / slug: `NutriPaw`
- Positioning: AI pet diet planning assistant

Why:

- `宠膳师` is short, readable, and directly communicates pet diet planning.
- `NutriPaw` works as an international technical slug and is less generic than `pet-food`.
- The pair supports a Chinese-first app experience while keeping clean package, domain, and image naming options.

Applied naming map:

| Surface | Value |
| --- | --- |
| App display name | `宠膳师` |
| English brand | `NutriPaw` |
| Repository slug | `nutripaw` |
| Root package name | `nutripaw` |
| API package/project | `nutripaw-api` |
| GHCR images | `nutripaw-api`, `nutripaw-web` |
| Android app ID | `com.nutripaw.app` |
| GitHub environment | `nutripaw-production` |

Shortlist alternatives:

| Name | Fit | Tradeoff |
| --- | --- | --- |
| `宠膳师 / NutriPaw` | Best overall recommendation | Needs one brand-alignment release to apply everywhere |
| `PawPlan AI` | Good international-first name | Less natural in Chinese UI |
| `爪膳` | Very short and distinctive | Slightly abstract |
| `MealPaw` | Friendly and app-like | Weaker nutrition/professional signal |
| `PetDiet AI` | Clear and searchable | Generic, less ownable |

Trademark/domain checks were not performed in this task.

## Remaining Release Validation

- GitHub repository rename is done: `iuikj/nutripaw`.
- `v0.0.1` workflow validation is partially complete: `Build Android APK` passed, while `CD Production` reached GHCR login and failed because the `nutripaw-production` environment currently has no GHCR/server secrets configured.
- Configure the `nutripaw-production` GitHub environment with deployment, GHCR, Android signing, and Vite variables/secrets before rerunning CD.
- Rename the local folder to `E:/nutripaw` after remote validation so the active workspace does not move underneath unfinished commands.
