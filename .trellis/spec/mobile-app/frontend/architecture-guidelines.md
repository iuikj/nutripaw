# Flutter Architecture Guidelines

## Scenario: Feature-First MVVM With Riverpod

### 1. Scope / Trigger

- Trigger: adding or migrating Flutter-native feature pages from the existing web app.
- Applies to `apps/mobile/lib/features/**`, app route composition, feature state, and feature tests.

### 2. Signatures

Default feature layout:

```text
apps/mobile/lib/features/<feature>/
  <feature>_page.dart
  <feature>_state.dart
  <feature>_view_model.dart
  widgets/
```

Use `ViewModel` naming for Riverpod state holders:

```dart
final profileViewModelProvider =
    AsyncNotifierProvider<ProfileViewModel, ProfileState>(
  ProfileViewModel.new,
);

class ProfileViewModel extends AsyncNotifier<ProfileState> {
  @override
  Future<ProfileState> build() async {
    // Load through repositories, not direct HTTP clients.
  }
}
```

### 3. Contracts

- Widgets render state and collect UI input. They do not call API clients directly.
- ViewModels own feature commands and state transitions.
- State files describe what the feature state looks like; ViewModel files describe how it changes.
- Repositories own data boundaries and DTO-to-app-model conversion.
- DTOs must not leak into page widgets or feature state unless the route is explicitly a debug/demo surface.
- Feature pages live under `features/<name>/`; shared app shell widgets stay under `apps/mobile/lib/shared/`.

### 4. Validation & Error Matrix

- Widget imports `Dio`, retrofit clients, or DTOs directly -> move the call into a ViewModel/repository boundary.
- Feature uses `controller` naming for a Riverpod ViewModel -> rename to `view_model` while project history is still light.
- Feature state grows without a `<feature>_state.dart` file -> split state out before the page parity task lands.
- Route depends on `GoRouterState.extra` for required identity -> replace with path/query parameters and reload by ID.

### 5. Good/Base/Bad Cases

- Good: `ProfilePage` watches `profileViewModelProvider`, renders loading/empty/error/data states, and calls `savePet()` on the ViewModel.
- Base: an app shell wrapper coordinates bottom navigation and auth prompts while individual pages stay free of auth boilerplate.
- Bad: a page calls `apiClient.getPets()` in `initState` and stores the DTO list in a local widget field.

### 6. Tests Required

- New ViewModel with business branches -> unit test loading/success/error and key command transitions.
- New route/auth behavior -> app widget test.
- New business page -> widget test or focused app test for loading skeleton, empty state, error state, and normal data.
- New repository mapping or error conversion -> unit test DTO-to-model and error mapping.

### 7. Wrong vs Correct

#### Wrong

```dart
class ProfileController extends Notifier<ProfileState> {
  Future<void> load() => apiClient.getPets();
}
```

#### Correct

```dart
class ProfileViewModel extends AsyncNotifier<ProfileState> {
  @override
  Future<ProfileState> build() async {
    final pets = await ref.read(petRepositoryProvider).listPets();
    return ProfileState(pets: pets);
  }
}
```

## Scenario: State And Async Boundaries

### 1. Scope / Trigger

- Trigger: choosing Riverpod provider shapes for new pages, forms, and flow state machines.

### 2. Signatures

```dart
// Standard list/detail load.
AsyncNotifierProvider<PetsViewModel, List<Pet>>(PetsViewModel.new);

// Interactive flow or form state machine.
NotifierProvider<AuthViewModel, AuthState>(AuthViewModel.new);
```

### 3. Contracts

- Use `AsyncNotifier` / `AsyncValue<T>` for standard list/detail load, refresh, and error states.
- Use `Notifier<TState>` plus explicit state classes for forms, drawers, auth, plan generation, and multi-step flows.
- Feature state files are split by default because Flutter pages are being migrated from an existing web app with real scale.
- App/domain models and generated DTOs can use `freezed` where useful; feature state starts as hand-written immutable classes unless sealed unions or equality-heavy tests justify generation.

### 4. Validation & Error Matrix

- Multiple `StateProvider`s form an implicit feature state machine -> consolidate into a ViewModel state class.
- `TextEditingController` or `FocusNode` is stored in a ViewModel -> move it back to the widget lifecycle.
- Failed async work returns `null` -> throw/map a typed error instead.

### 5. Good/Base/Bad Cases

- Good: login form text controllers live in `AuthPanel`, while `AuthViewModel.login(email, password)` owns submitting and auth result state.
- Base: a list page uses `AsyncValue.when` to show skeleton/error/data.
- Bad: a plan generation flow is represented by five unrelated `StateProvider`s.

### 6. Tests Required

- ViewModel command tests cover success and error paths.
- Form widgets test local validation and submit button wiring when behavior is non-trivial.

### 7. Wrong vs Correct

#### Wrong

```dart
final emailController = StateProvider((_) => TextEditingController());
```

#### Correct

```dart
final authViewModelProvider =
    NotifierProvider<AuthViewModel, AuthState>(AuthViewModel.new);
```

## Scenario: Data, Errors, And Caching Boundaries

### 1. Scope / Trigger

- Trigger: adding API-backed pages, app/domain models, local preferences, token storage, or upload flows.

### 2. Signatures

Data boundary:

```text
Widget -> ViewModel -> Repository -> mobile_api client/DTO -> HTTP backend
```

Error boundary:

```text
DioException/backend envelope -> AppError -> ViewModel state -> UI surface
```

### 3. Contracts

- `packages/mobile_api` owns Dio, retrofit, generated DTOs, API envelopes, repositories, and shared app models returned by repositories.
- `packages/mobile_core` owns cross-feature infrastructure: environment, secure token storage, preferences, lightweight formatters, and shared error contracts.
- DTOs stop at repository boundaries. Widgets and feature states consume app/domain models or feature-specific view data.
- Use a lightweight `AppError` contract for network, auth, validation, local storage, cancellation, timeout, and unknown failures before they reach UI.
- Tokens go in `flutter_secure_storage`; non-sensitive preferences go in `shared_preferences`.
- First release is not offline-first. Use token storage, preferences, draft/handoff storage, and repository memory cache only as explicitly needed.

### 4. Validation & Error Matrix

- Access/refresh token in `shared_preferences` -> move to secure storage.
- Widget handles `DioException` or HTTP status -> move mapping into API/repository.
- Page caches API response in `shared_preferences` without an explicit cache task -> reject.
- Route-critical page can only render from `extra` object -> reload by route ID.

### 5. Good/Base/Bad Cases

- Good: `PetRepository.listPets()` returns `List<Pet>` and maps envelope/DTO errors to `AppError`.
- Base: plan handoff payload is stored temporarily with version/timestamp and cleared after completion.
- Bad: a page reads `PetDto` fields directly and formats nulls locally.

### 6. Tests Required

- Error mapping tests for new API/repository error behavior.
- Formatter tests for date/weight/nutrition display helpers when added.
- Draft/handoff storage tests for versioning and cleanup behavior.

### 7. Wrong vs Correct

#### Wrong

```dart
final pets = await ref.read(apiClientProvider).getPets();
```

#### Correct

```dart
final pets = await ref.read(petRepositoryProvider).listPets();
```

## Scenario: Mobile API Paginated And Aggregated List Contracts

### 1. Scope / Trigger

- Trigger: adding or changing a `packages/mobile_api` client method for a backend list endpoint that returns pagination metadata, category/count aggregation, scope filters, or form option data.
- Applies before page parity work consumes the response in `apps/mobile/lib/features/**`.

### 2. Signatures

```dart
class IngredientPage {
  const IngredientPage({
    required this.items,
    this.total = 0,
    this.limit = 0,
    this.offset = 0,
  });

  final List<Ingredient> items;
  final int total;
  final int limit;
  final int offset;
}

Future<IngredientPage> getIngredientPage({
  String? keyword,
  String? category,
  String? subCategory,
  String? scope,
  int limit = 50,
  int offset = 0,
});
```

### 3. Contracts

- Preserve backend list metadata (`total`, `limit`, `offset`) in an app model when the UI has load-more or count states.
- Preserve aggregation rows such as `{category, sub_category, count}` as structured models; derive simple string lists only as compatibility helpers.
- Pass backend query filters through the client boundary instead of fetching one page and filtering locally when Web parity uses server-side search, scope, category, or subcategory filters.
- Keep create/update payloads able to round-trip every field the page form exposes. Empty optional numeric fields should serialize as `null` when the backend contract accepts nullable nutrients.

### 4. Validation & Error Matrix

- Endpoint returns `items` plus pagination but client returns only `List<T>` -> load-more/count UI cannot be correct.
- Category aggregation is collapsed to `List<String>` too early -> subcategory selects and stale validation cannot match Web behavior.
- Form exposes a field that `IngredientDraft.toJson()` drops -> edits appear successful but backend data is lost.
- UI filters locally after requesting only the first page -> search/scope/category results are incomplete.

### 5. Good/Base/Bad Cases

- Good: `getIngredientPage()` returns `IngredientPage`, while `getIngredients()` remains as a compatibility wrapper returning `page.items`.
- Base: a simple endpoint with no pagination or aggregations may return `List<T>` directly.
- Bad: `getIngredientCategories()` maps backend category rows to strings and the form guesses subcategories from visible ingredient cards.

### 6. Tests Required

- Model tests assert list metadata parsing, item field parsing, and empty/missing list fallback.
- Aggregation tests assert category, subcategory, and count parsing.
- Payload tests assert every form-exposed create/update field is present with the backend key name.
- Page or ViewModel tests assert filter changes call/reload through the API-backed list state rather than only mutating local filters.

### 7. Wrong vs Correct

#### Wrong

```dart
Future<List<String>> getIngredientCategories() async {
  final data = await _requireAnyData(await _restClient.getIngredientCategories());
  return (data as List).map((item) => item['category'].toString()).toSet().toList();
}
```

#### Correct

```dart
Future<List<IngredientCategoryItem>> getIngredientCategoryItems() async {
  final data = await _requireAnyData(await _restClient.getIngredientCategories());
  return data is List
      ? data.map(_asMap).map(IngredientCategoryItem.fromJson).toList()
      : const [];
}
```

## Scenario: Routing And Page States

### 1. Scope / Trigger

- Trigger: changing route structure, auth guards, bottom-tab behavior, or business page parity.

### 2. Signatures

Route access classes:

```text
public      -> route can render without auth
previewable -> route can show restricted preview and prompt auth for protected actions
protected   -> route requires auth before meaningful content
```

Bottom-tab shell target:

```text
go_router + StatefulShellRoute.indexedStack
```

### 3. Contracts

- Current shell/auth task can finish on `ShellRoute`, but main tab page parity should upgrade the tab shell to `StatefulShellRoute.indexedStack` first.
- Bottom tabs preserve parallel tab state; central Plan action routes by plan status rather than behaving like an ordinary static tab.
- Route access is the single source of truth for public/previewable/protected behavior.
- Bottom nav can open the auth drawer, but it must not be the only guard.
- Deep-linkable pages must restore from URL path/query parameters; `extra` may only carry optional preview data or animation hints.
- Every real business page must cover loading skeleton, empty state, error state, and normal data state.

### 4. Validation & Error Matrix

- Page checks auth by hand in several button handlers -> centralize route access or auth entry behavior.
- Protected deep link renders a blank page -> add protected handling and auth prompt.
- Business page lacks empty/error state -> parity incomplete.
- Full-screen spinner is used for known page structure -> replace with skeleton.

### 5. Good/Base/Bad Cases

- Good: `/pets/:petId` loads by `petId`, can show an optional preview from `extra`, and refreshes from repository.
- Base: loading list uses `NutriSkeleton` while button submit uses compact spinner.
- Bad: `/pets/detail` only works if a full `Pet` object was passed through `extra`.

### 6. Tests Required

- Route guard tests for protected and previewable routes.
- Bottom navigation tests for five slots, Plan status routing, and keyboard hiding.
- Page tests for loading/empty/error/data states when business data lands.

### 7. Wrong vs Correct

#### Wrong

```dart
context.go('/pets/detail', extra: pet);
```

#### Correct

```dart
context.go('/pets/${pet.id}', extra: PetPreview.fromPet(pet));
```

## Scenario: Assets, Formatting, And Presentation Adapters

### 1. Scope / Trigger

- Trigger: showing remote images, picking/uploading files, rendering Markdown, formatting dates/weights/nutrition values, or adding third-party visual packages.

### 2. Signatures

```text
NutriRemoteImage / NutriAvatarImage -> future image wrappers
NutriMarkdown -> Markdown rendering adapter
NutriFormatters.* -> future core display formatters
```

### 3. Contracts

- Business pages should not scatter raw `Image.network`, `image_picker`, `MarkdownBody`, or ad hoc formatting logic.
- Remote/business image rendering should go through project wrappers that own size, aspect ratio, loading skeleton, and fallback.
- Image selection/upload details belong in services/repositories and ViewModels, not page widgets.
- Dates, weights, nutrition values, pet age, and percentages should be formatted through core formatter helpers when added.
- Default icon set is Flutter Material Icons. Lucide can be introduced later only through design-system wrappers if web parity requires it.
- Built-in Flutter animation comes first. `flutter_animate` is the first candidate for light motion if a page needs it; Lottie/Rive require explicit assets and a concrete use case.

### 4. Validation & Error Matrix

- Page uses raw `Image.network` for business content -> wrap or add a design-system image primitive first.
- Page imports `flutter_markdown` -> use `NutriMarkdown`.
- Page hand-formats units/dates in several places -> add/use a core formatter.
- Animation ignores `MediaQuery.disableAnimations` for decorative motion -> revise.

### 5. Good/Base/Bad Cases

- Good: plan text renders through `NutriMarkdown`, links are handled by the route/page, and unsupported images show safe placeholders.
- Base: simple static demo images may use local placeholders while image wrappers are still pending.
- Bad: every page formats weight with its own `toStringAsFixed` policy.

### 6. Tests Required

- New design-system presentation wrapper -> widget test for public rendering and primary interaction.
- Formatter helper -> unit tests for nulls, units, rounding, and representative values.

### 7. Wrong vs Correct

#### Wrong

```dart
Text('${weight.toStringAsFixed(1)} kg');
```

#### Correct

```dart
Text(NutriFormatters.weightKg(weight));
```

## Scenario: Tooling And Preview

### 1. Scope / Trigger

- Trigger: adding reusable UI components, upgrading Flutter, or setting up component preview workflows.

### 2. Signatures

```dart
import 'package:flutter/widget_previews.dart';

@Preview(name: 'Primary Button', group: 'Buttons')
Widget primaryButtonPreview() {
  return NutriPreviewApp(
    child: NutriButton(onPressed: () {}, child: const Text('Save')),
  );
}
```

### 3. Contracts

- Use Flutter 3.44.2 stable / Dart 3.12.2 or newer stable releases for Widget Previewer support.
- Keep Widget Previewer setup in the dedicated pre-main-tabs task, not inside shell/auth parity.
- Use VS Code + Dart/Flutter extensions as the recommended day-to-day IDE; Android Studio remains useful for SDK/emulator management.
- Pure design-system widgets should get `@Preview` once the toolchain supports it.
- Preview targets use `package:flutter/widget_previews.dart` and the public
  `nutriPreviewWrapper` / `nutriPreviewTheme` callbacks from
  `mobile_design_system`.
- Keep `/design-system` as the runtime gallery and fallback Storybook-like surface.
- Previews must not directly depend on native plugins, secure storage, WebView, or live network calls.

### 4. Validation & Error Matrix

- Preview imports native plugin state directly -> mock or move the preview target to a pure widget.
- Component exists only inside a page and has no preview/demo/test surface -> add one before broad page reuse.

### 5. Good/Base/Bad Cases

- Good: new `Nutri*` component has widget test, `/design-system` demo, and Widget Previewer preview when supported.
- Base: native-plugin-heavy page uses `/design-system` demo and widget tests instead of Previewer.
- Bad: component behavior is only verified manually through one migrated page.

### 6. Tests Required

- Widget tests remain required even when a preview exists.
- Toolchain upgrade task must run analyze, relevant tests, and debug APK build.

### 7. Wrong vs Correct

#### Wrong

```dart
@Preview()
Widget secureStorageBackedPage() => LoginPage();
```

#### Correct

```dart
@Preview()
Widget authPanelPreview() => NutriPreviewApp(child: AuthPanel.preview());
```
