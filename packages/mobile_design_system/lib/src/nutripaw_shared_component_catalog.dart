class NutriSharedComponentSpec {
  const NutriSharedComponentSpec({
    required this.name,
    required this.webSources,
    required this.consumers,
    required this.states,
    required this.tokenNotes,
  });

  final String name;
  final List<String> webSources;
  final List<String> consumers;
  final List<String> states;
  final String tokenNotes;
}

abstract final class NutriSharedComponentCatalog {
  static const shell = NutriSharedComponentSpec(
    name: 'NutriScaffold, NutriHeader, NutriBottomNav',
    webSources: ['PageHeader.jsx', 'BottomNav.jsx', 'Layout route shell'],
    consumers: ['All Flutter-native pages'],
    states: [
      'safe-area top/bottom',
      'keyboard hidden bottom nav',
      'optional back/right/bottom slots',
    ],
    tokenNotes:
        'Uses background/surface tokens, compact spacing, rounded top bottom-nav surface.',
  );

  static const metrics = NutriSharedComponentSpec(
    name: 'NutriMetricCard, NutriProgressBar, NutriProgressRing',
    webSources: [
      'HomePage metric cards',
      'PlanDetails nutrition bars',
      'weight trend cards',
    ],
    consumers: ['Home', 'daily dashboard', 'weight trend', 'plan summary'],
    states: [
      'empty value via caller text',
      'progress 0..1 clamping',
      'dark mode',
    ],
    tokenNotes: 'Uses r20 cards, soft shadow, primary/accent progress colors.',
  );

  static const pets = NutriSharedComponentSpec(
    name: 'NutriPetAvatar, NutriPetCard, Pet selector sheet',
    webSources: ['PetCard.jsx', 'PetSelectorMenu.jsx', 'SecureImage.jsx'],
    consumers: ['Home', 'Profile', 'plan create', 'pet edit entry points'],
    states: ['selected', 'empty image fallback', 'edit/delete menu actions'],
    tokenNotes: 'Uses primary-tinted avatar fallback and action-sheet menus.',
  );

  static const meals = NutriSharedComponentSpec(
    name: 'NutriMealCard and plan meal detail sheet',
    webSources: ['MealCard.jsx', 'PlanDetails page component'],
    consumers: ['Home', 'daily dashboard', 'plan summary'],
    states: ['completed checkbox', 'detail tap', 'nutrition progress rows'],
    tokenNotes:
        'Uses secondary meal icon surface and NutriPaw badge/progress primitives.',
  );

  static const ingredients = NutriSharedComponentSpec(
    name: 'NutriIngredientIcon, NutriIngredientCard, ingredient filters',
    webSources: [
      'IngredientCard.jsx',
      'IngredientIcon.jsx',
      'RecipesPage filters',
    ],
    consumers: ['Recipes', 'ingredient form sheets', 'plan detail sheets'],
    states: [
      'image fallback',
      'category badge',
      'search/category filter fields',
    ],
    tokenNotes: 'Uses accent-blue icon tile and field/select primitives.',
  );

  static const forms = NutriSharedComponentSpec(
    name: 'Weight record, step indicator, tag/chip input, inline alert',
    webSources: [
      'WeightRecordSheet.jsx',
      'StepIndicator.jsx',
      'EnhancedTagSelect',
      'ErrorAlert.jsx',
    ],
    consumers: [
      'Home',
      'daily dashboard',
      'onboarding',
      'pet edit',
      'ingredient forms',
    ],
    states: [
      'validation error',
      'date picker',
      'tag selected/unselected',
      'inline alert variants',
    ],
    tokenNotes: 'Delegates overlays and fields to COSS-equivalent primitives.',
  );

  static const all = [shell, metrics, pets, meals, ingredients, forms];
}
