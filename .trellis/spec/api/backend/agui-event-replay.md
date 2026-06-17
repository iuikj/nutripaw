# Backend AG-UI Event Replay And Redis Streams

This spec covers Redis Stream event replay for REST/SSE plan generation and any AG-UI-adjacent replay behavior.

## Current Redis Stream Path

- Event bus: `services/api/src/api/services/event_bus.py`
- Plan service publisher/subscriber: `services/api/src/api/services/plan_service.py`
- Progress event definitions: `services/api/src/agent/common/stream_events.py`

The current REST/SSE plan service uses per-task streams such as `plan:events:{task_id}`. AG-UI `/langgraph` streaming is a separate protocol path, but both paths share event semantics and plan-generation milestones.

## Key Schema

- Event stream key prefix: `plan:events:`
- Temporary plan key pattern: `temp_plan:{plan_id}`
- Verification/rate-limit Redis keys live in their own infrastructure modules and must not share plan stream prefixes.

Rules:

- Keep stream keys namespaced by task or plan id.
- Set TTLs for temporary data where the product does not require permanent storage.
- Avoid storing sensitive prompt, token, or secret material in Redis events.

## Replay Contract

Replay exists to let clients reconnect or subscribe from the beginning of a task.

Rules:

- Consumers must be able to start from the beginning for task detail/result recovery.
- Event payloads should be JSON-serializable.
- Include enough structured fields for frontend grouping without parsing message text.
- Completion and error events must be terminal and easy to distinguish.

## Cross-Protocol Boundary

Do not mix these concepts casually:

- REST/SSE task stream in `PlanService`.
- AG-UI standard stream at `/langgraph`.
- LangGraph checkpoint state for V2 graph runs.

If a task changes reconnect behavior, explicitly state which channel it affects and update frontend consumers accordingly.

## Tests

For event bus or plan-service replay changes, run focused tests around plan service and event bus behavior if available. At minimum:

```powershell
uv run python -m compileall -q src tests
uv run pytest --collect-only -q
```

When touching AG-UI event replay or checkpoint assumptions, also run:

```powershell
uv run pytest tests/test_agui_agent.py -q
uv run pytest tests/test_progress_middleware.py -q
```
