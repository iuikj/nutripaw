import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_api/mobile_api.dart';

import '../../app_providers.dart';
import '../../auth/auth_controller.dart';
import '../../parity/parity_fixture.dart';
import '../main_tabs/main_tab_demo_data.dart';
import 'home_state.dart';

final homeViewModelProvider = AsyncNotifierProvider<HomeViewModel, HomeState>(
  HomeViewModel.new,
);

class HomeViewModel extends AsyncNotifier<HomeState> {
  @override
  Future<HomeState> build() async {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      return _preview();
    }

    try {
      final api = ref.read(apiClientProvider);
      final pets = await api.listPets();
      final selectedPet = pets.isEmpty ? null : pets.first;
      final today = appLogicalNow(ref);
      if (selectedPet == null) {
        return HomeState(
          pets: pets,
          selectedPetId: null,
          logicalToday: today,
          selectedDate: today,
          calendarDays: const [],
          meals: const [],
          nutritionSummary: const NutritionSummary(),
        );
      }
      final date = formatApiDate(today);
      final results = await Future.wait<dynamic>([
        api.getMonthlyCalendar(
          selectedPet.id,
          year: today.year,
          month: today.month,
        ),
        api.getMealsByDate(selectedPet.id, date),
        api.getLatestWeight(selectedPet.id),
      ]);
      final calendar = results[0] as MonthlyCalendar;
      final meals = results[1] as TodayMeals;
      final weight = results[2] as WeightRecord?;
      return HomeState(
        pets: pets,
        selectedPetId: selectedPet.id,
        logicalToday: today,
        selectedDate: today,
        calendarDays: calendar.days,
        meals: meals.meals,
        nutritionSummary: meals.nutritionSummary,
        latestWeight: weight,
      );
    } catch (_) {
      return _preview(
        errorMessage:
            'Showing preview data while the mobile API is unavailable.',
      );
    }
  }

  Future<void> selectPet(String petId) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    Pet? pet;
    for (final item in current.pets) {
      if (item.id == petId) {
        pet = item;
        break;
      }
    }
    if (pet == null) {
      return;
    }
    final auth = ref.read(authControllerProvider);
    state = AsyncData(current.copyWith(selectedPetId: petId, isMutating: true));
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(
        current.copyWith(selectedPetId: petId, isMutating: false),
      );
      return;
    }
    final today = readAppLogicalNow(ref);
    try {
      final results = await Future.wait<dynamic>([
        ref
            .read(apiClientProvider)
            .getMonthlyCalendar(pet.id, year: today.year, month: today.month),
        ref
            .read(apiClientProvider)
            .getMealsByDate(pet.id, formatApiDate(today)),
        ref.read(apiClientProvider).getLatestWeight(pet.id),
      ]);
      final calendar = results[0] as MonthlyCalendar;
      final meals = results[1] as TodayMeals;
      final weight = results[2] as WeightRecord?;
      state = AsyncData(
        current.copyWith(
          selectedPetId: petId,
          selectedDate: today,
          calendarDays: calendar.days,
          meals: meals.meals,
          nutritionSummary: meals.nutritionSummary,
          latestWeight: weight,
          isMutating: false,
        ),
      );
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          selectedPetId: petId,
          isMutating: false,
          errorMessage: '切换宠物后暂时无法刷新计划数据。',
        ),
      );
    }
  }

  void toggleCalendarExpanded() {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(isCalendarExpanded: !current.isCalendarExpanded),
    );
  }

  Future<void> selectToday() {
    return selectDate(readAppLogicalNow(ref));
  }

  Future<void> selectDate(DateTime date) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode || current.selectedPet == null) {
      state = AsyncData(current.copyWith(selectedDate: date));
      return;
    }
    state = AsyncData(current.copyWith(selectedDate: date, isMutating: true));
    try {
      final meals = await ref
          .read(apiClientProvider)
          .getMealsByDate(current.selectedPet!.id, formatApiDate(date));
      state = AsyncData(
        current.copyWith(
          selectedDate: date,
          meals: meals.meals,
          nutritionSummary: meals.nutritionSummary,
          isMutating: false,
        ),
      );
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          selectedDate: date,
          isMutating: false,
          errorMessage: 'Could not load meals for that date.',
        ),
      );
    }
  }

  Future<void> toggleMeal(String mealId, bool completed) async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final nextMeals = [
      for (final meal in current.meals)
        meal.id == mealId ? meal.copyWith(isCompleted: completed) : meal,
    ];
    state = AsyncData(current.copyWith(meals: nextMeals, isMutating: true));
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(current.copyWith(meals: nextMeals, isMutating: false));
      return;
    }
    try {
      final api = ref.read(apiClientProvider);
      if (completed) {
        await api.completeMeal(mealId);
      } else {
        await api.uncompleteMeal(mealId);
      }
      state = AsyncData(current.copyWith(meals: nextMeals, isMutating: false));
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isMutating: false,
          errorMessage: 'Meal update failed. Previous state was restored.',
        ),
      );
    }
  }

  Future<void> recordWeight({
    required double weight,
    required DateTime date,
    String? notes,
  }) async {
    final current = state.valueOrNull;
    final pet = current?.selectedPet;
    if (current == null || pet == null) {
      return;
    }
    final optimistic = WeightRecord(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      petId: pet.id,
      weight: weight,
      recordedDate: formatApiDate(date),
      notes: notes,
    );
    state = AsyncData(
      current.copyWith(latestWeight: optimistic, isMutating: true),
    );
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.mockMode) {
      state = AsyncData(
        current.copyWith(latestWeight: optimistic, isMutating: false),
      );
      return;
    }
    try {
      final saved = await ref
          .read(apiClientProvider)
          .recordWeight(
            petId: pet.id,
            weight: weight,
            recordedDate: formatApiDate(date),
            notes: notes,
          );
      state = AsyncData(
        current.copyWith(latestWeight: saved, isMutating: false),
      );
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          latestWeight: optimistic,
          isMutating: false,
          errorMessage: 'Weight saved locally for this preview session.',
        ),
      );
    }
  }

  HomeState _preview({String? errorMessage}) {
    final today = appLogicalNow(ref);
    final pets = demoPets();
    return HomeState(
      pets: pets,
      selectedPetId: pets.first.id,
      logicalToday: today,
      selectedDate: today,
      calendarDays: demoMonthlyCalendar(today).days,
      meals: demoMeals(),
      nutritionSummary: demoNutritionSummary(),
      latestWeight: demoLatestWeight(now: today),
      errorMessage: errorMessage,
      isPreview: true,
    );
  }
}
