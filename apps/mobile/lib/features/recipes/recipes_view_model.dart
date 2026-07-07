import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_api/mobile_api.dart';

import '../../app_providers.dart';
import '../../auth/auth_controller.dart';
import '../../parity/parity_fixture.dart';
import '../main_tabs/main_tab_demo_data.dart';
import 'recipes_state.dart';

final recipesViewModelProvider =
    AsyncNotifierProvider<RecipesViewModel, RecipesState>(RecipesViewModel.new);

class RecipesViewModel extends AsyncNotifier<RecipesState> {
  var _ingredientRequestId = 0;

  @override
  Future<RecipesState> build() async {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      return _preview();
    }

    try {
      final api = ref.read(apiClientProvider);
      final results = await Future.wait<dynamic>([
        api.listPets(),
        api.getPlans(),
        api.getIngredientPage(limit: 30),
        api.getIngredientCategoryItems(),
      ]);
      final page = results[2] as IngredientPage;
      return RecipesState(
        pets: results[0] as List<Pet>,
        plans: results[1] as List<DietPlanSummary>,
        ingredients: page.items,
        ingredientTotal: page.total,
        ingredientLimit: page.limit == 0 ? 30 : page.limit,
        ingredientOffset: page.offset + page.items.length,
        categoryItems: results[3] as List<IngredientCategoryItem>,
      );
    } catch (_) {
      return _preview(
        errorMessage:
            'Showing recipe preview while the mobile API is unavailable.',
      );
    }
  }

  void setActiveTab(RecipesTab tab) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(current.copyWith(activeTab: tab));
  }

  void togglePetGroup(String petId) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(
        collapsedPetGroups: {
          ...current.collapsedPetGroups,
          petId: !current.isPetGroupCollapsed(petId),
        },
      ),
    );
  }

  Future<void> setKeyword(String value) async {
    final current = state.valueOrNull;
    if (current == null || value == current.keyword) {
      return;
    }
    await _reloadIngredients(current.copyWith(keyword: value));
  }

  Future<void> setScope(String value) async {
    final current = state.valueOrNull;
    if (current == null || value == current.scope) {
      return;
    }
    await _reloadIngredients(current.copyWith(scope: value));
  }

  Future<void> setCategory(String? value) async {
    final current = state.valueOrNull;
    if (current == null || value == current.selectedCategory) {
      return;
    }
    await _reloadIngredients(
      current.copyWith(
        selectedCategory: value,
        clearCategory: value == null || value.isEmpty,
        clearSubCategory: true,
      ),
    );
  }

  Future<void> setSubCategory(String? value) async {
    final current = state.valueOrNull;
    if (current == null || value == current.selectedSubCategory) {
      return;
    }
    await _reloadIngredients(
      current.copyWith(
        selectedSubCategory: value,
        clearSubCategory: value == null || value.isEmpty,
      ),
    );
  }

  Future<void> loadMoreIngredients() async {
    final current = state.valueOrNull;
    if (current == null ||
        current.isLoadingIngredients ||
        current.isLoadingMoreIngredients ||
        !current.hasMoreIngredients) {
      return;
    }

    final requestId = ++_ingredientRequestId;
    state = AsyncData(
      current.copyWith(isLoadingMoreIngredients: true, clearError: true),
    );

    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(
        current.copyWith(isLoadingMoreIngredients: false, clearError: true),
      );
      return;
    }

    try {
      final page = await ref
          .read(apiClientProvider)
          .getIngredientPage(
            keyword: current.keyword,
            category: current.selectedCategory,
            subCategory: current.selectedSubCategory,
            scope: current.scope,
            limit: current.ingredientLimit,
            offset: current.ingredientOffset,
          );
      if (requestId != _ingredientRequestId) {
        return;
      }
      state = AsyncData(
        current.copyWith(
          ingredients: [...current.ingredients, ...page.items],
          ingredientTotal: page.total,
          ingredientLimit: page.limit == 0
              ? current.ingredientLimit
              : page.limit,
          ingredientOffset: current.ingredientOffset + page.items.length,
          isLoadingMoreIngredients: false,
          clearError: true,
        ),
      );
    } catch (_) {
      if (requestId != _ingredientRequestId) {
        return;
      }
      state = AsyncData(
        current.copyWith(
          isLoadingMoreIngredients: false,
          errorMessage: '加载更多食材失败，请重试',
        ),
      );
    }
  }

  Future<RecipesActionResult> applyPlan(String planId) async {
    final current = state.valueOrNull;
    if (current == null || current.applyingPlanId != null) {
      return const RecipesActionResult(success: false, message: '正在应用食谱');
    }

    final nextPlans = [
      for (final plan in current.plans)
        DietPlanSummary(
          id: plan.id,
          petId: plan.petId,
          petType: plan.petType,
          petBreed: plan.petBreed,
          petAge: plan.petAge,
          petWeight: plan.petWeight,
          healthStatus: plan.healthStatus,
          isActive: plan.id == planId,
          appliedAt: plan.id == planId ? DateTime.now() : plan.appliedAt,
          createdAt: plan.createdAt,
        ),
    ];
    state = AsyncData(
      current.copyWith(
        plans: nextPlans,
        isMutating: true,
        applyingPlanId: planId,
        clearError: true,
      ),
    );

    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(
        current.copyWith(
          plans: nextPlans,
          isMutating: false,
          clearApplyingPlan: true,
          clearError: true,
        ),
      );
      return const RecipesActionResult(
        success: true,
        message: '食谱已应用',
        mealsCreated: 28,
      );
    }

    try {
      final api = ref.read(apiClientProvider);
      final result = await api.applyPlan(planId);
      final refreshed = await Future.wait<dynamic>([
        api.listPets(),
        api.getPlans(),
      ]);
      state = AsyncData(
        current.copyWith(
          pets: refreshed[0] as List<Pet>,
          plans: refreshed[1] as List<DietPlanSummary>,
          isMutating: false,
          clearApplyingPlan: true,
          clearError: true,
        ),
      );
      return RecipesActionResult(
        success: true,
        message: '食谱已应用',
        mealsCreated: result.mealsCreated,
      );
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isMutating: false,
          clearApplyingPlan: true,
          errorMessage: '应用食谱失败，请重试',
        ),
      );
      return const RecipesActionResult(success: false, message: '应用食谱失败，请重试');
    }
  }

  Future<RecipesActionResult> deletePlan(String planId) async {
    final current = state.valueOrNull;
    if (current == null) {
      return const RecipesActionResult(success: false, message: '食谱不可用');
    }
    final nextPlans = current.plans.where((plan) => plan.id != planId).toList();
    state = AsyncData(
      current.copyWith(
        plans: nextPlans,
        isMutating: true,
        deletingPlanId: planId,
        clearError: true,
      ),
    );

    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(
        current.copyWith(
          plans: nextPlans,
          isMutating: false,
          clearDeletingPlan: true,
          clearError: true,
        ),
      );
      return const RecipesActionResult(success: true, message: '食谱已删除');
    }

    try {
      await ref.read(apiClientProvider).deletePlan(planId);
      state = AsyncData(
        current.copyWith(
          plans: nextPlans,
          isMutating: false,
          clearDeletingPlan: true,
          clearError: true,
        ),
      );
      return const RecipesActionResult(success: true, message: '食谱已删除');
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isMutating: false,
          clearDeletingPlan: true,
          errorMessage: '删除失败，请重试',
        ),
      );
      return const RecipesActionResult(success: false, message: '删除失败，请重试');
    }
  }

  Future<RecipesActionResult> saveIngredient({
    String? ingredientId,
    required IngredientDraft draft,
  }) async {
    final current = state.valueOrNull;
    if (current == null) {
      return const RecipesActionResult(success: false, message: '食材不可用');
    }
    final optimistic = _ingredientFromDraft(
      id: ingredientId ?? 'local-${DateTime.now().millisecondsSinceEpoch}',
      draft: draft,
      previous: ingredientId == null
          ? null
          : _ingredientById(current.ingredients, ingredientId),
    );
    final nextIngredients = [
      for (final ingredient in current.ingredients)
        if (ingredient.id == optimistic.id) optimistic else ingredient,
      if (ingredientId == null) optimistic,
    ];
    state = AsyncData(
      current.copyWith(
        ingredients: nextIngredients,
        ingredientTotal: ingredientId == null
            ? current.ingredientTotal + 1
            : current.ingredientTotal,
        isMutating: true,
        savingIngredientId: optimistic.id,
        clearError: true,
      ),
    );

    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(
        current.copyWith(
          ingredients: nextIngredients,
          ingredientTotal: ingredientId == null
              ? current.ingredientTotal + 1
              : current.ingredientTotal,
          isMutating: false,
          clearSavingIngredient: true,
          clearError: true,
        ),
      );
      return RecipesActionResult(
        success: true,
        message: ingredientId == null ? '食材已创建' : '食材已更新',
      );
    }

    try {
      final api = ref.read(apiClientProvider);
      final saved = ingredientId == null
          ? await api.createIngredient(draft)
          : await api.updateIngredient(ingredientId, draft);
      final nextCategories = await api.getIngredientCategoryItems();
      state = AsyncData(
        current.copyWith(
          ingredients: [
            for (final ingredient in nextIngredients)
              ingredient.id == optimistic.id ? saved : ingredient,
          ],
          categoryItems: nextCategories,
          ingredientTotal: ingredientId == null
              ? current.ingredientTotal + 1
              : current.ingredientTotal,
          isMutating: false,
          clearSavingIngredient: true,
          clearError: true,
        ),
      );
      return RecipesActionResult(
        success: true,
        message: ingredientId == null ? '食材已创建' : '食材已更新',
      );
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isMutating: false,
          clearSavingIngredient: true,
          errorMessage: '保存失败，请重试',
        ),
      );
      return const RecipesActionResult(success: false, message: '保存失败，请重试');
    }
  }

  Future<RecipesActionResult> deleteIngredient(String ingredientId) async {
    final current = state.valueOrNull;
    if (current == null) {
      return const RecipesActionResult(success: false, message: '食材不可用');
    }
    final ingredient = _ingredientById(current.ingredients, ingredientId);
    if (ingredient == null || ingredient.isSystem) {
      return const RecipesActionResult(success: false, message: '系统食材不可删除');
    }
    final nextIngredients = current.ingredients
        .where((item) => item.id != ingredientId)
        .toList();
    state = AsyncData(
      current.copyWith(
        ingredients: nextIngredients,
        ingredientTotal: current.ingredientTotal > 0
            ? current.ingredientTotal - 1
            : 0,
        isMutating: true,
        deletingIngredientId: ingredientId,
        clearError: true,
      ),
    );

    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(
        current.copyWith(
          ingredients: nextIngredients,
          ingredientTotal: current.ingredientTotal > 0
              ? current.ingredientTotal - 1
              : 0,
          isMutating: false,
          clearDeletingIngredient: true,
          clearError: true,
        ),
      );
      return const RecipesActionResult(success: true, message: '已删除');
    }

    try {
      await ref.read(apiClientProvider).deleteIngredient(ingredientId);
      state = AsyncData(
        current.copyWith(
          ingredients: nextIngredients,
          ingredientTotal: current.ingredientTotal > 0
              ? current.ingredientTotal - 1
              : 0,
          isMutating: false,
          clearDeletingIngredient: true,
          clearError: true,
        ),
      );
      return const RecipesActionResult(success: true, message: '已删除');
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isMutating: false,
          clearDeletingIngredient: true,
          errorMessage: '删除失败，请重试',
        ),
      );
      return const RecipesActionResult(success: false, message: '删除失败，请重试');
    }
  }

  Future<void> _reloadIngredients(RecipesState nextState) async {
    final requestId = ++_ingredientRequestId;
    state = AsyncData(
      nextState.copyWith(
        ingredients: const [],
        ingredientOffset: 0,
        isLoadingIngredients: true,
        clearError: true,
      ),
    );

    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      final filtered = _filterPreviewIngredients(nextState);
      state = AsyncData(
        nextState.copyWith(
          ingredients: filtered,
          ingredientTotal: filtered.length,
          ingredientOffset: filtered.length,
          isLoadingIngredients: false,
          clearError: true,
        ),
      );
      return;
    }

    try {
      final page = await ref
          .read(apiClientProvider)
          .getIngredientPage(
            keyword: nextState.keyword,
            category: nextState.selectedCategory,
            subCategory: nextState.selectedSubCategory,
            scope: nextState.scope,
            limit: nextState.ingredientLimit,
            offset: 0,
          );
      if (requestId != _ingredientRequestId) {
        return;
      }
      state = AsyncData(
        nextState.copyWith(
          ingredients: page.items,
          ingredientTotal: page.total,
          ingredientLimit: page.limit == 0
              ? nextState.ingredientLimit
              : page.limit,
          ingredientOffset: page.offset + page.items.length,
          isLoadingIngredients: false,
          clearError: true,
        ),
      );
    } catch (_) {
      if (requestId != _ingredientRequestId) {
        return;
      }
      state = AsyncData(
        nextState.copyWith(
          ingredients: const [],
          ingredientTotal: 0,
          ingredientOffset: 0,
          isLoadingIngredients: false,
          errorMessage: '获取食材失败，请重试',
        ),
      );
    }
  }

  RecipesState _preview({String? errorMessage}) {
    final today = appLogicalNow(ref);
    final ingredients = demoIngredients();
    return RecipesState(
      pets: demoPets(),
      plans: demoPlanSummaries(now: today),
      ingredients: ingredients,
      ingredientTotal: ingredients.length,
      ingredientOffset: ingredients.length,
      categoryItems: demoIngredientCategoryItems(),
      errorMessage: errorMessage,
    );
  }

  List<Ingredient> _filterPreviewIngredients(RecipesState state) {
    final query = state.keyword.trim().toLowerCase();
    return demoIngredients().where((ingredient) {
      final matchesKeyword =
          query.isEmpty ||
          ingredient.name.toLowerCase().contains(query) ||
          ingredient.category.toLowerCase().contains(query) ||
          ingredient.subCategory.toLowerCase().contains(query);
      final matchesScope =
          state.scope == 'all' ||
          (state.scope == 'system' && ingredient.isSystem) ||
          (state.scope == 'custom' && !ingredient.isSystem);
      final matchesCategory =
          state.selectedCategory == null ||
          ingredient.category == state.selectedCategory;
      final matchesSubCategory =
          state.selectedSubCategory == null ||
          ingredient.subCategory == state.selectedSubCategory;
      return matchesKeyword &&
          matchesScope &&
          matchesCategory &&
          matchesSubCategory;
    }).toList();
  }

  Ingredient _ingredientFromDraft({
    required String id,
    required IngredientDraft draft,
    Ingredient? previous,
  }) {
    return Ingredient(
      id: id,
      name: draft.name,
      category: draft.category,
      subCategory: draft.subCategory,
      note: draft.note,
      hasNutritionData: draft.hasNutritionData || _hasNutrition(draft),
      isSystem: false,
      iconKey: draft.iconKey,
      imageUrl: previous?.imageUrl,
      calories: draft.calories,
      protein: draft.protein,
      fat: draft.fat,
      carbohydrates: draft.carbohydrates,
      dietaryFiber: draft.dietaryFiber,
      water: draft.water,
      iron: draft.iron,
      zinc: draft.zinc,
      manganese: draft.manganese,
      magnesium: draft.magnesium,
      sodium: draft.sodium,
      calcium: draft.calcium,
      phosphorus: draft.phosphorus,
      copper: draft.copper,
      iodine: draft.iodine,
      potassium: draft.potassium,
      selenium: draft.selenium,
      vitaminA: draft.vitaminA,
      vitaminD: draft.vitaminD,
      vitaminE: draft.vitaminE,
      vitaminB1: draft.vitaminB1,
      epa: draft.epa,
      dha: draft.dha,
      epaDha: draft.epaDha,
      boneContent: draft.boneContent,
      choline: draft.choline,
      taurine: draft.taurine,
      cholesterol: draft.cholesterol,
    );
  }

  Ingredient? _ingredientById(List<Ingredient> ingredients, String id) {
    for (final ingredient in ingredients) {
      if (ingredient.id == id) {
        return ingredient;
      }
    }
    return null;
  }

  bool _hasNutrition(IngredientDraft draft) {
    return [
      draft.calories,
      draft.protein,
      draft.fat,
      draft.carbohydrates,
      draft.dietaryFiber,
      draft.water,
      draft.iron,
      draft.zinc,
      draft.manganese,
      draft.magnesium,
      draft.sodium,
      draft.calcium,
      draft.phosphorus,
      draft.copper,
      draft.iodine,
      draft.potassium,
      draft.selenium,
      draft.vitaminA,
      draft.vitaminD,
      draft.vitaminE,
      draft.vitaminB1,
      draft.epa,
      draft.dha,
      draft.epaDha,
      draft.boneContent,
      draft.choline,
      draft.taurine,
      draft.cholesterol,
    ].any((value) => value != null);
  }
}
