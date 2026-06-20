import 'package:mobile_api/mobile_api.dart';

AppUser demoUser() {
  return const AppUser(
    id: 'demo-user',
    username: 'lyz',
    email: 'lyz@example.com',
    nickname: 'NutriPaw parent',
    isPro: true,
  );
}

List<Pet> demoPets() {
  return const [
    Pet(
      id: 'momo',
      name: 'Momo',
      type: 'dog',
      breed: 'Golden Retriever',
      age: 27,
      weight: 28.4,
      gender: 'female',
      healthStatus: 'Active plan',
      specialRequirements: 'Sensitive stomach, prefers chicken.',
      allergens: ['beef'],
      healthIssues: ['joint support'],
      hasPlan: true,
    ),
    Pet(
      id: 'mikan',
      name: 'Mikan',
      type: 'cat',
      breed: 'British Shorthair',
      age: 18,
      weight: 5.2,
      gender: 'male',
      healthStatus: 'Maintenance',
      hasPlan: false,
    ),
  ];
}

NutritionSummary demoNutritionSummary() {
  return const NutritionSummary(
    totalCalories: 1320,
    consumedCalories: 780,
    protein: NutritionMacro(target: 82, consumed: 51),
    fat: NutritionMacro(target: 42, consumed: 24),
    carbs: NutritionMacro(target: 96, consumed: 61),
    fiber: NutritionMacro(target: 18, consumed: 9),
  );
}

List<Meal> demoMeals() {
  return const [
    Meal(
      id: 'meal-breakfast',
      type: 'breakfast',
      name: 'Chicken pumpkin breakfast',
      time: '08:00',
      description: 'Lean chicken, pumpkin, oats, calcium support.',
      calories: 360,
      isCompleted: true,
      foodItems: ['Chicken breast', 'Pumpkin', 'Oats'],
      nutritionData: {'protein': 0.72, 'fat': 0.42, 'carbs': 0.55},
      aiTip: 'Good protein density for an active morning.',
    ),
    Meal(
      id: 'meal-lunch',
      type: 'lunch',
      name: 'Salmon rice bowl',
      time: '13:00',
      description: 'Omega support with rice and leafy greens.',
      calories: 430,
      foodItems: ['Salmon', 'Brown rice', 'Spinach'],
      nutritionData: {'protein': 0.64, 'fat': 0.58, 'carbs': 0.48},
      aiTip: 'Balance fish days with poultry tomorrow.',
    ),
    Meal(
      id: 'meal-dinner',
      type: 'dinner',
      name: 'Turkey veggie dinner',
      time: '18:30',
      description: 'Turkey mince, carrot, egg shell calcium.',
      calories: 520,
      foodItems: ['Turkey', 'Carrot', 'Egg shell powder'],
      nutritionData: {'protein': 0.78, 'fat': 0.45, 'carbs': 0.36},
    ),
  ];
}

MonthlyCalendar demoMonthlyCalendar(DateTime month) {
  final first = DateTime(month.year, month.month);
  final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
  final days = <CalendarDayEntry>[
    for (var day = 1; day <= daysInMonth; day++)
      CalendarDayEntry(
        date: formatApiDate(DateTime(month.year, month.month, day)),
        hasPlan: day % 3 != 0,
        completionRate: day % 5 == 0 ? 0.35 : (day % 2 == 0 ? 0.85 : 0.6),
        totalMeals: day % 3 == 0 ? 0 : 3,
        completedMeals: day % 5 == 0 ? 1 : (day % 2 == 0 ? 3 : 2),
        status: day % 5 == 0 ? 'normal' : (day % 2 == 0 ? 'excellent' : 'good'),
      ),
  ];
  return MonthlyCalendar(year: first.year, month: first.month, days: days);
}

List<TodoItem> demoTodos(DateTime date) {
  final day = formatApiDate(date);
  return [
    TodoItem(
      id: 'todo-water',
      title: 'Refresh water bowl',
      description: 'Add electrolyte note if appetite is low.',
      dueDate: day,
      dueTime: '09:00',
      priority: 'medium',
      category: 'feeding',
      petId: 'momo',
      petName: 'Momo',
    ),
    TodoItem(
      id: 'todo-weight',
      title: 'Weekly weight check',
      dueDate: day,
      dueTime: '19:30',
      priority: 'high',
      category: 'health',
      petId: 'momo',
      petName: 'Momo',
    ),
  ];
}

List<DietPlanSummary> demoPlanSummaries() {
  return [
    DietPlanSummary(
      id: 'plan-momo-active',
      petId: 'momo',
      petType: 'dog',
      petBreed: 'Golden Retriever',
      petAge: 27,
      petWeight: 28.4,
      healthStatus: 'joint support',
      isActive: true,
      appliedAt: DateTime.now().subtract(const Duration(days: 3)),
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    DietPlanSummary(
      id: 'plan-mikan-draft',
      petId: 'mikan',
      petType: 'cat',
      petBreed: 'British Shorthair',
      petAge: 18,
      petWeight: 5.2,
      healthStatus: 'maintenance',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];
}

DietPlanDetail demoPlanDetail({String id = 'plan-momo-active'}) {
  return DietPlanDetail(
    id: id,
    title: '4 week balanced nutrition plan',
    petId: 'momo',
    days: const [
      DietPlanDay(
        title: 'Week 1 · Day 1',
        subtitle: 'Gentle digestion and stable energy.',
        meals: [
          DietPlanMeal(
            id: 'plan-meal-1',
            title: 'Chicken pumpkin breakfast',
            type: 'breakfast',
            summary: 'Lean protein with soluble fiber.',
            ingredients: ['Chicken breast', 'Pumpkin', 'Oats'],
            nutrition: {'Protein': 0.72, 'Fat': 0.42, 'Carbs': 0.52},
          ),
          DietPlanMeal(
            id: 'plan-meal-2',
            title: 'Salmon rice lunch',
            type: 'lunch',
            summary: 'Omega support and moderate carbohydrates.',
            ingredients: ['Salmon', 'Brown rice', 'Spinach'],
            nutrition: {'Protein': 0.66, 'Fat': 0.58, 'Carbs': 0.46},
          ),
        ],
      ),
      DietPlanDay(
        title: 'Week 1 · Day 2',
        subtitle: 'Joint-support rotation.',
        meals: [
          DietPlanMeal(
            id: 'plan-meal-3',
            title: 'Turkey carrot dinner',
            type: 'dinner',
            summary: 'Calcium support with a simple vegetable base.',
            ingredients: ['Turkey', 'Carrot', 'Egg shell powder'],
            nutrition: {'Protein': 0.78, 'Fat': 0.45, 'Carbs': 0.36},
          ),
        ],
      ),
    ],
  );
}

List<Ingredient> demoIngredients() {
  return const [
    Ingredient(
      id: 'ing-chicken',
      name: 'Chicken breast',
      category: 'Protein',
      subCategory: 'Poultry',
      hasNutritionData: true,
      isSystem: true,
      iconKey: 'emoji:chicken',
      calories: 165,
      protein: 31,
      fat: 3.6,
      carbohydrates: 0,
    ),
    Ingredient(
      id: 'ing-pumpkin',
      name: 'Pumpkin',
      category: 'Vegetable',
      subCategory: 'Fiber',
      hasNutritionData: true,
      isSystem: true,
      iconKey: 'emoji:pumpkin',
      calories: 26,
      protein: 1,
      fat: 0.1,
      carbohydrates: 6.5,
    ),
    Ingredient(
      id: 'ing-salmon',
      name: 'Salmon',
      category: 'Protein',
      subCategory: 'Fish',
      hasNutritionData: true,
      isSystem: true,
      iconKey: 'emoji:fish',
      calories: 208,
      protein: 20,
      fat: 13,
      carbohydrates: 0,
    ),
    Ingredient(
      id: 'ing-oats',
      name: 'Oats',
      category: 'Carbohydrate',
      subCategory: 'Grain',
      hasNutritionData: true,
      isSystem: true,
      iconKey: 'emoji:oats',
      calories: 389,
      protein: 16.9,
      fat: 6.9,
      carbohydrates: 66.3,
    ),
    Ingredient(
      id: 'ing-custom-yogurt',
      name: 'Goat yogurt',
      category: 'Supplement',
      subCategory: 'Probiotic',
      note: 'Small-batch custom ingredient',
      hasNutritionData: true,
      isSystem: false,
      iconKey: 'emoji:milk',
      calories: 69,
      protein: 3.6,
      fat: 4.1,
      carbohydrates: 4.5,
      calcium: 120,
    ),
  ];
}

WeightRecord demoLatestWeight() {
  return WeightRecord(
    id: 'weight-latest',
    petId: 'momo',
    weight: 28.4,
    recordedDate: formatApiDate(
      DateTime.now().subtract(const Duration(days: 2)),
    ),
    notes: 'Stable after plan adjustment.',
  );
}

List<String> demoIngredientCategories() {
  return demoIngredientCategoryItems()
      .map((item) => item.category)
      .toSet()
      .toList();
}

List<IngredientCategoryItem> demoIngredientCategoryItems() {
  return const [
    IngredientCategoryItem(
      category: 'Protein',
      subCategory: 'Poultry',
      count: 1,
    ),
    IngredientCategoryItem(category: 'Protein', subCategory: 'Fish', count: 1),
    IngredientCategoryItem(
      category: 'Vegetable',
      subCategory: 'Fiber',
      count: 1,
    ),
    IngredientCategoryItem(
      category: 'Carbohydrate',
      subCategory: 'Grain',
      count: 1,
    ),
    IngredientCategoryItem(
      category: 'Supplement',
      subCategory: 'Probiotic',
      count: 1,
    ),
  ];
}
