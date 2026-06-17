# Frontend Asset Rules

This spec covers static assets, icon fonts, remote media, Android resources, and CSS asset shims in `apps/web`.

## Local Asset Ownership

- Product UI assets should live in `apps/web/src/assets`, `apps/web/public`, or the Android resource tree.
- Android launcher assets are copied from `apps/web/assets/IconKitchen-Output/android-res/res` in the APK workflow.
- Do not depend on remote image/icon URLs for packaged UI that must work offline or in APK builds.
- Keep generated asset output out of unrelated code changes unless the task is explicitly about assets.

## Icon Fonts And Libraries

- Reuse existing `lucide-react`, Material icon font, and UI primitive patterns.
- Do not add another icon system for a small number of icons.
- When replacing icon assets, update both web and Android resource copies if the launcher/app icon changes.

## CopilotKit v2 CSS Shim

`apps/web/vite.config.js` intentionally intercepts CopilotKit v2 `index.css` and injects it as runtime style.

Rules:

- Do not remove the shim in unrelated tasks.
- Use Node package resolution (`createRequire(...).resolve(...)`) instead of hardcoded `node_modules` paths.
- Keep both Vite plugin and optimizeDeps/esbuild plugin behavior aligned; dev and build need the same compatibility.
- If CopilotKit package structure changes, verify both `npm run web:dev` and `npm run web:build`.

Why this matters:

- Vite dependency pre-bundling can bypass normal Vite CSS plugins.
- Npm workspaces may hoist packages to the monorepo root.
- A hardcoded `apps/web/node_modules/...` path can pass locally and fail in CI.

## Android Packaged Assets

- `build-android.yml` copies Android app icons before Gradle.
- If asset generation changes directory names, update the workflow and docs together.
- Do not commit keystores, decoded signing files, or generated release APKs.

## Verification

Run:

```powershell
npm run web:build
```

For Android assets:

```powershell
npm --workspace apps/web run mobile:build
```

For package resolution changes, delete local assumptions by checking a clean CI-like install path or using `npm ci` from the relevant workspace.
