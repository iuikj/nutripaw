# Flutter main tab pages parity checklist

## Home `/`

- Web source: `apps/web/src/pages/HomePage.jsx`.
- Web hooks/providers: `usePets`, `useMeals`, `useWeights`, `usePlanGeneration`, `useUser`, `useAuthEntry`.
- Flutter target: `apps/mobile/lib/features/home/` with `HomePage`, `HomeState`, and `HomeViewModel`.
- API/repository: pets, meals by date/today, monthly calendar preview, weight record, optimistic meal completion with rollback/refresh.
- Interactions: pet selector sheet, weight record sheet, meal detail sheet, plan CTA, auth prompts, meal completion toast.
- Layout/states: safe-area header, selected pet summary, date preview, meal cards, plan CTA, skeleton, empty pet/no-plan/meal-empty states, inline errors.

## Calendar `/calendar`

- Web source: `apps/web/src/pages/CalendarPage.jsx`.
- Web hooks/providers: `usePets`, `calendarApi`, `todosApi`.
- Flutter target: `apps/mobile/lib/features/calendar/` with `CalendarPage`, `CalendarState`, and `CalendarViewModel`.
- API/repository: monthly calendar, todo list/create/update/delete/complete/uncomplete.
- Interactions: month/date selection, todo form sheet, completion checkbox, delete confirm, export/import entry with native calendar write marked deferred.
- Layout/states: monthly grid/summary, selected-day dashboard, todo list, first-load skeleton, empty todo copy, mutation toasts.

## Recipes `/recipes`

- Web source: `apps/web/src/pages/RecipesPage.jsx`.
- Web hooks/providers: `usePets`, `useIngredients`, `plansApi`.
- Flutter target: `apps/mobile/lib/features/recipes/` with `RecipesPage`, `RecipesState`, and `RecipesViewModel`.
- API/repository: saved plans, apply plan, delete plan, ingredient list/filter/create/update/delete.
- Interactions: saved plan/ingredient tabs, filters, ingredient sheet, plan detail/summary route, create plan route, mutation toasts.
- Layout/states: tabs, grouped plans, ingredient cards, filter controls, skeleton, empty saved plan, empty/no-search ingredients, inline errors.

## Create Plan `/plan/create`

- Web source: `apps/web/src/pages/CreatePlan.jsx`.
- Web hooks/providers: `usePets`, `useUser`, `useAuthEntry`, `petsApi.getPet`.
- Flutter target: `apps/mobile/lib/features/plan_create/` with `CreatePlanPage`, `CreatePlanState`, and `CreatePlanViewModel`.
- API/repository: pets plus detailed pet hydration for AG-UI payload preparation.
- Interactions: pet selection, requirements input, preview auth prompt, detailed AG-UI WebView handoff to `/planning/detailed`, fallback legacy route to `/planning`.
- Layout/states: selected pet cards, no-pet state, requirements field, fixed action area, skeleton, preparation error.

## Plan Summary `/plan/summary`

- Web source: `apps/web/src/pages/PlanSummary.jsx`.
- Web hooks/providers: `usePlanGeneration`, `usePets`, `plansApi`.
- Flutter target: `apps/mobile/lib/features/plan_summary/` with `PlanSummaryPage`, `PlanSummaryState`, and `PlanSummaryViewModel`.
- API/repository: plan by query id, confirm/save/apply plan, generated plan fallback state.
- Interactions: meal detail sheet, save/apply CTA, retry/create route, empty route behavior.
- Layout/states: summary header, week/day/meal sections, nutrition progress, route skeleton, empty/no-result, confirm error.

## Profile `/profile`

- Web source: `apps/web/src/pages/Profile.jsx`.
- Web hooks/providers: `usePets.deletePet`, `useUser.logout/user`.
- Flutter target: `apps/mobile/lib/features/profile/` with `ProfilePage`, `ProfileState`, and `ProfileViewModel`.
- API/repository: current user/profile, pets, delete pet, logout/session state bridge.
- Interactions: edit profile/pet routes, onboarding route, delete confirm, logout confirm, theme toggle.
- Layout/states: user card, pet cards/actions, settings rows, profile skeleton, empty pets state, mutation toasts.
