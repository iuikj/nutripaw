import 'package:mobile_api/mobile_api.dart';

class RecipesState {
  const RecipesState({
    required this.pets,
    required this.plans,
    required this.ingredients,
    required this.categories,
    this.keyword = '',
    this.selectedCategory,
    this.errorMessage,
    this.isMutating = false,
  });

  final List<Pet> pets;
  final List<DietPlanSummary> plans;
  final List<Ingredient> ingredients;
  final List<String> categories;
  final String keyword;
  final String? selectedCategory;
  final String? errorMessage;
  final bool isMutating;

  List<Ingredient> get filteredIngredients {
    final query = keyword.trim().toLowerCase();
    return ingredients.where((ingredient) {
      final matchesKeyword =
          query.isEmpty ||
          ingredient.name.toLowerCase().contains(query) ||
          ingredient.category.toLowerCase().contains(query);
      final matchesCategory =
          selectedCategory == null || ingredient.category == selectedCategory;
      return matchesKeyword && matchesCategory;
    }).toList();
  }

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
    List<String>? categories,
    String? keyword,
    String? selectedCategory,
    bool clearCategory = false,
    String? errorMessage,
    bool? isMutating,
  }) {
    return RecipesState(
      pets: pets ?? this.pets,
      plans: plans ?? this.plans,
      ingredients: ingredients ?? this.ingredients,
      categories: categories ?? this.categories,
      keyword: keyword ?? this.keyword,
      selectedCategory: clearCategory
          ? null
          : selectedCategory ?? this.selectedCategory,
      errorMessage: errorMessage,
      isMutating: isMutating ?? this.isMutating,
    );
  }
}
