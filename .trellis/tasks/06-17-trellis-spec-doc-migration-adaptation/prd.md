# Migrate reusable Trellis specs and docs

## Goal

Migrate the reusable Trellis specs and related product documentation from `E:/Graduate` into this monorepo, adapting them to the current package layout, workflows, and release facts.

## Requirements

- Preserve current monorepo package boundaries:
  - frontend package: `web-app` at `apps/web`
  - backend package: `api` at `services/api`
- Add or merge frontend specs for AG-UI, Tailwind CSS v4, Capacitor/Android, Vite build-time env, assets, and frontend error handling.
- Add or merge backend specs for AG-UI/LangGraph, AG-UI pitfalls, event replay/reconnect behavior, nginx deployment, database, error handling, logging, and release tagging.
- Merge reusable shared-guide knowledge from the old project, especially the file move/rename/archive reference-check rule.
- Migrate only product-relevant documentation from the old frontend/backend/deployment docs; do not migrate thesis, DOCX, paper, resume, cache, or historical task artifacts.
- Rewrite old dual-repository release guidance into the current single monorepo tag-based flow.
- Review the current monorepo architecture against the old split frontend/backend project and document practical optimization candidates.
- Adopt the productized naming direction `宠膳师 / NutriPaw` and apply it across the project.
- Rename technical slugs from `pet-food`/`petfood` where safe to `nutripaw`.
- Update local and remote repository naming to `nutripaw`.
- Update release, CD, and APK workflow naming/contracts for `v0.0.1`.
- Incorporate the just-archived CD/APK workflow lessons:
  - GHCR pushes use the `nutripaw-production` GitHub environment and GHCR credentials.
  - Android workflow supports workspace-hoisted `@capacitor/background-runner` AAR lookup.
  - Committed Android Gradle properties must not include machine-specific `org.gradle.java.home`.

## Acceptance Criteria

- [x] New or updated specs are present under `.trellis/spec/web-app/frontend/` and `.trellis/spec/api/backend/`.
- [x] Frontend and backend spec `index.md` files link the newly migrated specs.
- [x] Shared guide index includes the file move/rename/archive reference-check rule.
- [x] Product-relevant docs from old deployment/frontend archives are migrated or summarized under current monorepo paths.
- [x] Migrated docs use current paths, commands, workflow names, and package names.
- [x] Architecture review report exists and distinguishes immediate documentation fixes from later structural optimization tasks.
- [x] Product naming recommendation exists, including display name, technical slug, and future rename scope.
- [x] `宠膳师 / NutriPaw` naming is applied to app metadata, package metadata, docs, workflows, deployment names, and Trellis specs.
- [x] Version metadata is reset/synchronized to `0.0.1`, and release tag/workflow guidance uses `v0.0.1`.
- [x] Local tests and build checks pass or have documented known exceptions.
- [x] GitHub workflows were triggered for `v0.0.1`: Android APK passed; CD was inspected and skipped after GHCR login failed because `nutripaw-production` environment secrets are not configured.
- [x] Remote repository is renamed to `nutripaw`, and local remote URL is updated accordingly.
- [x] No thesis/paper/DOCX/resume material is added to this monorepo Trellis spec set.
- [x] `python ./.trellis/scripts/get_context.py --mode packages` still reports the expected package spec layers.
- [x] `git diff --check` passes.

## Technical Approach

Use selective adaptation rather than wholesale copy. The old project contains both durable product knowledge and stale repository-shape assumptions. Durable rules should become current monorepo specs; stale dual-repo or WIP warnings should be removed or rewritten.

## Decision (ADR-lite)

**Context**: The old `E:/Graduate` tree mixed product frontend/backend repos, Trellis tasks/specs, thesis material, and many historical artifacts. The current repository is a clean product monorepo.

**Decision**: Migrate durable engineering conventions into `.trellis/spec/` and current product docs into `docs`/`deployment` subtrees. Do not import old tasks, workspace journals, thesis specs, or Trellis runtime files.

**Consequences**: The monorepo keeps useful hard-earned rules while avoiding obsolete paths and accidental history clutter. Some old long-form docs will become concise, current checklists instead of byte-for-byte copies.

## Out of Scope

- Migrating old Trellis task archives, journals, or scripts.
- Migrating thesis/paper/DOCX/resume assets.
- Changing application code, workflows, package versions, or deployment behavior.
- Fixing frontend lint debt or backend integration tests.
- Creating commits or pushing changes unless explicitly requested.

## Technical Notes

- Current package map comes from `.trellis/config.yaml`.
- Current release task reference: `.trellis/tasks/archive/2026-06/06-16-monorepo-cd-workflow-adaptation/session-report.md`.
- Old monorepo init reference: `E:/Graduate/.trellis/tasks/06-16-pet-food-monorepo-init/prd.md`.
- Old frontend spec source: `E:/Graduate/.trellis/spec/frontend/frontend/`.
- Old backend spec source: `E:/Graduate/.trellis/spec/pet-food/backend/`.
- Current frontend spec target: `.trellis/spec/web-app/frontend/`.
- Current backend spec target: `.trellis/spec/api/backend/`.
