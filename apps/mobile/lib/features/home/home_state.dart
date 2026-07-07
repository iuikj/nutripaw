import 'package:mobile_api/mobile_api.dart';

class HomeState {
  const HomeState({
    required this.pets,
    required this.selectedPetId,
    required this.logicalToday,
    required this.selectedDate,
    required this.calendarDays,
    required this.meals,
    required this.nutritionSummary,
    this.latestWeight,
    this.errorMessage,
    this.isPreview = false,
    this.isCalendarExpanded = false,
    this.isMutating = false,
  });

  final List<Pet> pets;
  final String? selectedPetId;
  final DateTime logicalToday;
  final DateTime selectedDate;
  final List<CalendarDayEntry> calendarDays;
  final List<Meal> meals;
  final NutritionSummary nutritionSummary;
  final WeightRecord? latestWeight;
  final String? errorMessage;
  final bool isPreview;
  final bool isCalendarExpanded;
  final bool isMutating;

  Pet? get selectedPet {
    for (final pet in pets) {
      if (pet.id == selectedPetId) {
        return pet;
      }
    }
    return pets.isEmpty ? null : pets.first;
  }

  bool get hasPets => pets.isNotEmpty;

  bool get hasSelectedPet => selectedPet != null;

  bool get selectedPetHasPlan => selectedPet?.hasPlan == true;

  bool get selectedDateIsFuture {
    final current = DateTime(
      logicalToday.year,
      logicalToday.month,
      logicalToday.day,
    );
    final selected = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    return selected.isAfter(current);
  }

  CalendarDayEntry? entryForDate(DateTime date) {
    final target = formatApiDate(date);
    for (final day in calendarDays) {
      if (day.date == target) {
        return day;
      }
    }
    return null;
  }

  HomeState copyWith({
    List<Pet>? pets,
    String? selectedPetId,
    DateTime? logicalToday,
    DateTime? selectedDate,
    List<CalendarDayEntry>? calendarDays,
    List<Meal>? meals,
    NutritionSummary? nutritionSummary,
    WeightRecord? latestWeight,
    String? errorMessage,
    bool? isPreview,
    bool? isCalendarExpanded,
    bool? isMutating,
  }) {
    return HomeState(
      pets: pets ?? this.pets,
      selectedPetId: selectedPetId ?? this.selectedPetId,
      logicalToday: logicalToday ?? this.logicalToday,
      selectedDate: selectedDate ?? this.selectedDate,
      calendarDays: calendarDays ?? this.calendarDays,
      meals: meals ?? this.meals,
      nutritionSummary: nutritionSummary ?? this.nutritionSummary,
      latestWeight: latestWeight ?? this.latestWeight,
      errorMessage: errorMessage,
      isPreview: isPreview ?? this.isPreview,
      isCalendarExpanded: isCalendarExpanded ?? this.isCalendarExpanded,
      isMutating: isMutating ?? this.isMutating,
    );
  }
}
