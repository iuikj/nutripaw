# Flutter Design-System Primitives

## Scenario: Native UI Primitives Before Page Parity

### 1. Scope / Trigger

- Trigger: adding or porting Flutter-native pages that need sheets, toasts,
  dialogs, fields, menus, pickers, disclosure, or loading states.
- Target package: `packages/mobile_design_system` for reusable wrappers;
  `apps/mobile` only owns demo screens and page composition.

### 2. Signatures

Public wrapper entry points:

```dart
NutriToastHost(child: app);
NutriToast.show(context, 'Saved', variant: NutriToastVariant.success);

await showNutriSheet<void>(
  context: context,
  title: 'Weight record',
  builder: (context) => const NutriTextField(label: 'Weight'),
);

await showNutriConfirmDialog(
  context: context,
  title: 'Delete pet?',
  message: 'This cannot be undone.',
  destructive: true,
  onConfirm: () async => true,
);
```

Core widgets exported by `mobile_design_system.dart`:

- Buttons: `NutriButton`, `NutriIconButton`
- Fields: `NutriField`, `NutriTextField`, `NutriTextarea`,
  `NutriSelect<T>`, `NutriOtpField`
- Overlays: `NutriSheet`, `showNutriSheet`, `NutriConfirmDialog`,
  `showNutriConfirmDialog`, `NutriToastHost`, `NutriToast`
- Menus/pickers/loading: `NutriActionMenuButton`,
  `showNutriDatePicker`, `showNutriNumberPicker`,
  `showNutriWeightPicker`, `NutriSkeleton`, `NutriLoadingSpinner`
- Rich text: `NutriMarkdown`

### 3. Contracts

- Page code must use project-owned NutriPaw wrappers instead of raw
  `SnackBar`, `showModalBottomSheet`, one-off `AlertDialog`, or bare
  `TextField`/`DropdownButton` when parity behavior matters.
- `NutriToastHost` belongs at the app root through `MaterialApp.builder`; pages
  call `NutriToast.show` for semantic feedback.
- Field wrappers own full-width layout, label, helper/error text, icon,
  disabled, and loading states. Do not patch individual pages for field width
  until the wrapper contract is checked.
- Sheet wrappers own safe-area bottom spacing, keyboard `viewInsets`,
  scroll containment, drag handle, Android back close, and busy-state back
  swallowing.
- WebParity sheets opened from tab or nested navigator contexts must cover the
  shell bottom nav. `showNutriSheet` defaults to the root navigator when
  `NutriPawVisualVariant.webParity` is active; keep ordinary production sheets
  on the local navigator unless a caller explicitly passes `useRootNavigator`.
- Primitive source behavior and intentional Flutter deviations are recorded in
  `NutriPrimitiveCatalog`; update that catalog when adding a new primitive.
- Markdown surfaces must use `NutriMarkdown` instead of raw `MarkdownBody` or
  `Markdown`; feature pages should not import `flutter_markdown` directly.

### 4. Validation & Error Matrix

- Missing `NutriToastHost` -> `NutriToast.show` throws a FlutterError.
- Sheet submit is busy -> back/drag/barrier close must not dismiss the sheet.
- Field has `errorText` -> label remains stable and support text renders below
  the input without changing width.
- `ListTile` / `SwitchListTile` inside a decorated sheet, disclosure, or card ->
  wrap the tile in its own transparent `Material` so ink and tile backgrounds
  are not hidden by the surrounding `DecoratedBox`.
- WebParity sheet footer reveals the shell bottom nav -> verify the app is
  wrapped in `NutriPawVisualVariantScope.webParity` and the sheet is using the
  root navigator, then add a nested-navigator/footer widget regression test.
- Repeated toast with the same id -> existing toast moves to top and increments
  a repeat count instead of stacking duplicates.
- Markdown image content -> renders a safe placeholder unless a feature task
  explicitly defines trusted image loading behavior.

### 5. Good/Base/Bad Cases

- Good: page uses `showNutriSheet` with `NutriTextField` and footer
  `NutriButton`s.
- Base: page uses native Flutter date picker only through
  `showNutriDatePicker`.
- Base: Agent or plan text renders through `NutriMarkdown` with a route-level
  link handler supplied by the page.
- Base: `SwitchListTile` in a `NutriSheet` body is wrapped with
  `Material(color: Colors.transparent, child: SwitchListTile(...))`.
- Bad: page calls `ScaffoldMessenger.of(context).showSnackBar` directly or
  creates a local bottom-sheet implementation with custom backdrop/insets.
- Bad: page imports `package:flutter_markdown/flutter_markdown.dart` and styles
  `MarkdownBody` locally.

### 6. Tests Required

- New primitive -> widget test proving its public contract renders and handles
  its main interaction.
- Markdown primitive -> widget test covers headings/body/list/link/code content
  and link callback behavior.
- New page using primitives -> app/page widget test covers the route or demo
  surface.
- Overlay changes -> run `flutter analyze`, relevant `flutter test` targets,
  and `flutter build apk --debug` from `apps/mobile` when Android behavior is
  affected.
- WebParity sheet layering changes -> add a widget test that opens the sheet
  from inside a nested `Navigator` and asserts the shell footer cannot receive
  taps while the sheet is open.

### 7. Wrong vs Correct

#### Wrong

```dart
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(content: Text('Saved')),
);
```

#### Correct

```dart
NutriToast.show(
  context,
  'Saved',
  variant: NutriToastVariant.success,
  id: 'save-profile',
);
```

#### Wrong

```dart
MarkdownBody(data: agentMessage);
```

#### Correct

```dart
NutriMarkdown(
  data: agentMessage,
  onTapUri: (uri) => handleAppLink(uri),
);
```

## Scenario: Shared Page Components

### 1. Scope / Trigger

- Trigger: building Flutter-native page parity screens after the primitive
  layer exists.
- App shell widgets live in `apps/mobile/lib/shared/nutri_shell.dart`.
- Product-level reusable widgets live in `packages/mobile_design_system`.

### 2. Signatures

```dart
NutriScaffold(
  header: NutriHeader(title: 'Calendar'),
  body: pageBody,
);

NutriBottomNav(
  items: const [
    NutriBottomNavItem(path: '/', label: 'Home', icon: Icons.home_rounded),
    NutriBottomNavItem(path: '/calendar', label: 'Calendar', icon: Icons.calendar_month_rounded),
    NutriBottomNavItem(path: '/plan/create', label: 'Plan', icon: Icons.auto_awesome_rounded),
    NutriBottomNavItem(path: '/recipes', label: 'Recipes', icon: Icons.restaurant_menu_rounded),
    NutriBottomNavItem(path: '/profile', label: 'Profile', icon: Icons.person_rounded),
  ],
  currentPath: currentPath,
  onSelected: (item) => context.go(item.path),
);
```

### 3. Contracts

- Bottom navigation has exactly five slots: Home, Calendar, central Plan,
  Recipes, Profile. It hides while the keyboard is open.
- `NutriHeader` owns top safe-area spacing and exposes back, title, subtitle,
  right, and bottom slots.
- Shared product components must be added to `NutriSharedComponentCatalog`
  with web sources, page consumers, state slots, and token notes.
- Page parity tasks should consume `NutriPetCard`, `NutriMealCard`,
  `NutriIngredientCard`, `NutriMetricCard`, `NutriProgressBar`,
  `NutriInlineAlert`, `NutriStepIndicator`, and related wrappers before
  creating a page-local variant.

### 4. Validation & Error Matrix

- Bottom nav item count is not five -> constructor assertion fails.
- Keyboard open -> bottom nav returns `SizedBox.shrink()`.
- Component has route consumers -> catalog entry must name them before page
  parity uses the component.

### 5. Good/Base/Bad Cases

- Good: Profile page composes `NutriScaffold` + `NutriHeader` + `NutriPetCard`.
- Base: Placeholder route uses `NutriScaffold` and `NutriHeader` before full
  page parity exists.
- Bad: A page defines its own five-item nav or copies a pet card layout locally.

### 6. Tests Required

- App shell changes -> widget test taps at least one bottom-nav item and asserts
  the route content changes.
- Shared product component changes -> widget test renders the stable state and
  asserts key labels/state badges.

### 7. Wrong vs Correct

#### Wrong

```dart
NavigationBar(
  destinations: const [
    NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
  ],
);
```

#### Correct

```dart
NutriBottomNav(
  items: tabs,
  currentPath: location,
  onSelected: (item) => context.go(item.path),
);
```
