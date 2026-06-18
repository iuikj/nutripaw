# AG-UI WebView Bridge Contract

This folder is the replacement boundary for the temporary detailed-plan WebView.
Native Flutter AG-UI migration should replace this bridge without moving its
behavior into ordinary plan pages.

## Flutter -> Web

`AguiWebViewPage` opens the trusted AG-UI web origin from
`NUTRIPAW_AGUI_BASE_URL` and injects browser storage before loading
`/planning/detailed`:

- `localStorage.access_token`
- `localStorage.refresh_token`
- `sessionStorage.pending_agui_plan_payload`

The pending payload matches the web `CreatePlan.jsx` handoff shape:

```json
{
  "pet_information": {
    "pet_type": "dog",
    "pet_breed": "Shiba",
    "pet_age": 24,
    "pet_weight": 8.5,
    "health_status": "healthy",
    "special_requirements": "avoid beef",
    "allergens": ["beef"],
    "health_issues": []
  },
  "pet_id": "pet-id",
  "pet_name": "Momo",
  "special_requirements": "avoid beef"
}
```

## Web -> Flutter

The WebView exposes a JavaScript channel named `NutriPawBridge`. Messages are
JSON objects with `type`, `payload`, and `timestamp`.

Supported message types:

- `started`
- `completed`
- `failed`
- `cancelled`
- `back`
- `navigate_summary`

For `completed` and `navigate_summary`, `payload.plan_id` must be a backend plan
id. Flutter calls the REST API to reload that plan before marking the native
plan shell complete or routing to `/plan/summary?planId=...`.

## Trust Boundary

Top-level WebView navigation is limited to the configured AG-UI origin. External
origins are blocked by the Flutter navigation delegate.
