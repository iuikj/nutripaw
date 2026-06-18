# Frontend AG-UI Workflow Guidelines

This spec covers the detailed plan run UI and the frontend side of the AG-UI / LangGraph contract.

## Runtime Path

- Entry page: `apps/web/src/pages/AGUIPlanRun.jsx`
- Test page: `apps/web/src/pages/AGUITest.jsx`
- Runner hook: `apps/web/src/hooks/useAGUIPlanRunner.js`
- Event utilities: `apps/web/src/utils/aguiPlanEvents.js`
- Presentation labels: `apps/web/src/utils/eventPresentation.js`
- Timeline UI: `apps/web/src/components/agui-plan/`
- Widget registry: `apps/web/src/components/agui-plan/EventStream/widgetRegistry.js`

`VITE_AGUI_BASE_URL` points to the host root, not `/api/v1`. The page builds the protocol endpoint as `${VITE_AGUI_BASE_URL}/langgraph`.

## Entry Contract

Detailed plan generation starts from `apps/web/src/pages/CreatePlan.jsx` by writing `pending_agui_plan_payload` into `sessionStorage`, then navigating to `/planning/detailed`.

The pending payload must remain JSON-serializable and should contain only business input needed to start a run. `AGUIPlanRun.jsx` owns validation, cleanup, and user-facing error state for that handoff.

Rules:

- Remove `pending_agui_plan_payload` after a run is accepted or deliberately cancelled.
- Treat a missing or malformed payload as a recoverable UI error, not a crash.
- Keep route-level startup logic in `AGUIPlanRun.jsx`; keep event aggregation in `useAGUIPlanRunner.js`.

Flutter WebView bridge:

- `AGUIPlanRun.jsx` may run inside the Flutter Android WebView. In that mode,
  Flutter injects `localStorage.access_token`, `localStorage.refresh_token`, and
  `sessionStorage.pending_agui_plan_payload` before the detailed route loads.
- Web-to-Flutter callbacks go through optional
  `window.NutriPawBridge.postMessage(JSON.stringify({ type, payload, timestamp }))`.
  Supported bridge types are `started`, `completed`, `failed`, `cancelled`,
  `back`, and `navigate_summary`.
- `completed` / `navigate_summary` payloads must include a real backend
  `plan_id` or `id` when one exists. Do not send `threadId` as `plan_id`; the
  Flutter shell verifies backend state before native summary navigation.

## Agent And Context Contract

- Agent name comes from `VITE_AGUI_AGENT_NAME`, defaulting to `v2agent`.
- The frontend uses `createContextualHttpAgent(...)` to send contextual fields to the backend.
- Backend context injection is owned by `services/api/src/api/agui_agent.py` and `services/api/src/agent/v2`.
- Do not assume frontend `forwardedProps.config` alone is enough; verify backend `ContextV2` and adapter behavior when adding context fields.

When adding a field:

1. Add the frontend field in the run payload or contextual agent setup.
2. Add or confirm the backend `ContextV2` field.
3. Confirm the graph or middleware actually reads it.
4. Add focused backend/frontend checks when the field affects rendering or generation.

## Event Mapping

AG-UI standard events and backend custom progress events are normalized in `useAGUIPlanRunner.js` before rendering.

Stable rendering hints live in `detail.view_type`. New `view_type` values must be added in all relevant places:

- Backend event producer, usually under `services/api/src/agent/common/stream_events.py` or v2 middleware.
- Frontend `widgetRegistry.js` when the value needs a dedicated widget.
- Frontend presentation helpers if the event appears in labels, chips, or grouped detail views.
- Tests or manual QA notes for the expected visible behavior.

Do not infer durable business state from display text. Use event type, `detail.view_type`, `thread_id`, `subagent_id`, `week_number`, and structured detail fields.

## Timeline And Fanout UI

- `TimelineFeed` is the top-level event renderer.
- Nested detail views must use `disableNestedBlocks` where rendering another nested parallel block would recurse or duplicate buckets.
- `FanoutWeekStack` and `FanoutSubAgentStack` are compatibility entry points; preserve imports unless deliberately refactoring all callers.
- `PlanRunHeader` sits above stream content and should not be casually moved above modal/drawer z-index levels.

For streaming UI:

- Prefer append/update logic that is stable under partial events.
- Use stable ids for tool calls, messages, reasoning blocks, week cards, and subagent cards.
- Keep compact previews cheap on mobile; avoid expensive layout work per token.

## Standard Events Versus Custom Events

AG-UI standard events such as text, reasoning, tool call, tool result, and state snapshots are owned by the AG-UI adapter. The frontend should not require the backend to duplicate those as custom events just for rendering.

Custom events are for business milestones that AG-UI standard events do not express well, such as week dispatch, subagent lifecycle, phase markers, or plan board snapshots.

## Dark Mode And Layout

- Use Tailwind `dark:` variants for detailed plan pages.
- A translucent white layer in dark mode means "readability lift"; keep that semantic consistent.
- Keep fixed controls touch-friendly and avoid viewport-width font scaling.
- Preserve safe-area behavior for Capacitor screens; see `capacitor-guidelines.md`.

## Quality Checks

For AG-UI frontend work, run:

```powershell
npm run web:build
```

Also inspect:

- `/planning/detailed` with a valid pending payload.
- `/agui-test` when changing agent connection setup.
- Browser Network for `/langgraph` status and streaming behavior.

If event payloads change, check the backend AG-UI specs under `.trellis/spec/api/backend/`.
