# Backend AG-UI / LangGraph Pitfalls

These are known failure patterns from the previous project, adapted to the monorepo.

## Pitfall: Context Not Passed To Runtime

Symptom:

- `runtime.context` is empty or `None` even though frontend forwarded context.

Cause:

- Adapter or LangGraph version mismatch; `context` may be accepted through `**kwargs`, so signature inspection can falsely decide not to pass it.

Prevention:

- Keep `DataclassAwareLangGraphAGUIAgent.get_stream_kwargs`.
- Add tests when changing adapter code.
- Verify a real `/langgraph` run receives expected context fields.

## Pitfall: Recursion Limit Not Inherited

Symptom:

- Deep graph run hits recursion limit even though the graph was compiled or wrapped with a higher default.

Cause:

- Adapter rebuilds config and does not inherit `graph.with_config(recursion_limit=...)`.

Prevention:

- Inject recursion limit in the adapter path.
- Preserve tests or manual checks for long plan generation.

## Pitfall: Non-Standard Message Roles After Interrupt

Symptom:

- Backend crashes when a replayed or interrupted run contains a role such as `reasoning`.

Cause:

- `ag_ui_langgraph` message conversion supports only standard roles.

Prevention:

- Filter AG-UI messages to standard roles before conversion.
- Do not persist frontend-only reasoning messages back as LangChain input messages.

## Pitfall: False Tool Warning Noise

Symptom:

- Warning similar to `OnToolEnd received non-ToolMessage output ('dict')` appears, but tool events still render correctly.

Cause:

- Adapter expectation does not match current tool output shape; standard tool events may have already been emitted.

Prevention:

- Keep the scoped logging filter in `agui_agent.py`.
- Do not turn this warning into broad exception swallowing.

## Pitfall: Shallow Clone Or Shared Config

Symptom:

- Context, recursion limit, or agent config leaks between runs.

Cause:

- Agent clone/config objects are shallow-copied or mutated in place.

Prevention:

- Treat per-run config as immutable inputs.
- Build run-specific config dictionaries inside the request path.
- Avoid module-level mutable state for thread-specific fields.

## Pitfall: Frontend Widget Drift

Symptom:

- Backend emits a new event or `view_type`, but frontend shows a generic or broken card.

Prevention:

- Update `.trellis/spec/web-app/frontend/agui-workflow.md` consumers in the same change.
- Search for the old/new `view_type` across `apps/web/src` and `services/api/src`.
