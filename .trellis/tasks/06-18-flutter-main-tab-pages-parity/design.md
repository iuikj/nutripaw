# Flutter main tab pages parity design

## Architecture and boundaries

- `apps/mobile` owns the route shell, feature pages, Riverpod ViewModels, and page-level state.
- `packages/mobile_api` owns REST endpoints, response envelopes, domain models returned to app code, and repository-style API methods. Generated DTOs stay behind this boundary.
- `packages/mobile_design_system` owns reusable NutriPaw UI wrappers and product cards. Main pages consume `NutriScaffold`, `NutriHeader`, `NutriBottomNav`, `NutriPetCard`, `NutriMealCard`, `NutriIngredientCard`, `NutriWeightRecordSheet`, `NutriPlanMealDetailSheet`, sheets, dialogs, skeletons, and toasts before adding page-local UI.
- Main tab route state is upgraded to `StatefulShellRoute.indexedStack` so Home, Calendar, Plan, Recipes, and Profile preserve scroll/navigation state across tab changes.

## Data flow and contracts

```text
Widget -> Feature ViewModel -> NutriPawApiClient/repository method -> RestClient DTO/envelope -> FastAPI
```

- Feature state files expose app/domain models or page view data, never raw DTOs.
- Pages render loading skeletons, empty states, error alerts, and data states from ViewModel state.
- Mutations use optimistic UI only where the web page does; failures roll back or refresh and surface a toast/inline alert.
- Route-critical identity uses URL path/query parameters. `extra` is allowed only for optional preview data.
- Detailed Create Plan generation hands off to the AG-UI WebView island at `/planning/detailed`; it does not introduce a native AG-UI renderer.

## Page parity scope

- Home: pet selector, date/calendar preview, meal cards, weight entry sheet, plan CTA, auth prompts, loading/error/empty states.
- Calendar: monthly calendar summary, date selection, todo CRUD sheet, completion/delete actions, manual export placeholder copy for deferred native calendar write.
- Recipes: saved plans and ingredient library tabs, search/category filters, ingredient sheet, plan apply/delete toasts.
- Create Plan: pet selection, requirements input, no-pet and auth preview states, AG-UI payload preparation, WebView handoff route.
- Plan Summary: route/query plan loading, generated plan sections, meal detail sheet, save/apply behavior, empty/error states.
- Profile: user card, pet cards/actions, theme/logout/delete dialogs, empty pets state.

## Compatibility and rollout

- Placeholder pages are replaced route-by-route, while `/login`, `/design-system`, `/planning`, and `/planning/detailed` continue to route.
- API methods should tolerate current backend envelope shape and optional/missing fields so early native pages can render with partial data or demo fallback state.
- Manual calendar export and legacy native generation internals remain explicitly deferred to their dedicated tasks.

## Rollback considerations

- Route-shell changes are the riskiest edit; keep bottom-nav item ordering and auth-prompt behavior covered by app tests.
- API surface expansion should be additive. If a generated REST client change breaks, revert generated files together with the source endpoint declarations.
- Feature pages should remain independently removable by route import if one route blocks validation.
