# AG-UI Nginx Deployment Contract

This spec covers routing for `/langgraph` through the monorepo deployment nginx.

## Files

- Nginx config: `deployment/nginx/nginx.conf`
- Production compose: `deployment/docker-compose.prod.yml`
- CD override: `deployment/docker-compose.cd.yml`
- Deployment script: `deployment/deploy-ghcr.sh`
- Frontend env: `VITE_AGUI_BASE_URL`

## Route Contract

The backend registers AG-UI at `/langgraph`, without `/api/v1`.

Nginx must include a dedicated location before the frontend SPA fallback:

```nginx
location ^~ /langgraph {
    proxy_pass http://fastapi_backend;
    proxy_http_version 1.1;
    proxy_buffering off;
    proxy_cache off;
    proxy_request_buffering off;
    proxy_set_header Connection '';
    proxy_set_header Cache-Control 'no-cache';
    chunked_transfer_encoding on;
    proxy_read_timeout 600s;
}
```

The `^~` prefix is intentional. It prevents `/langgraph` from falling through to `location /` and returning the frontend app.

## SSE Requirements

AG-UI is a streaming endpoint. Preserve:

- buffering off
- request buffering off
- cache off
- long read/send timeouts
- HTTP/1.1
- forwarded host/proto headers

Do not attach the normal API `limit_req` rules unless you have validated long-running streaming behavior. Business-level rate limiting is safer for plan generation.

## Frontend Env Coupling

`VITE_AGUI_BASE_URL` must point to the public host root. The frontend appends `/langgraph`.

Examples:

- Local compose: `http://localhost`
- Production IP/domain: `http://81.71.128.32` or the production domain

Do not set `VITE_AGUI_BASE_URL=http://host/api/v1`.

## Deployment Reload

After syncing `deployment/nginx/nginx.conf`, deployment must reload/recreate the nginx container so new locations take effect. `deployment/deploy-ghcr.sh` contains this operational knowledge; keep it aligned with this spec.

## Validation

After deployment:

```bash
curl -i http://<host>/health
curl -i http://<host>/docs
```

For `/langgraph`, validate with the frontend detailed plan page or an AG-UI-compatible request. A plain browser GET may not represent the real protocol.

Failure signatures:

- `/langgraph` returns `index.html`: nginx fallback captured the route.
- `/langgraph` 404: route missing in backend or wrong proxy path.
- Stream closes early: buffering/timeout/proxy headers are wrong.
