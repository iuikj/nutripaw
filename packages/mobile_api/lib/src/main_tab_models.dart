class AppUser {
  const AppUser({
    required this.id,
    required this.username,
    required this.email,
    this.nickname,
    this.avatarUrl,
    this.isPro = false,
  });

  final String id;
  final String username;
  final String email;
  final String? nickname;
  final String? avatarUrl;
  final bool isPro;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: _string(json, 'id', fallback: 'user'),
      username: _string(json, 'username', fallback: 'NutriPaw user'),
      email: _string(json, 'email', fallback: 'hello@nutripaw.app'),
      nickname: _optionalString(json, 'nickname'),
      avatarUrl: _optionalString(json, 'avatar_url'),
      isPro: _bool(json, 'is_pro'),
    );
  }

  String get displayName => nickname?.isNotEmpty == true ? nickname! : username;

  AppUser copyWith({String? nickname, String? avatarUrl}) {
    return AppUser(
      id: id,
      username: username,
      email: email,
      nickname: nickname ?? this.nickname,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isPro: isPro,
    );
  }
}

class Pet {
  const Pet({
    required this.id,
    required this.name,
    required this.type,
    this.breed,
    this.age = 0,
    this.weight = 0,
    this.gender,
    this.avatarUrl,
    this.healthStatus,
    this.specialRequirements,
    this.allergens = const [],
    this.healthIssues = const [],
    this.hasPlan = false,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String type;
  final String? breed;
  final int age;
  final double weight;
  final String? gender;
  final String? avatarUrl;
  final String? healthStatus;
  final String? specialRequirements;
  final List<String> allergens;
  final List<String> healthIssues;
  final bool hasPlan;
  final bool isActive;

  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: _string(json, 'id'),
      name: _string(json, 'name', fallback: 'Pet'),
      type: _string(json, 'type', fallback: 'dog'),
      breed: _optionalString(json, 'breed'),
      age: _int(json, 'age'),
      weight: _double(json, 'weight'),
      gender: _optionalString(json, 'gender'),
      avatarUrl: _optionalString(json, 'avatar_url'),
      healthStatus: _optionalString(json, 'health_status'),
      specialRequirements: _optionalString(json, 'special_requirements'),
      allergens: _stringList(json['allergens']),
      healthIssues: _stringList(json['health_issues']),
      hasPlan: _bool(json, 'has_plan'),
      isActive: _bool(json, 'is_active', fallback: true),
    );
  }

  String get typeLabel => type == 'cat' ? 'Cat' : 'Dog';

  String get subtitle {
    final breedLabel = breed?.isNotEmpty == true ? breed! : typeLabel;
    final ageLabel = age <= 0 ? null : '${age}m';
    final weightLabel = weight <= 0 ? null : '${weight.toStringAsFixed(1)} kg';
    return [breedLabel, ageLabel, weightLabel].whereType<String>().join(' · ');
  }

  Pet copyWith({String? avatarUrl}) {
    return Pet(
      id: id,
      name: name,
      type: type,
      breed: breed,
      age: age,
      weight: weight,
      gender: gender,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      healthStatus: healthStatus,
      specialRequirements: specialRequirements,
      allergens: allergens,
      healthIssues: healthIssues,
      hasPlan: hasPlan,
      isActive: isActive,
    );
  }
}

class AvatarUploadFile {
  const AvatarUploadFile({
    required this.path,
    required this.fileName,
    this.contentType,
  });

  final String path;
  final String fileName;
  final String? contentType;

  String? get resolvedContentType {
    final type = contentType?.trim().toLowerCase();
    if (type == 'image/jpeg' || type == 'image/png' || type == 'image/webp') {
      return type;
    }
    final name = fileName.toLowerCase();
    if (name.endsWith('.jpg') || name.endsWith('.jpeg')) {
      return 'image/jpeg';
    }
    if (name.endsWith('.png')) {
      return 'image/png';
    }
    if (name.endsWith('.webp')) {
      return 'image/webp';
    }
    return null;
  }
}

class PetDraft {
  const PetDraft({
    required this.name,
    required this.type,
    required this.age,
    required this.weight,
    this.breed,
    this.gender,
    this.healthStatus,
    this.specialRequirements,
    this.allergens = const [],
    this.healthIssues = const [],
  });

  final String name;
  final String type;
  final String? breed;
  final int age;
  final double weight;
  final String? gender;
  final String? healthStatus;
  final String? specialRequirements;
  final List<String> allergens;
  final List<String> healthIssues;

  Map<String, dynamic> toJson({bool partial = false}) {
    return {
      if (!partial || name.trim().isNotEmpty) 'name': name.trim(),
      if (!partial || type.trim().isNotEmpty) 'type': type.trim(),
      if (breed?.trim().isNotEmpty == true) 'breed': breed!.trim(),
      if (!partial || age > 0) 'age': age,
      if (!partial || weight > 0) 'weight': weight,
      if (gender?.trim().isNotEmpty == true) 'gender': gender!.trim(),
      if (healthStatus?.trim().isNotEmpty == true)
        'health_status': healthStatus!.trim(),
      if (specialRequirements?.trim().isNotEmpty == true)
        'special_requirements': specialRequirements!.trim(),
      if (allergens.isNotEmpty) 'allergens': allergens,
      if (healthIssues.isNotEmpty) 'health_issues': healthIssues,
    };
  }
}

class ProfileDraft {
  const ProfileDraft({this.nickname, this.phone});

  final String? nickname;
  final String? phone;

  Map<String, dynamic> toJson() {
    return {
      if (nickname?.trim().isNotEmpty == true) 'nickname': nickname!.trim(),
      if (phone?.trim().isNotEmpty == true) 'phone': phone!.trim(),
    };
  }
}

class NutritionMacro {
  const NutritionMacro({required this.target, required this.consumed});

  final double target;
  final double consumed;

  factory NutritionMacro.fromJson(Object? value) {
    final json = _map(value);
    return NutritionMacro(
      target: _double(json, 'target'),
      consumed: _double(json, 'consumed'),
    );
  }

  double get progress => target <= 0 ? 0 : (consumed / target).clamp(0, 1);
}

class NutritionSummary {
  const NutritionSummary({
    this.totalCalories = 0,
    this.consumedCalories = 0,
    this.protein = const NutritionMacro(target: 0, consumed: 0),
    this.fat = const NutritionMacro(target: 0, consumed: 0),
    this.carbs = const NutritionMacro(target: 0, consumed: 0),
    this.fiber = const NutritionMacro(target: 0, consumed: 0),
  });

  final double totalCalories;
  final double consumedCalories;
  final NutritionMacro protein;
  final NutritionMacro fat;
  final NutritionMacro carbs;
  final NutritionMacro fiber;

  factory NutritionSummary.fromJson(Map<String, dynamic> json) {
    return NutritionSummary(
      totalCalories: _double(json, 'total_calories'),
      consumedCalories: _double(json, 'consumed_calories'),
      protein: NutritionMacro.fromJson(json['protein']),
      fat: NutritionMacro.fromJson(json['fat']),
      carbs: NutritionMacro.fromJson(json['carbs']),
      fiber: NutritionMacro.fromJson(json['fiber']),
    );
  }

  double get calorieProgress {
    return totalCalories <= 0
        ? 0
        : (consumedCalories / totalCalories).clamp(0, 1);
  }
}

class Meal {
  const Meal({
    required this.id,
    required this.type,
    required this.name,
    this.time,
    this.description,
    this.calories,
    this.isCompleted = false,
    this.completedAt,
    this.notes,
    this.foodItems = const [],
    this.nutritionData = const {},
    this.aiTip,
  });

  final String id;
  final String type;
  final String name;
  final String? time;
  final String? description;
  final double? calories;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? notes;
  final List<String> foodItems;
  final Map<String, dynamic> nutritionData;
  final String? aiTip;

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: _string(json, 'id'),
      type: _string(
        json,
        'type',
        fallback: _string(json, 'meal_type', fallback: 'meal'),
      ),
      name: _string(
        json,
        'name',
        fallback: _string(json, 'title', fallback: 'Meal'),
      ),
      time: _optionalString(json, 'time'),
      description: _optionalString(json, 'description'),
      calories: _nullableDouble(json['calories']),
      isCompleted: _bool(json, 'is_completed'),
      completedAt: _date(json['completed_at']),
      notes: _optionalString(json, 'notes'),
      foodItems: _foodNames(json['food_items']),
      nutritionData: _map(json['nutrition_data']),
      aiTip: _optionalString(json, 'ai_tip'),
    );
  }

  Meal copyWith({bool? isCompleted}) {
    return Meal(
      id: id,
      type: type,
      name: name,
      time: time,
      description: description,
      calories: calories,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt,
      notes: notes,
      foodItems: foodItems,
      nutritionData: nutritionData,
      aiTip: aiTip,
    );
  }
}

class TodayMeals {
  const TodayMeals({
    required this.date,
    this.meals = const [],
    this.nutritionSummary = const NutritionSummary(),
  });

  final String date;
  final List<Meal> meals;
  final NutritionSummary nutritionSummary;

  factory TodayMeals.fromJson(Map<String, dynamic> json) {
    return TodayMeals(
      date: _string(json, 'date', fallback: formatApiDate(DateTime.now())),
      meals: _mapList(json['meals']).map(Meal.fromJson).toList(),
      nutritionSummary: NutritionSummary.fromJson(
        _map(json['nutrition_summary']),
      ),
    );
  }
}

class CalendarDayEntry {
  const CalendarDayEntry({
    required this.date,
    this.hasPlan = false,
    this.completionRate = 0,
    this.totalMeals = 0,
    this.completedMeals = 0,
    this.status = 'none',
  });

  final String date;
  final bool hasPlan;
  final double completionRate;
  final int totalMeals;
  final int completedMeals;
  final String status;

  factory CalendarDayEntry.fromJson(Map<String, dynamic> json) {
    return CalendarDayEntry(
      date: _string(json, 'date'),
      hasPlan: _bool(json, 'has_plan'),
      completionRate: _double(json, 'completion_rate'),
      totalMeals: _int(json, 'total_meals'),
      completedMeals: _int(json, 'completed_meals'),
      status: _string(json, 'status', fallback: 'none'),
    );
  }
}

class MonthlyCalendar {
  const MonthlyCalendar({
    required this.year,
    required this.month,
    this.days = const [],
  });

  final int year;
  final int month;
  final List<CalendarDayEntry> days;

  factory MonthlyCalendar.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return MonthlyCalendar(
      year: _int(json, 'year', fallback: now.year),
      month: _int(json, 'month', fallback: now.month),
      days: _mapList(json['days']).map(CalendarDayEntry.fromJson).toList(),
    );
  }
}

class TodoItem {
  const TodoItem({
    required this.id,
    required this.title,
    required this.dueDate,
    this.description,
    this.petId,
    this.petName,
    this.dueTime,
    this.isAllDay = true,
    this.isCompleted = false,
    this.priority = 'medium',
    this.category = 'other',
  });

  final String id;
  final String title;
  final String dueDate;
  final String? description;
  final String? petId;
  final String? petName;
  final String? dueTime;
  final bool isAllDay;
  final bool isCompleted;
  final String priority;
  final String category;

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: _string(json, 'id'),
      title: _string(json, 'title', fallback: 'Todo'),
      dueDate: _string(
        json,
        'due_date',
        fallback: formatApiDate(DateTime.now()),
      ),
      description: _optionalString(json, 'description'),
      petId: _optionalString(json, 'pet_id'),
      petName: _optionalString(json, 'pet_name'),
      dueTime: _optionalString(json, 'due_time'),
      isAllDay: _bool(json, 'is_all_day', fallback: true),
      isCompleted: _bool(json, 'is_completed'),
      priority: _string(json, 'priority', fallback: 'medium'),
      category: _string(json, 'category', fallback: 'other'),
    );
  }

  TodoItem copyWith({
    String? title,
    String? description,
    String? dueDate,
    bool? isCompleted,
    String? priority,
    String? category,
  }) {
    return TodoItem(
      id: id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      description: description ?? this.description,
      petId: petId,
      petName: petName,
      dueTime: dueTime,
      isAllDay: isAllDay,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      category: category ?? this.category,
    );
  }
}

class TodoDraft {
  const TodoDraft({
    required this.title,
    required this.dueDate,
    this.description,
    this.petId,
    this.dueTime,
    this.isAllDay = true,
    this.priority = 'medium',
    this.category = 'other',
  });

  final String title;
  final String dueDate;
  final String? description;
  final String? petId;
  final String? dueTime;
  final bool isAllDay;
  final String priority;
  final String category;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      if (description?.isNotEmpty == true) 'description': description,
      if (petId?.isNotEmpty == true) 'pet_id': petId,
      'due_date': dueDate,
      if (dueTime?.isNotEmpty == true) 'due_time': dueTime,
      'is_all_day': isAllDay,
      'priority': priority,
      'category': category,
    };
  }
}

class DietPlanSummary {
  const DietPlanSummary({
    required this.id,
    this.petId,
    this.petType = 'dog',
    this.petBreed,
    this.petAge = 0,
    this.petWeight = 0,
    this.healthStatus,
    this.isActive = false,
    this.appliedAt,
    this.createdAt,
  });

  final String id;
  final String? petId;
  final String petType;
  final String? petBreed;
  final int petAge;
  final double petWeight;
  final String? healthStatus;
  final bool isActive;
  final DateTime? appliedAt;
  final DateTime? createdAt;

  factory DietPlanSummary.fromJson(Map<String, dynamic> json) {
    return DietPlanSummary(
      id: _string(json, 'id'),
      petId: _optionalString(json, 'pet_id'),
      petType: _string(json, 'pet_type', fallback: 'dog'),
      petBreed: _optionalString(json, 'pet_breed'),
      petAge: _int(json, 'pet_age'),
      petWeight: _double(json, 'pet_weight'),
      healthStatus: _optionalString(json, 'health_status'),
      isActive: _bool(json, 'is_active'),
      appliedAt: _date(json['applied_at']),
      createdAt: _date(json['created_at']),
    );
  }
}

class ApplyPlanResult {
  const ApplyPlanResult({
    required this.planId,
    this.isActive = false,
    this.appliedAt,
    this.mealsCreated = 0,
  });

  final String planId;
  final bool isActive;
  final DateTime? appliedAt;
  final int mealsCreated;

  factory ApplyPlanResult.fromJson(Map<String, dynamic> json) {
    return ApplyPlanResult(
      planId: _string(json, 'plan_id'),
      isActive: _bool(json, 'is_active'),
      appliedAt: _date(json['applied_at']),
      mealsCreated: _int(json, 'meals_created'),
    );
  }
}

class DietPlanMeal {
  const DietPlanMeal({
    required this.id,
    required this.title,
    this.type = 'meal',
    this.summary = '',
    this.ingredients = const [],
    this.nutrition = const {},
  });

  final String id;
  final String title;
  final String type;
  final String summary;
  final List<String> ingredients;
  final Map<String, double> nutrition;

  factory DietPlanMeal.fromJson(Map<String, dynamic> json, int index) {
    return DietPlanMeal(
      id: _string(json, 'id', fallback: 'meal-$index'),
      title: _string(
        json,
        'name',
        fallback: _string(json, 'title', fallback: 'Meal ${index + 1}'),
      ),
      type: _string(
        json,
        'type',
        fallback: _string(json, 'meal_type', fallback: 'meal'),
      ),
      summary: _string(json, 'summary', fallback: _string(json, 'description')),
      ingredients: _foodNames(json['ingredients']).isNotEmpty
          ? _foodNames(json['ingredients'])
          : _foodNames(json['food_items']),
      nutrition: _nutritionMap(json['nutrition'] ?? json['nutrition_data']),
    );
  }
}

class DietPlanDay {
  const DietPlanDay({
    required this.title,
    this.subtitle,
    this.meals = const [],
  });

  final String title;
  final String? subtitle;
  final List<DietPlanMeal> meals;

  factory DietPlanDay.fromJson(Map<String, dynamic> json, int index) {
    final meals = _mapList(json['meals'] ?? json['meal_plan'])
        .asMap()
        .entries
        .map((entry) => DietPlanMeal.fromJson(entry.value, entry.key))
        .toList();
    return DietPlanDay(
      title: _string(
        json,
        'day',
        fallback: _string(json, 'title', fallback: 'Day ${index + 1}'),
      ),
      subtitle:
          _optionalString(json, 'summary') ?? _optionalString(json, 'date'),
      meals: meals,
    );
  }
}

class DietPlanDetail {
  const DietPlanDetail({
    required this.id,
    required this.title,
    this.petId,
    this.days = const [],
    this.rawPlanData = const {},
  });

  final String id;
  final String title;
  final String? petId;
  final List<DietPlanDay> days;
  final Map<String, dynamic> rawPlanData;

  factory DietPlanDetail.fromJson(Map<String, dynamic> json) {
    final planData = _map(json['plan_data']);
    final source = planData.isEmpty ? json : planData;
    final dayData = _mapList(
      source['days'] ?? source['daily_plans'] ?? source['plan'],
    );
    final weekData = _mapList(source['weeks']);
    final days = <DietPlanDay>[
      for (final week in weekData)
        ..._mapList(week['days']).asMap().entries.map(
          (entry) => DietPlanDay.fromJson(entry.value, entry.key),
        ),
      if (weekData.isEmpty)
        ...dayData.asMap().entries.map(
          (entry) => DietPlanDay.fromJson(entry.value, entry.key),
        ),
    ];
    return DietPlanDetail(
      id: _string(
        json,
        'id',
        fallback: _string(source, 'id', fallback: 'generated-plan'),
      ),
      title: _string(source, 'title', fallback: 'Generated nutrition plan'),
      petId: _optionalString(json, 'pet_id'),
      days: days,
      rawPlanData: source,
    );
  }
}

class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
    this.subCategory = '',
    this.note,
    this.hasNutritionData = false,
    this.isSystem = true,
    this.iconKey,
    this.imageUrl,
    this.calories,
    this.protein,
    this.fat,
    this.carbohydrates,
    this.dietaryFiber,
    this.water,
    this.iron,
    this.zinc,
    this.manganese,
    this.magnesium,
    this.sodium,
    this.calcium,
    this.phosphorus,
    this.copper,
    this.iodine,
    this.potassium,
    this.selenium,
    this.vitaminA,
    this.vitaminD,
    this.vitaminE,
    this.vitaminB1,
    this.epa,
    this.dha,
    this.epaDha,
    this.boneContent,
    this.choline,
    this.taurine,
    this.cholesterol,
  });

  final String id;
  final String name;
  final String category;
  final String subCategory;
  final String? note;
  final bool hasNutritionData;
  final bool isSystem;
  final String? iconKey;
  final String? imageUrl;
  final double? calories;
  final double? protein;
  final double? fat;
  final double? carbohydrates;
  final double? dietaryFiber;
  final double? water;
  final double? iron;
  final double? zinc;
  final double? manganese;
  final double? magnesium;
  final double? sodium;
  final double? calcium;
  final double? phosphorus;
  final double? copper;
  final double? iodine;
  final double? potassium;
  final double? selenium;
  final double? vitaminA;
  final double? vitaminD;
  final double? vitaminE;
  final double? vitaminB1;
  final double? epa;
  final double? dha;
  final double? epaDha;
  final double? boneContent;
  final double? choline;
  final double? taurine;
  final double? cholesterol;

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: _string(json, 'id'),
      name: _string(json, 'name', fallback: 'Ingredient'),
      category: _string(json, 'category', fallback: 'Other'),
      subCategory: _string(json, 'sub_category'),
      note: _optionalString(json, 'note'),
      hasNutritionData: _bool(json, 'has_nutrition_data'),
      isSystem: _bool(json, 'is_system', fallback: true),
      iconKey: _optionalString(json, 'icon_key'),
      imageUrl: _optionalString(json, 'image_url'),
      calories: _nullableDouble(json['calories']),
      protein: _nullableDouble(json['protein']),
      fat: _nullableDouble(json['fat']),
      carbohydrates: _nullableDouble(json['carbohydrates']),
      dietaryFiber: _nullableDouble(json['dietary_fiber']),
      water: _nullableDouble(json['water']),
      iron: _nullableDouble(json['iron']),
      zinc: _nullableDouble(json['zinc']),
      manganese: _nullableDouble(json['manganese']),
      magnesium: _nullableDouble(json['magnesium']),
      sodium: _nullableDouble(json['sodium']),
      calcium: _nullableDouble(json['calcium']),
      phosphorus: _nullableDouble(json['phosphorus']),
      copper: _nullableDouble(json['copper']),
      iodine: _nullableDouble(json['iodine']),
      potassium: _nullableDouble(json['potassium']),
      selenium: _nullableDouble(json['selenium']),
      vitaminA: _nullableDouble(json['vitamin_a']),
      vitaminD: _nullableDouble(json['vitamin_d']),
      vitaminE: _nullableDouble(json['vitamin_e']),
      vitaminB1: _nullableDouble(json['vitamin_b1']),
      epa: _nullableDouble(json['epa']),
      dha: _nullableDouble(json['dha']),
      epaDha: _nullableDouble(json['epa_dha']),
      boneContent: _nullableDouble(json['bone_content']),
      choline: _nullableDouble(json['choline']),
      taurine: _nullableDouble(json['taurine']),
      cholesterol: _nullableDouble(json['cholesterol']),
    );
  }

  String get macroSummary {
    final values = <String>[
      if (calories != null) '${calories!.round()} kcal',
      if (protein != null) 'P ${protein!.toStringAsFixed(1)}g',
      if (fat != null) 'F ${fat!.toStringAsFixed(1)}g',
      if (carbohydrates != null) 'C ${carbohydrates!.toStringAsFixed(1)}g',
    ];
    return values.isEmpty
        ? (note ?? 'Nutrition details pending')
        : values.join(' · ');
  }
}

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

  factory IngredientPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return IngredientPage(
      items: rawItems is List
          ? rawItems.map(_map).map(Ingredient.fromJson).toList()
          : const [],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }
}

class IngredientCategoryItem {
  const IngredientCategoryItem({
    required this.category,
    required this.subCategory,
    this.count = 0,
  });

  final String category;
  final String subCategory;
  final int count;

  factory IngredientCategoryItem.fromJson(Map<String, dynamic> json) {
    return IngredientCategoryItem(
      category: _string(json, 'category'),
      subCategory: _string(json, 'sub_category'),
      count: _int(json, 'count'),
    );
  }
}

class IngredientDraft {
  const IngredientDraft({
    required this.name,
    required this.category,
    this.subCategory = '',
    this.note,
    this.hasNutritionData = false,
    this.iconKey,
    this.calories,
    this.protein,
    this.fat,
    this.carbohydrates,
    this.dietaryFiber,
    this.water,
    this.iron,
    this.zinc,
    this.manganese,
    this.magnesium,
    this.sodium,
    this.calcium,
    this.phosphorus,
    this.copper,
    this.iodine,
    this.potassium,
    this.selenium,
    this.vitaminA,
    this.vitaminD,
    this.vitaminE,
    this.vitaminB1,
    this.epa,
    this.dha,
    this.epaDha,
    this.boneContent,
    this.choline,
    this.taurine,
    this.cholesterol,
  });

  final String name;
  final String category;
  final String subCategory;
  final String? note;
  final bool hasNutritionData;
  final String? iconKey;
  final double? calories;
  final double? protein;
  final double? fat;
  final double? carbohydrates;
  final double? dietaryFiber;
  final double? water;
  final double? iron;
  final double? zinc;
  final double? manganese;
  final double? magnesium;
  final double? sodium;
  final double? calcium;
  final double? phosphorus;
  final double? copper;
  final double? iodine;
  final double? potassium;
  final double? selenium;
  final double? vitaminA;
  final double? vitaminD;
  final double? vitaminE;
  final double? vitaminB1;
  final double? epa;
  final double? dha;
  final double? epaDha;
  final double? boneContent;
  final double? choline;
  final double? taurine;
  final double? cholesterol;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'sub_category': subCategory,
      if (note?.isNotEmpty == true) 'note': note,
      'has_nutrition_data': hasNutritionData,
      if (iconKey?.isNotEmpty == true) 'icon_key': iconKey,
      'calories': calories,
      'protein': protein,
      'fat': fat,
      'carbohydrates': carbohydrates,
      'dietary_fiber': dietaryFiber,
      'water': water,
      'iron': iron,
      'zinc': zinc,
      'manganese': manganese,
      'magnesium': magnesium,
      'sodium': sodium,
      'calcium': calcium,
      'phosphorus': phosphorus,
      'copper': copper,
      'iodine': iodine,
      'potassium': potassium,
      'selenium': selenium,
      'vitamin_a': vitaminA,
      'vitamin_d': vitaminD,
      'vitamin_e': vitaminE,
      'vitamin_b1': vitaminB1,
      'epa': epa,
      'dha': dha,
      'epa_dha': epaDha,
      'bone_content': boneContent,
      'choline': choline,
      'taurine': taurine,
      'cholesterol': cholesterol,
    };
  }
}

class WeightRecord {
  const WeightRecord({
    required this.id,
    required this.petId,
    required this.weight,
    required this.recordedDate,
    this.notes,
  });

  final String id;
  final String petId;
  final double weight;
  final String recordedDate;
  final String? notes;

  factory WeightRecord.fromJson(Map<String, dynamic> json) {
    return WeightRecord(
      id: _string(json, 'id'),
      petId: _string(json, 'pet_id'),
      weight: _double(json, 'weight'),
      recordedDate: _string(
        json,
        'recorded_date',
        fallback: formatApiDate(DateTime.now()),
      ),
      notes: _optionalString(json, 'notes'),
    );
  }
}

String formatApiDate(DateTime value) {
  return '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}

Map<String, dynamic> _map(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return const {};
}

List<Map<String, dynamic>> _mapList(Object? value) {
  if (value is! List) {
    return const [];
  }
  return value.map(_map).where((item) => item.isNotEmpty).toList();
}

String _string(Map<String, dynamic> json, String key, {String fallback = ''}) {
  final value = json[key];
  if (value == null) {
    return fallback;
  }
  final text = value.toString();
  return text.isEmpty ? fallback : text;
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

int _int(Map<String, dynamic> json, String key, {int fallback = 0}) {
  final value = json[key];
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double _double(Map<String, dynamic> json, String key, {double fallback = 0}) {
  return _nullableDouble(json[key]) ?? fallback;
}

double? _nullableDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '');
}

bool _bool(Map<String, dynamic> json, String key, {bool fallback = false}) {
  final value = json[key];
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }
  final text = value?.toString().toLowerCase();
  if (text == 'true') {
    return true;
  }
  if (text == 'false') {
    return false;
  }
  return fallback;
}

DateTime? _date(Object? value) {
  if (value == null) {
    return null;
  }
  return DateTime.tryParse(value.toString());
}

List<String> _stringList(Object? value) {
  if (value is! List) {
    return const [];
  }
  return value
      .map((item) => item.toString())
      .where((item) => item.isNotEmpty)
      .toList();
}

List<String> _foodNames(Object? value) {
  if (value is! List) {
    return const [];
  }
  return value
      .map((item) {
        if (item is String) {
          return item;
        }
        final json = _map(item);
        return _string(json, 'name', fallback: _string(json, 'title'));
      })
      .where((item) => item.isNotEmpty)
      .toList();
}

Map<String, double> _nutritionMap(Object? value) {
  final json = _map(value);
  return {
    for (final entry in json.entries)
      if (_nullableDouble(entry.value) != null)
        entry.key: _nullableDouble(entry.value)!,
  };
}
