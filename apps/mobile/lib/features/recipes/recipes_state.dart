import 'package:mobile_api/mobile_api.dart';

enum RecipesTab { plans, ingredients }

class RecipesState {
  const RecipesState({
    required this.pets,
    required this.plans,
    required this.ingredients,
    required this.categoryItems,
    this.activeTab = RecipesTab.plans,
    this.keyword = '',
    this.scope = 'all',
    this.selectedCategory,
    this.selectedSubCategory,
    this.ingredientTotal = 0,
    this.ingredientLimit = 30,
    this.ingredientOffset = 0,
    this.collapsedPetGroups = const {},
    this.errorMessage,
    this.isLoadingIngredients = false,
    this.isLoadingMoreIngredients = false,
    this.isMutating = false,
    this.applyingPlanId,
    this.deletingPlanId,
    this.savingIngredientId,
    this.deletingIngredientId,
  });

  final List<Pet> pets;
  final List<DietPlanSummary> plans;
  final List<Ingredient> ingredients;
  final List<IngredientCategoryItem> categoryItems;
  final RecipesTab activeTab;
  final String keyword;
  final String scope;
  final String? selectedCategory;
  final String? selectedSubCategory;
  final int ingredientTotal;
  final int ingredientLimit;
  final int ingredientOffset;
  final Map<String, bool> collapsedPetGroups;
  final String? errorMessage;
  final bool isLoadingIngredients;
  final bool isLoadingMoreIngredients;
  final bool isMutating;
  final String? applyingPlanId;
  final String? deletingPlanId;
  final String? savingIngredientId;
  final String? deletingIngredientId;

  bool get hasMoreIngredients => ingredients.length < ingredientTotal;

  List<String> get categories {
    final values = <String>{};
    for (final item in categoryItems) {
      if (item.category.isNotEmpty) {
        values.add(item.category);
      }
    }
    return values.toList();
  }

  List<String> subCategoriesFor(String? category) {
    if (category == null || category.isEmpty) {
      return const [];
    }
    final values = <String>{};
    for (final item in categoryItems) {
      if (item.category == category && item.subCategory.isNotEmpty) {
        values.add(item.subCategory);
      }
    }
    return values.toList();
  }

  Map<String, List<DietPlanSummary>> get plansByPet {
    final groups = <String, List<DietPlanSummary>>{};
    for (final plan in plans) {
      final key = plan.petId?.isNotEmpty == true ? plan.petId! : '_unknown';
      groups.putIfAbsent(key, () => <DietPlanSummary>[]).add(plan);
    }
    return groups;
  }

  bool isPetGroupCollapsed(String petId) => collapsedPetGroups[petId] ?? false;

  Pet? petById(String? id) {
    if (id == null) {
      return null;
    }
    for (final pet in pets) {
      if (pet.id == id) {
        return pet;
      }
    }
    return null;
  }

  RecipesState copyWith({
    List<Pet>? pets,
    List<DietPlanSummary>? plans,
    List<Ingredient>? ingredients,
    List<IngredientCategoryItem>? categoryItems,
    RecipesTab? activeTab,
    String? keyword,
    String? scope,
    String? selectedCategory,
    bool clearCategory = false,
    String? selectedSubCategory,
    bool clearSubCategory = false,
    int? ingredientTotal,
    int? ingredientLimit,
    int? ingredientOffset,
    Map<String, bool>? collapsedPetGroups,
    String? errorMessage,
    bool clearError = false,
    bool? isLoadingIngredients,
    bool? isLoadingMoreIngredients,
    bool? isMutating,
    String? applyingPlanId,
    bool clearApplyingPlan = false,
    String? deletingPlanId,
    bool clearDeletingPlan = false,
    String? savingIngredientId,
    bool clearSavingIngredient = false,
    String? deletingIngredientId,
    bool clearDeletingIngredient = false,
  }) {
    return RecipesState(
      pets: pets ?? this.pets,
      plans: plans ?? this.plans,
      ingredients: ingredients ?? this.ingredients,
      categoryItems: categoryItems ?? this.categoryItems,
      activeTab: activeTab ?? this.activeTab,
      keyword: keyword ?? this.keyword,
      scope: scope ?? this.scope,
      selectedCategory: clearCategory
          ? null
          : selectedCategory ?? this.selectedCategory,
      selectedSubCategory: clearSubCategory
          ? null
          : selectedSubCategory ?? this.selectedSubCategory,
      ingredientTotal: ingredientTotal ?? this.ingredientTotal,
      ingredientLimit: ingredientLimit ?? this.ingredientLimit,
      ingredientOffset: ingredientOffset ?? this.ingredientOffset,
      collapsedPetGroups: collapsedPetGroups ?? this.collapsedPetGroups,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isLoadingIngredients: isLoadingIngredients ?? this.isLoadingIngredients,
      isLoadingMoreIngredients:
          isLoadingMoreIngredients ?? this.isLoadingMoreIngredients,
      isMutating: isMutating ?? this.isMutating,
      applyingPlanId: clearApplyingPlan
          ? null
          : applyingPlanId ?? this.applyingPlanId,
      deletingPlanId: clearDeletingPlan
          ? null
          : deletingPlanId ?? this.deletingPlanId,
      savingIngredientId: clearSavingIngredient
          ? null
          : savingIngredientId ?? this.savingIngredientId,
      deletingIngredientId: clearDeletingIngredient
          ? null
          : deletingIngredientId ?? this.deletingIngredientId,
    );
  }
}

class RecipesActionResult {
  const RecipesActionResult({
    required this.success,
    required this.message,
    this.mealsCreated,
  });

  final bool success;
  final String message;
  final int? mealsCreated;
}
