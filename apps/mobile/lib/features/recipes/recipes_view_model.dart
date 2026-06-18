import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_api/mobile_api.dart';

import '../../app_providers.dart';
import '../../auth/auth_controller.dart';
import '../main_tabs/main_tab_demo_data.dart';
import 'recipes_state.dart';

final recipesViewModelProvider =
    AsyncNotifierProvider<RecipesViewModel, RecipesState>(RecipesViewModel.new);

class RecipesViewModel extends AsyncNotifier<RecipesState> {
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
        api.getIngredients(limit: 80),
        api.getIngredientCategories(),
      ]);
      return RecipesState(
        pets: results[0] as List<Pet>,
        plans: results[1] as List<DietPlanSummary>,
        ingredients: results[2] as List<Ingredient>,
        categories: results[3] as List<String>,
      );
    } catch (_) {
      return _preview(
        errorMessage:
            'Showing recipe preview while the mobile API is unavailable.',
      );
    }
  }

  void setKeyword(String value) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(current.copyWith(keyword: value));
  }

  void setCategory(String? value) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(selectedCategory: value, clearCategory: value == null),
    );
  }

  Future<void> applyPlan(String planId) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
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
    state = AsyncData(current.copyWith(plans: nextPlans, isMutating: true));
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(current.copyWith(plans: nextPlans, isMutating: false));
      return;
    }
    try {
      await ref.read(apiClientProvider).applyPlan(planId);
      state = AsyncData(current.copyWith(plans: nextPlans, isMutating: false));
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          plans: nextPlans,
          isMutating: false,
          errorMessage: 'Plan applied locally for this preview session.',
        ),
      );
    }
  }

  Future<void> deletePlan(String planId) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final nextPlans = current.plans.where((plan) => plan.id != planId).toList();
    state = AsyncData(current.copyWith(plans: nextPlans, isMutating: true));
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(current.copyWith(plans: nextPlans, isMutating: false));
      return;
    }
    try {
      await ref.read(apiClientProvider).deletePlan(planId);
      state = AsyncData(current.copyWith(plans: nextPlans, isMutating: false));
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          plans: nextPlans,
          isMutating: false,
          errorMessage: 'Plan removed locally for this preview session.',
        ),
      );
    }
  }

  Future<void> saveIngredient({
    String? ingredientId,
    required IngredientDraft draft,
  }) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final optimistic = Ingredient(
      id: ingredientId ?? 'local-${DateTime.now().millisecondsSinceEpoch}',
      name: draft.name,
      category: draft.category,
      subCategory: draft.subCategory,
      note: draft.note,
      hasNutritionData: draft.hasNutritionData,
      isSystem: false,
    );
    final nextIngredients = [
      for (final ingredient in current.ingredients)
        if (ingredient.id == optimistic.id) optimistic else ingredient,
      if (ingredientId == null) optimistic,
    ];
    state = AsyncData(
      current.copyWith(ingredients: nextIngredients, isMutating: true),
    );
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(
        current.copyWith(ingredients: nextIngredients, isMutating: false),
      );
      return;
    }
    try {
      final api = ref.read(apiClientProvider);
      final saved = ingredientId == null
          ? await api.createIngredient(draft)
          : await api.updateIngredient(ingredientId, draft);
      state = AsyncData(
        current.copyWith(
          ingredients: [
            for (final ingredient in nextIngredients)
              ingredient.id == optimistic.id ? saved : ingredient,
          ],
          isMutating: false,
        ),
      );
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          ingredients: nextIngredients,
          isMutating: false,
          errorMessage: 'Ingredient saved locally for this preview session.',
        ),
      );
    }
  }

  RecipesState _preview({String? errorMessage}) {
    return RecipesState(
      pets: demoPets(),
      plans: demoPlanSummaries(),
      ingredients: demoIngredients(),
      categories: demoIngredientCategories(),
      errorMessage: errorMessage,
    );
  }
}
