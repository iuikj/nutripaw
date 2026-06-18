# Trellis Spec And Docs Migration Report

Date: 2026-06-17

## Sources Reviewed

- `E:/Graduate/.trellis/spec/frontend/frontend/`
- `E:/Graduate/.trellis/spec/pet-food/backend/`
- `E:/Graduate/.trellis/spec/frontend/backend/`
- `E:/Graduate/.trellis/spec/guides/`
- `E:/Graduate/.trellis/tasks/06-16-pet-food-monorepo-init/prd.md`
- `.trellis/tasks/archive/2026-06/06-16-monorepo-cd-workflow-adaptation/session-report.md`
- old frontend/backend/deployment docs under `E:/Graduate/frontend` and `E:/Graduate/pet_food_backend/pet-food`

## Migrated Frontend Specs

Target: `.trellis/spec/web-app/frontend/`

- `agui-workflow.md`: adapted from old AG-UI frontend spec to current `apps/web` paths and `/planning/detailed` route.
- `styling-tailwind-v4.md`: adapted Tailwind v4 rules for current `@tailwindcss/vite` setup.
- `capacitor-guidelines.md`: merged old Capacitor lessons with current APK workflow failures and fixes.
- `vite-build-time-env.md`: rewrote build-time env contract for monorepo Docker/compose/GitHub Actions/APK flows.
- `asset-rules.md`: adapted asset and CopilotKit CSS shim rules for npm workspace hoisting.
- `error-handling.md`: migrated old frontend error-handling contract into current API/client/provider shape.
- `index.md`: updated to link the new specs.

## Migrated Backend Specs

Target: `.trellis/spec/api/backend/`

- `agui-langgraph.md`: adapted old backend AG-UI/LangGraph rules to current `services/api` runtime.
- `agui-pitfalls.md`: preserved known adapter/context/recursion/reasoning/tool warning pitfalls.
- `agui-event-replay.md`: adapted Redis Stream replay guidance and separated REST/SSE from AG-UI protocol.
- `agui-reconnect-state-rebuild.md`: adapted thread/checkpoint/temp-plan reconnect guidance.
- `agui-nginx-deployment.md`: adapted `/langgraph` nginx deployment contract to current `deployment/nginx/nginx.conf`.
- `database-guidelines.md`: migrated PostgreSQL/Alembic/Redis/MinIO guidance.
- `error-handling.md`: migrated structured HTTP error envelope rules.
- `logging-guidelines.md`: migrated logging conventions and streaming diagnostics.
- `release-tagging.md`: rewrote old dual-repo release tagging contract into current single-monorepo tag flow.
- `index.md`: updated to link the new specs.

## Migrated Shared Guide Knowledge

Target: `.trellis/spec/guides/index.md`

- Added the old project's file move/rename/archive reference-check rule.
- Adapted commands from `grep` to `rg`, matching this project's preferred tooling.

## Migrated Product Docs

- `deployment/docs/APK_BUILD_GUIDE.md`: current monorepo APK workflow, signing, local builds, known CI failures.
- `deployment/docs/OPERATIONS_GUIDE.md`: release, server layout, health checks, rollback, env updates, GHCR mirror behavior.
- `deployment/docs/TROUBLESHOOTING.md`: compose path, nginx `/langgraph`, Vite env, GHCR permission, slow pulls, Android AAR, Java home, mobile local networking.
- `apps/web/docs/archive/mobile-network-troubleshooting.md`: current Capacitor local network debugging note.

## Explicitly Not Migrated

- Old `.trellis/tasks/` archives and active thesis/docx tasks.
- Old `.trellis/workspace/` journals and handoff notes.
- Trellis scripts/runtime files from `E:/Graduate`.
- `E:/Graduate/.trellis/spec/paper/*`.
- Thesis writing and diagram guides.
- Resume, docx batch, paper, defense, output, cache, and generated artifact docs.
- Old `frontend/backend` spec layer, because it existed only to prevent package-boundary confusion in the split-repo layout.

## Important Adaptations

- Paths changed from `frontend/web-app` to `apps/web`.
- Paths changed from `pet_food_backend/pet-food` to `services/api`.
- Release docs changed from dual-repository tag order to one monorepo tag `v*.*.*`.
- GitHub Actions docs now use the `nutripaw-production` environment and GHCR credentials.
- Android docs now include workspace-hoisted AAR lookup and the no-committed-local-Java-home rule.
- Nginx docs now treat `/langgraph` as a top-level streaming route outside `/api/v1`.

## Residual Follow-ups

- Frontend container healthcheck was noted as unhealthy in the CD adaptation report even while nginx/API worked. Investigate in a separate task if container health status becomes operationally important.
- Some old long-form deployment docs contain historical cloud setup detail that may still be useful, but they need deliberate editing before migration to avoid stale IP/path/security advice.
- Architecture follow-up is captured in `architecture-review.md`, including npm lockfile ownership, API contract generation, NutriPaw naming, and release validation.
