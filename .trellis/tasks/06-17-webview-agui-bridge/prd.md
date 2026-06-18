# AG-UI WebView bridge for Flutter

## Goal

Embed the existing AG-UI detailed plan generation experience as a trusted WebView island inside the Flutter Android app.

## Requirements

- Use `webview_flutter` for the embedded page.
- Limit WebView navigation to trusted origins.
- Before opening the WebView, inject:
  - `localStorage.access_token`
  - `localStorage.refresh_token`
  - `sessionStorage.pending_agui_plan_payload`
- Provide a JS channel for WebView-to-Flutter callbacks:
  - completed
  - failed
  - cancelled/back
  - navigate to plan summary
- After completion, Flutter must refresh/confirm backend state instead of trusting WebView-only state.
- Keep WebView bridge code isolated from normal native Flutter pages.
- Document the bridge contract so the future native AG-UI migration has a clear replacement point.

## Acceptance Criteria

- [ ] Flutter can open the detailed plan WebView with valid token and payload injection.
- [ ] The existing web page can start the AG-UI run from injected payload.
- [ ] Flutter receives completion/error/back callbacks.
- [ ] Flutter reloads plan/task state after WebView completion.
- [ ] Navigation to untrusted origins is blocked.

## Out of Scope

- Native Flutter AG-UI timeline/fanout/tool widgets.
- General-purpose full-app WebView shell.

## Technical Notes

- Existing web entry: `apps/web/src/pages/AGUIPlanRun.jsx`.
- Existing route: `/planning/detailed`.
- Existing AG-UI endpoint: `/langgraph`.
- Existing handoff storage key: `pending_agui_plan_payload`.
