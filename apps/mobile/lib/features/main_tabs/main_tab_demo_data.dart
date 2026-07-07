import 'package:mobile_api/mobile_api.dart';

AppUser demoUser() {
  return const AppUser(
    id: 'demo-user',
    username: 'lyz',
    email: 'lyz@example.com',
    nickname: '宠物美食家',
    isPro: true,
  );
}

List<Pet> demoPets() {
  return const [
    Pet(
      id: 'momo',
      name: '小鸡毛',
      type: 'dog',
      breed: '金毛寻回犬',
      age: 27,
      weight: 28.4,
      gender: 'female',
      healthStatus: '体重管理',
      specialRequirements: '肠胃敏感，偏好鸡肉。',
      allergens: ['beef'],
      healthIssues: ['关节养护'],
      hasPlan: true,
    ),
    Pet(
      id: 'mikan',
      name: '蜜柑',
      type: 'cat',
      breed: '英国短毛猫',
      age: 18,
      weight: 5.2,
      gender: 'male',
      healthStatus: '日常养护',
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
      name: '富含Omega-3的清晨鲑鱼餐',
      time: '08:00',
      description: '鲑鱼、南瓜、燕麦，补充钙质。',
      calories: 360,
      isCompleted: true,
      foodItems: ['鲑鱼', '南瓜', '燕麦'],
      nutritionData: {'protein': 0.72, 'fat': 0.42, 'carbs': 0.55},
      aiTip: '清晨提供稳定蛋白和温和能量。',
    ),
    Meal(
      id: 'meal-lunch',
      type: 'lunch',
      name: '高蛋白低脂午餐',
      time: '13:00',
      description: '鸡胸肉、糙米与绿叶蔬菜。',
      calories: 430,
      foodItems: ['鸡胸肉', '糙米', '菠菜'],
      nutritionData: {'protein': 0.64, 'fat': 0.58, 'carbs': 0.48},
      aiTip: '午餐控制脂肪，同时维持饱腹感。',
    ),
    Meal(
      id: 'meal-dinner',
      type: 'dinner',
      name: '温和蔬菜火鸡晚餐',
      time: '18:30',
      description: '火鸡肉、胡萝卜和蛋壳钙粉。',
      calories: 520,
      foodItems: ['火鸡肉', '胡萝卜', '蛋壳钙粉'],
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
      title: '更换饮水碗',
      description: '如食欲偏低，记录电解质补充情况。',
      dueDate: day,
      dueTime: '09:00',
      priority: 'medium',
      category: 'feeding',
      petId: 'momo',
      petName: 'Momo',
    ),
    TodoItem(
      id: 'todo-weight',
      title: '每周体重检查',
      dueDate: day,
      dueTime: '19:30',
      priority: 'high',
      category: 'health',
      petId: 'momo',
      petName: 'Momo',
    ),
  ];
}

List<DietPlanSummary> demoPlanSummaries({DateTime? now}) {
  final anchor = now ?? DateTime.now();
  return [
    DietPlanSummary(
      id: 'plan-momo-active',
      petId: 'momo',
      petType: 'dog',
      petBreed: '金毛寻回犬',
      petAge: 27,
      petWeight: 28.4,
      healthStatus: '关节养护',
      isActive: true,
      appliedAt: anchor.subtract(const Duration(days: 3)),
      createdAt: anchor.subtract(const Duration(days: 4)),
    ),
    DietPlanSummary(
      id: 'plan-mikan-draft',
      petId: 'mikan',
      petType: 'cat',
      petBreed: '英国短毛猫',
      petAge: 18,
      petWeight: 5.2,
      healthStatus: '日常养护',
      createdAt: anchor.subtract(const Duration(days: 10)),
    ),
  ];
}

DietPlanDetail demoPlanDetail({String id = 'plan-momo-active'}) {
  return DietPlanDetail(
    id: id,
    title: '4 周均衡营养计划',
    petId: 'momo',
    days: const [
      DietPlanDay(
        title: '第 1 周 · 第 1 天',
        subtitle: '温和消化与稳定能量。',
        meals: [
          DietPlanMeal(
            id: 'plan-meal-1',
            title: '南瓜鸡肉早餐',
            type: 'breakfast',
            summary: '低脂蛋白搭配可溶性纤维。',
            ingredients: ['鸡胸肉', '南瓜', '燕麦'],
            nutrition: {'Protein': 0.72, 'Fat': 0.42, 'Carbs': 0.52},
          ),
          DietPlanMeal(
            id: 'plan-meal-2',
            title: '鲑鱼糙米午餐',
            type: 'lunch',
            summary: '补充 Omega，同时控制碳水。',
            ingredients: ['鲑鱼', '糙米', '菠菜'],
            nutrition: {'Protein': 0.66, 'Fat': 0.58, 'Carbs': 0.46},
          ),
        ],
      ),
      DietPlanDay(
        title: '第 1 周 · 第 2 天',
        subtitle: '关节养护轮换餐。',
        meals: [
          DietPlanMeal(
            id: 'plan-meal-3',
            title: '火鸡胡萝卜晚餐',
            type: 'dinner',
            summary: '用简单蔬菜底补充钙质。',
            ingredients: ['火鸡肉', '胡萝卜', '蛋壳钙粉'],
            nutrition: {'Protein': 0.78, 'Fat': 0.45, 'Carbs': 0.36},
          ),
        ],
      ),
    ],
  );
}

DietPlanDetail demoEmptyPlanDetail({String id = 'empty-plan'}) {
  return DietPlanDetail(id: id, title: '暂无计划数据');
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

WeightRecord demoLatestWeight({DateTime? now}) {
  final anchor = now ?? DateTime.now();
  return WeightRecord(
    id: 'weight-latest',
    petId: 'momo',
    weight: 28.4,
    recordedDate: formatApiDate(anchor.subtract(const Duration(days: 2))),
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
