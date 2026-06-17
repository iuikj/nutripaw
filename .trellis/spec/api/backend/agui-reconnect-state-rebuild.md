# AG-UI Reconnect State Rebuild Contract

This spec covers reconnect/state-rebuild behavior for detailed plan generation.

## Scope

Read this when editing:

- `/langgraph` agent runs
- LangGraph checkpointing
- thread id / plan id behavior
- temporary plan confirmation
- frontend reconnect or "resume detailed run" flows

## Thread Identity

- Use a stable `thread_id` for any run that should be resumable.
- The frontend should treat `threadId` as a protocol identifier, not a visible business id.
- Backend graph invocation config must include `{"configurable": {"thread_id": ...}}` when checkpoint persistence is required.

## State Sources

Potential state sources:

- Live AG-UI stream events.
- LangGraph checkpoint state.
- Redis temporary plan data.
- PostgreSQL persisted plan/task state.

Do not assume these are interchangeable. If rebuilding UI state, document which source is authoritative for each field.

## Temporary Plan Confirmation

When a generated plan is stored temporarily before confirmation:

- Redis temporary plan data should have a TTL.
- Confirmation should move durable plan data into PostgreSQL.
- Confirmation should delete temporary Redis data after successful persistence.
- Failure should not leave the UI believing a plan is saved when persistence failed.

## Frontend Coupling

Frontend event aggregation expects structured event ownership:

- `thread_id`
- `subagent_id`
- `week_number`
- `detail.view_type`
- terminal completed/error status

Changing these fields requires updating `apps/web/src/hooks/useAGUIPlanRunner.js` and `apps/web/src/utils/aguiPlanEvents.js`.

## Known Limitation

The monorepo currently has both legacy REST/SSE task generation and AG-UI detailed generation paths. A reconnect fix for one path does not automatically fix the other. Name the path explicitly in PRDs, specs, and test notes.

## Verification

Run focused backend checks and inspect frontend detailed-run behavior:

```powershell
uv run pytest tests/test_agui_agent.py -q
uv run pytest tests/test_progress_middleware.py -q
npm run web:build
```
