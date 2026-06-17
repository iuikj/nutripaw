# Adapt Monorepo CD Workflows

## Goal

Make the existing tag-based release workflows work from the new monorepo without changing the proven deployment model from the previous repositories.

## Scope

- Keep tag trigger format: `v*.*.*`.
- Keep GHCR image names: `pet-food-api` and `pet-food-frontend`.
- Keep Android signing secrets and deployment secrets in the GitHub environment `pet-food`.
- Fix only monorepo adaptation issues found by the first test run:
  - GHCR image push denied from new repository token/package linkage.
  - Android background-runner AAR lookup assuming `apps/web/node_modules` even when npm workspaces hoist dependencies to root `node_modules`.

## Acceptance Criteria

- `cd-production.yml` builds and pushes API/frontend images using the configured GHCR credentials available to the release jobs.
- `build-android.yml` can find and copy `android-js-engine-release.aar` from either workspace-local or hoisted `node_modules`.
- Local verification commands pass for changed release wiring.
- A new `v*.*.*` tag triggers both workflows for an end-to-end GitHub Actions validation.
