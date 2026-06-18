enum NutriSharedComponentStatus { implemented, deferred }

class NutriSharedComponentSpec {
  const NutriSharedComponentSpec({
    required this.name,
    required this.webSources,
    required this.consumers,
    required this.states,
    required this.tokenNotes,
    this.status = NutriSharedComponentStatus.implemented,
    this.deferredReason,
  });

  final String name;
  final List<String> webSources;
  final List<String> consumers;
  final List<String> states;
  final String tokenNotes;
  final NutriSharedComponentStatus status;
  final String? deferredReason;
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

  static const pageBlocks = NutriSharedComponentSpec(
    name:
        'NutriPawCard, NutriBadge, NutriSeparator, NutriListRow, NutriInlineAlert',
    webSources: [
      'Shared card/list/status surfaces',
      'ErrorAlert.jsx',
      'shadcn badge/separator equivalents',
    ],
    consumers: ['All main tab pages', 'auth gate', 'restricted previews'],
    states: [
      'normal',
      'selected/status variants',
      'tap/disabled list rows',
      'inline info/warning/error alerts',
    ],
    tokenNotes:
        'Uses r16/r20 surfaces, hairline borders, semantic status colors, and compact row padding.',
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

  static const loading = NutriSharedComponentSpec(
    name:
        'NutriSkeleton, NutriSkeletonText, NutriAvatarRowSkeleton, NutriLoadingSpinner',
    webSources: ['Skeleton.jsx', 'spinner.jsx', 'AvatarRowSkeleton usage'],
    consumers: ['Home', 'Calendar', 'Recipes', 'Plan create', 'Profile'],
    states: ['page skeleton', 'text skeleton', 'avatar row', 'compact spinner'],
    tokenNotes:
        'Uses shimmer with reduced-motion support and app surface/background contrast.',
  );

  static const weightTrendVisuals = NutriSharedComponentSpec(
    name: 'Weight trend chart/list helper surfaces',
    webSources: ['WeightTrend.jsx', 'DashboardDaily.jsx weight snapshot'],
    consumers: ['weight trend page', 'daily dashboard'],
    states: [
      'empty chart',
      'one-record chart',
      'history list',
      'delete record',
    ],
    tokenNotes:
        'Will reuse metric cards, list rows, and NutriPaw chart colors once fl_chart lands.',
    status: NutriSharedComponentStatus.deferred,
    deferredReason:
        'Chart package integration and weight-history repository wiring belong to the weight trend page parity task.',
  );

  static const remoteImages = NutriSharedComponentSpec(
    name: 'Secure remote image wrappers',
    webSources: ['SecureImage.jsx', 'PetCard.jsx avatar image slots'],
    consumers: ['Profile', 'pet edit', 'ingredient library'],
    states: ['loading image', 'authenticated image', 'fallback icon', 'error'],
    tokenNotes:
        'Current PetAvatar and IngredientIcon accept ImageProvider slots; authenticated headers/cache policy is deferred.',
    status: NutriSharedComponentStatus.deferred,
    deferredReason:
        'Authenticated image loading needs the mobile API token/cache policy before it can be standardized.',
  );

  static const all = [
    shell,
    pageBlocks,
    metrics,
    pets,
    meals,
    ingredients,
    forms,
    loading,
    weightTrendVisuals,
    remoteImages,
  ];
}
