# Backend Logging Guidelines

This spec covers application, middleware, deployment-relevant, and AG-UI logs.

## Logger Shape

- Use module loggers: `logger = logging.getLogger(__name__)`.
- Prefer structured, searchable messages with ids such as `task_id`, `plan_id`, `thread_id`, `user_id`, or route names.
- Use `exc_info=True` when stack traces are useful for unexpected exceptions.
- Avoid `print` in application code except temporary local debugging that is removed before commit.

## Log Levels

- `debug`: verbose adapter details, event payload diagnostics, local-only traces.
- `info`: lifecycle milestones such as service startup, checkpoint enabled, task accepted, plan saved.
- `warning`: degraded behavior that still allows the request to continue.
- `error`: failed operations requiring attention.

## Secrets

Never log:

- JWTs, refresh tokens, API keys, SMTP passwords, Redis/Postgres passwords.
- full environment files.
- raw signing material or keystore contents.

When logging URLs, consider whether credentials are embedded.

## AG-UI And Streaming

For streaming failures, include enough context to correlate frontend and backend:

- `thread_id`
- event type or node
- agent path (`v2`, REST/SSE legacy, etc.)
- whether the failure happened before first event, mid-stream, or during final persistence.

Do not log every token or full generated plan content at info level.

## Deployment Logs

Deployment scripts should fail with non-zero exit codes and clear messages. If a script catches an error to print diagnostics, it must rethrow or `exit 1` unless the failure is explicitly optional.
