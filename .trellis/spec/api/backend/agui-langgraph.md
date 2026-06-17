# Backend AG-UI LangGraph Guidelines

This spec covers the backend AG-UI / LangGraph runtime in `services/api`.

## Runtime Path

- FastAPI app and `/langgraph` registration: `services/api/src/api/main.py`
- AG-UI adapter patch: `services/api/src/api/agui_agent.py`
- Current graph: `services/api/src/agent/v2/graph.py`
- Context schema: `services/api/src/agent/common/context.py`
- Business progress events: `services/api/src/agent/common/stream_events.py`
- V2 middleware: `services/api/src/agent/v2/middlewares/`
- Frontend consumers: `apps/web/src/pages/AGUIPlanRun.jsx`, `apps/web/src/hooks/useAGUIPlanRunner.js`, `apps/web/src/components/agui-plan/`

The public protocol path is `/langgraph`, without `/api/v1`.

## Adapter Responsibilities

`DataclassAwareLangGraphAGUIAgent` keeps compatibility with LangGraph 1.x and `ag_ui_langgraph`.

Preserve these responsibilities:

- Pass context into `astream_events` even when the underlying signature hides `context` behind `**kwargs`.
- Inject a default recursion limit because `ag_ui_langgraph` may rebuild config instead of inheriting graph defaults.
- Filter non-standard AG-UI message roles left after interruption or replay.
- Keep reasoning event metadata so frontend ownership mapping can use `rawEvent.metadata`.
- Silence known false-positive `OnToolEnd` warnings without hiding real application errors.

Do not replace this adapter with the upstream class unless every responsibility above has been revalidated.

## Context Contract

Business input should flow into LangGraph through `ContextV2` / runtime context, not ad hoc globals.

When adding context fields:

1. Add field to the context schema.
2. Map frontend contextual payload to the schema in the AG-UI adapter.
3. Read context through the existing runtime helper where possible.
4. Add or update tests around the graph/middleware code that consumes it.

Do not rely on `runtime.context` until the adapter path is confirmed to pass context for the current LangGraph version.

## Event Production Contract

There are two kinds of events:

- AG-UI standard events: text, reasoning, tool call, tool result, and state events produced by the adapter.
- Business custom events: domain progress emitted by `stream_events.py` and v2 middleware.

Rules:

- Do not duplicate AG-UI standard events as custom events just to make frontend rendering easier.
- Use custom events for business milestones that standard events do not express.
- Include stable ownership metadata such as `thread_id`, `subagent_id`, `week_number`, `node`, and `view_type` when the frontend needs grouping.
- Keep `detail.view_type` stable and documented when it drives widgets.

## View Type Contract

`detail.view_type` is a frontend/backend rendering contract.

When adding a new value:

- Add the backend producer or enum/source constant.
- Update frontend `widgetRegistry.js` if it needs a dedicated widget.
- Update presentation utilities when chips/labels depend on it.
- Add focused tests or a manual QA note showing a representative event.

## Checkpointing

`services/api/src/agent/v2/graph.py` owns checkpoint setup.

- `LANGGRAPH_CHECKPOINT_ENABLED` controls whether PostgreSQL checkpointing is enabled.
- Checkpointer setup must degrade safely when disabled or unsupported.
- Invocation config must include a stable `thread_id` for persistent runs.
- Do not create checkpoint tables through application code without understanding migration/permission implications.

## Quality Checks

Run from `services/api`:

```powershell
uv run python -m compileall -q src tests
uv run pytest tests/test_agui_agent.py -q
uv run pytest tests/test_progress_middleware.py -q
```

Also run frontend build or inspect frontend AG-UI consumers when changing event payloads:

```powershell
npm run web:build
```
